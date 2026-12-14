#!/usr/bin/env bash
#
# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Deploys the account app to the cluster, at the bare domain: builds the image and pushes it to ECR, creates the
# app's database and role, writes its settings to the Secret `account-app`, and applies
# src/main/kubernetes/account-app.yaml. Run it for the first deploy and for every later one. Running it again
# changes nothing that is already right.
#
# Usage: deploy-app.sh
#
# Run it after `tofu apply` in src/main/terraform, install-gateway.sh, install-auth.sh, build-fusionauth.sh, and
# `tofu apply` in src/main/fusionauth/terraform/production. The settings come from the outputs of the first and the
# terraform.tfvars of the last.
#
# Needs the AWS CLI, logged in to the account, with its Session Manager plugin, and latte, Docker, tofu, kubectl, psql,
# nc and openssl. The EKS API and the database are private, and are reached through the two SSM tunnels of the README.
# The script opens a tunnel that is not open, and closes the ones it opened when it ends. kubectl must point at the
# cluster. The database is reached at PGHOST and PGPORT, or 127.0.0.1 and 15432. The region is AWS_REGION, or
# us-east-2. The domain is DOMAIN, or fusionauth-free.cloud.
#
# The database password is made here once, and stored nowhere but the Secret.
set -euo pipefail

DOMAIN="${DOMAIN:-fusionauth-free.cloud}"
REGION="${AWS_REGION:-us-east-2}"
NAMESPACE="account-app"
DATABASE="fusionauth_free_cloud"
PROJECT="$(cd "$(dirname "$0")/../../.." && pwd)"
TFVARS="$PROJECT/src/main/fusionauth/terraform/production/terraform.tfvars"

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

# 1. The image. The nodes are arm64. The tag is the commit, with the time added when files are changed but not
#    committed, so that a tag always names one image.
cd "$PROJECT"
TAG="$(git rev-parse --short HEAD)"
if [ -n "$(git status --porcelain)" ]; then
  TAG="$TAG-$(date +%Y%m%d%H%M%S)"
fi
REPOSITORY="$(output app_ecr_repository_url)"
IMAGE="$REPOSITORY:$TAG"

latte bundle
aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "${REPOSITORY%%/*}"
docker build --platform linux/arm64 --tag "$IMAGE" .
docker push "$IMAGE"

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

# 3. The namespace, and the database password, which is made once and kept when the Secret is written again
kubectl create namespace "$NAMESPACE" --dry-run=client --output yaml | kubectl apply --filename -
DB_PASSWORD=""
if kubectl get secret account-app --namespace "$NAMESPACE" > /dev/null 2>&1; then
  DB_PASSWORD="$(kubectl get secret account-app --namespace "$NAMESPACE" --output 'jsonpath={.data.DB_PASSWORD}' | base64 --decode)"
fi
if [ -z "$DB_PASSWORD" ]; then
  DB_PASSWORD="$(openssl rand -hex 32)"
fi

# 4. The role and the database. The app creates its own tables when it starts
DB_SECRET_ARN="$(output db_admin_secret_arn)"
ADMIN="$(aws secretsmanager get-secret-value --region "$REGION" --secret-id "$DB_SECRET_ARN" --query SecretString --output text)"
export PGHOST="${PGHOST:-127.0.0.1}"
export PGPORT="${PGPORT:-15432}"
export PGDATABASE="postgres"
export PGSSLMODE="require"
PGUSER="$(printf '%s' "$ADMIN" | sed -E 's/.*"username":"([^"]*)".*/\1/')"
PGPASSWORD="$(printf '%s' "$ADMIN" | sed -E 's/.*"password":"([^"]*)".*/\1/')"
export PGUSER PGPASSWORD

psql --quiet --no-psqlrc --set ON_ERROR_STOP=1 --set "name=$DATABASE" --set "password=$DB_PASSWORD" << 'SQL'
SELECT NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'name') AS no_role \gset
\if :no_role
  CREATE ROLE :"name" LOGIN CONNECTION LIMIT 50;
\endif
ALTER ROLE :"name" PASSWORD :'password';
GRANT :"name" TO CURRENT_USER;
SELECT NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = :'name') AS no_database \gset
\if :no_database
  CREATE DATABASE :"name" OWNER :"name";
\endif
REVOKE CONNECT ON DATABASE :"name" FROM PUBLIC;
SQL

# 5. The settings. Each one is an environment variable of the app: the setting's name in capitals, with _ for each dot
CLIENT_SECRET="$(sed -n 's/^client_secret *= *"\(.*\)"$/\1/p' "$TFVARS")"
if [ -z "$CLIENT_SECRET" ]; then
  echo "No client_secret in [$TFVARS]. Apply src/main/fusionauth/terraform/production first." >&2
  exit 1
fi

APP_API_KEY="$(sed -n 's/^app_api_key *= *"\(.*\)"$/\1/p' "$TFVARS")"
if [ -z "$APP_API_KEY" ]; then
  echo "No app_api_key in [$TFVARS]. Add one and apply src/main/fusionauth/terraform/production first." >&2
  exit 1
fi

SETTINGS="$(mktemp)"
cat > "$SETTINGS" << EOF
DB_PASSWORD=$DB_PASSWORD
DB_URL=jdbc:postgresql://$DB_ENDPOINT/$DATABASE?sslmode=require
DB_USERNAME=$DATABASE
FUSIONAUTH_APIKEY=$APP_API_KEY
FUSIONAUTH_CLIENTID=878677c9-39bc-4a3b-9b65-5c6976caf905
FUSIONAUTH_CLIENTSECRET=$CLIENT_SECRET
FUSIONAUTH_ISSUER=https://auth.$DOMAIN
PROVISIONING_ENABLED=true
PROVISIONING_APIKEY_SECRETARN=$(output api_key_secret_arn)
PROVISIONING_AWS_REGION=$REGION
PROVISIONING_CLOUDFRONT_CONNECTIONGROUPID=$(output connection_group_id)
PROVISIONING_CLOUDFRONT_DISTRIBUTIONID=$(output distribution_id)
PROVISIONING_DATABASE_SECRETARN=$DB_SECRET_ARN
PROVISIONING_DATABASE_URL=jdbc:postgresql://$DB_ENDPOINT/postgres?sslmode=require
PROVISIONING_EMAIL_IDENTITYARN=$(output mail_identity_arn)
PROVISIONING_FUSIONAUTH_IMAGE=$(output ecr_repository_url):$("$PROJECT/src/main/fusionauth/admin-ui/tag.sh")
PROVISIONING_KUBERNETES_CERTIFICATEAUTHORITY=$(output cluster_certificate_authority)
PROVISIONING_KUBERNETES_CLUSTER=$(output cluster_name)
PROVISIONING_KUBERNETES_GATEWAYNAME=fusionauth
PROVISIONING_KUBERNETES_URL=$(output cluster_endpoint)
PROVISIONING_LICENSE_SECRETARN=$(output license_secret_arn)
PROVISIONING_ROUTE53_ZONEID=$(output zone_id)
EOF
kubectl create secret generic account-app --namespace "$NAMESPACE" --from-env-file "$SETTINGS" \
  --dry-run=client --output yaml | kubectl apply --filename -
SETTINGS_VERSION="$(openssl dgst -sha256 -r "$SETTINGS" | cut -c 1-16)"

# 6. The app and its route
sed -e "s|{{image}}|$IMAGE|" \
    -e "s|{{domain}}|$DOMAIN|" \
    -e "s|{{settingsVersion}}|$SETTINGS_VERSION|" \
    "$PROJECT/src/main/kubernetes/account-app.yaml" | kubectl apply --filename -
kubectl rollout status deployment/account-app --namespace "$NAMESPACE" --timeout 10m

echo "The account app is running at https://$DOMAIN with the image [$IMAGE]."
