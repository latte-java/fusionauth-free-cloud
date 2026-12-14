#!/usr/bin/env bash
#
# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Deploys the email relay to the cluster: builds the image of Postfix and Dovecot and pushes it to ECR, creates the
# database role that reads the relay's logins, writes the settings to the Secret `mail-relay`, makes the relay's
# certificate, and applies src/main/kubernetes/mail-relay.yaml. Run it for the first deploy, and again after changing
# src/main/relay, the manifest, the limits below, or the mail filter in the account app. Running it again changes
# nothing that is already right.
#
# Usage: deploy-relay.sh
#
# Run it after `tofu apply` in src/main/terraform and after deploy-app.sh: the account app creates the view that the
# relay reads, and the mail filter runs the image that the account app runs now.
#
# Needs the AWS CLI, logged in to the account, with its Session Manager plugin, and Docker, tofu, kubectl, psql, nc and
# openssl. The EKS API and the database are private, and are reached through the two SSM tunnels of the README. The
# script opens a tunnel that is not open, and closes the ones it opened when it ends. kubectl must point at the
# cluster. The database is reached at PGHOST and PGPORT, or 127.0.0.1 and 15432. The cluster is CLUSTER, or fafc. The
# region is AWS_REGION, or us-east-2.
#
# The database password and the certificate are made here once, and stored nowhere but the Secrets.
set -euo pipefail

CLUSTER="${CLUSTER:-fafc}"
REGION="${AWS_REGION:-us-east-2}"
NAMESPACE="mail-relay"
DATABASE="fusionauth_free_cloud"
ROLE="mail_relay"
HOST="smtp.$NAMESPACE.svc.cluster.local"
# The most emails that one instance may send. Each of the two pods is given half.
LIMIT_PER_MINUTE=20
LIMIT_PER_DAY=500
REPLICAS=2
PROJECT="$(cd "$(dirname "$0")/../../.." && pwd)"

output() {
  tofu -chdir="$PROJECT/src/main/terraform" output -raw "$1"
}

# Opens an SSM tunnel through the admin host, from a local port to a port of a private host, unless something already
# listens on the local port. Waits until the tunnel takes connections.
SETTINGS=""
TUNNELS=()
cleanup() {
  rm -f "$SETTINGS"
  # The AWS CLI runs the Session Manager plugin as a child, which holds the tunnel, so both are stopped
  for pid in ${TUNNELS[@]+"${TUNNELS[@]}"}; do
    pkill -P "$pid" 2> /dev/null || true
    kill "$pid" 2> /dev/null || true
    wait "$pid" 2> /dev/null || true
  done
}
trap cleanup EXIT

tunnel() {
  local name="$1" host="$2" port="$3" local_port="$4"
  if nc -z 127.0.0.1 "$local_port" > /dev/null 2>&1; then
    return
  fi

  echo "Opening the SSM tunnel to the $name on the local port [$local_port]."
  aws ssm start-session --region "$REGION" --target "$(output admin_instance_id)" \
    --document-name AWS-StartPortForwardingSessionToRemoteHost \
    --parameters "host=$host,portNumber=$port,localPortNumber=$local_port" > /dev/null &
  TUNNELS+=("$!")

  for _ in $(seq 1 30); do
    if nc -z 127.0.0.1 "$local_port" > /dev/null 2>&1; then
      return
    fi
    sleep 1
  done

  echo "The SSM tunnel to the $name did not open on the local port [$local_port] in 30 seconds." >&2
  exit 1
}

# 1. The image. The nodes are arm64. The tag is a hash of the files of the image, so that a tag always names one
#    image and an image that has not changed is not pushed again.
cd "$PROJECT/src/main/relay"
TAG="$(cat Dockerfile dovecot.conf entrypoint.sh main.cf master.cf | openssl dgst -sha256 -r | cut -c 1-12)"
REPOSITORY="$(output relay_ecr_repository_url)"
RELAY_IMAGE="$REPOSITORY:$TAG"
if ! aws ecr describe-images --region "$REGION" --repository-name "${REPOSITORY#*/}" --image-ids "imageTag=$TAG" > /dev/null 2>&1; then
  aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "${REPOSITORY%%/*}"
  docker build --platform linux/arm64 --tag "$RELAY_IMAGE" .
  docker push "$RELAY_IMAGE"
fi

# 2. The tunnels. The cluster's tunnel uses the port that kubectl is set to, and is only opened when kubectl reaches
#    the cluster on this machine. The database's tunnel is only opened when PGHOST is this machine.
CLUSTER_ENDPOINT="$(output cluster_endpoint)"
DB_ENDPOINT="$(output db_endpoint)"
KUBECTL_SERVER="$(kubectl config view --minify --output 'jsonpath={.clusters[0].cluster.server}')"
KUBECTL_PORT="$(printf '%s' "$KUBECTL_SERVER" | sed -n 's|^https://[^:/]*:\([0-9]*\).*$|\1|p')"
if [ -n "$KUBECTL_PORT" ] && [ "$KUBECTL_PORT" != "443" ]; then
  tunnel "cluster" "${CLUSTER_ENDPOINT#https://}" 443 "$KUBECTL_PORT"
fi
if [ "${PGHOST:-127.0.0.1}" = "127.0.0.1" ] || [ "${PGHOST:-}" = "localhost" ]; then
  tunnel "database" "${DB_ENDPOINT%%:*}" "${DB_ENDPOINT##*:}" "${PGPORT:-15432}"
fi

# 3. The mail filter is part of the account app, and runs the image that the account app runs now
APP_IMAGE="$(kubectl get deployment account-app --namespace account-app --output 'jsonpath={.spec.template.spec.containers[0].image}')"
if [ -z "$APP_IMAGE" ]; then
  echo "The account app is not deployed. Run deploy-app.sh first." >&2
  exit 1
fi

# 4. The namespace, and the database password, which is made once and kept when the Secret is written again
kubectl create namespace "$NAMESPACE" --dry-run=client --output yaml | kubectl apply --filename -
DB_PASSWORD=""
if kubectl get secret mail-relay --namespace "$NAMESPACE" > /dev/null 2>&1; then
  DB_PASSWORD="$(kubectl get secret mail-relay --namespace "$NAMESPACE" --output 'jsonpath={.data.RELAY_DB_PASSWORD}' | base64 --decode)"
fi
if [ -z "$DB_PASSWORD" ]; then
  DB_PASSWORD="$(openssl rand -hex 32)"
fi

# 5. The role, which may read the view of the logins and nothing else. The account app's role owns the view, and the
#    admin login is a member of that role.
ADMIN="$(aws secretsmanager get-secret-value --region "$REGION" --secret-id "$(output db_admin_secret_arn)" --query SecretString --output text)"
export PGHOST="${PGHOST:-127.0.0.1}"
export PGPORT="${PGPORT:-15432}"
export PGDATABASE="$DATABASE"
export PGSSLMODE="require"
PGUSER="$(printf '%s' "$ADMIN" | sed -E 's/.*"username":"([^"]*)".*/\1/')"
PGPASSWORD="$(printf '%s' "$ADMIN" | sed -E 's/.*"password":"([^"]*)".*/\1/')"
export PGUSER PGPASSWORD

if [ "$(psql --quiet --no-psqlrc --tuples-only --no-align --command "SELECT COUNT(*) FROM pg_views WHERE viewname = 'smtp_logins'")" != "1" ]; then
  echo "The database [$DATABASE] has no view [smtp_logins]. Run deploy-app.sh first, so that the account app creates it." >&2
  exit 1
fi

psql --quiet --no-psqlrc --set ON_ERROR_STOP=1 --set "role=$ROLE" --set "database=$DATABASE" --set "password=$DB_PASSWORD" << 'SQL'
SELECT NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'role') AS no_role \gset
\if :no_role
  CREATE ROLE :"role" LOGIN CONNECTION LIMIT 10;
\endif
ALTER ROLE :"role" PASSWORD :'password';
GRANT CONNECT ON DATABASE :"database" TO :"role";
SET ROLE :"database";
GRANT SELECT ON smtp_logins TO :"role";
SQL

# 6. The certificate, which the relay signs itself. It is made once, for ten years. Each instance is told to trust
#    the relay by name, so nothing else needs to know the certificate.
if ! kubectl get secret mail-relay-tls --namespace "$NAMESPACE" > /dev/null 2>&1; then
  TLS="$(mktemp -d)"
  openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -subj "/CN=$HOST" -addext "subjectAltName=DNS:$HOST" \
    -keyout "$TLS/tls.key" -out "$TLS/tls.crt" 2> /dev/null
  kubectl create secret tls mail-relay-tls --namespace "$NAMESPACE" --cert "$TLS/tls.crt" --key "$TLS/tls.key"
  rm -rf "$TLS"
fi

# 7. The settings of both containers
SETTINGS="$(mktemp)"
cat > "$SETTINGS" << SETTINGS_EOF
RELAY_DB_HOST=${DB_ENDPOINT%%:*}
RELAY_DB_NAME=$DATABASE
RELAY_DB_PASSWORD=$DB_PASSWORD
RELAY_DB_PORT=${DB_ENDPOINT##*:}
RELAY_DB_URL=jdbc:postgresql://$DB_ENDPOINT/$DATABASE?sslmode=require
RELAY_DB_USERNAME=$ROLE
RELAY_HOSTNAME=$HOST
RELAY_LIMIT_PER_DAY=$((LIMIT_PER_DAY / REPLICAS))
RELAY_LIMIT_PER_MINUTE=$((LIMIT_PER_MINUTE / REPLICAS))
RELAY_UPSTREAM=[email-smtp.$REGION.amazonaws.com]:587
RELAY_UPSTREAM_PASSWORD=$(output relay_smtp_password)
RELAY_UPSTREAM_USERNAME=$(output relay_smtp_username)
SETTINGS_EOF
kubectl create secret generic mail-relay --namespace "$NAMESPACE" --from-env-file "$SETTINGS" \
  --dry-run=client --output yaml | kubectl apply --filename -
SETTINGS_VERSION="$(printf '%s %s' "$APP_IMAGE" "$(cat "$SETTINGS")" | openssl dgst -sha256 -r | cut -c 1-16)"

# 8. The relay
VPC_ID="$(aws eks describe-cluster --region "$REGION" --name "$CLUSTER" --query cluster.resourcesVpcConfig.vpcId --output text)"
VPC_CIDR="$(aws ec2 describe-vpcs --region "$REGION" --vpc-ids "$VPC_ID" --query 'Vpcs[0].CidrBlock' --output text)"
sed -e "s|{{relayImage}}|$RELAY_IMAGE|" \
    -e "s|{{appImage}}|$APP_IMAGE|" \
    -e "s|{{vpcCIDR}}|$VPC_CIDR|g" \
    -e "s|{{settingsVersion}}|$SETTINGS_VERSION|" \
    "$PROJECT/src/main/kubernetes/mail-relay.yaml" | kubectl apply --filename -
kubectl rollout status deployment/mail-relay --namespace "$NAMESPACE" --timeout 5m

echo "The email relay is running at $HOST with the image [$RELAY_IMAGE] and the mail filter of [$APP_IMAGE]."
