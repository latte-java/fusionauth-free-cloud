#!/usr/bin/env bash
#
# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Installs the FusionAuth that the account app logs its users in with, at auth.<domain>: its database and role, its
# Secret, and everything in src/main/kubernetes/auth.yaml. Run it once for a new cluster, after install-gateway.sh,
# and again after changing auth.yaml or VERSION below. Running it again changes nothing that is already right.
#
# Usage: install-auth.sh
#
# Needs the AWS CLI, logged in to the account, and kubectl, psql and openssl. The EKS API and the database are
# private, so run it on the admin host, or through the two SSM tunnels of the README. kubectl must point at the
# cluster. The database is reached at PGHOST and PGPORT, or 127.0.0.1 and 15432. The cluster is CLUSTER, or fafc. The
# region is AWS_REGION, or us-east-2. The domain is DOMAIN, or fusionauth-free.cloud.
#
# The database password and the API key are made here once, and stored nowhere but the Secret `fusionauth`.
set -euo pipefail

CLUSTER="${CLUSTER:-fafc}"
DOMAIN="${DOMAIN:-fusionauth-free.cloud}"
REGION="${AWS_REGION:-us-east-2}"
VERSION="1.72.0"
NAMESPACE="auth"
DATABASE="auth"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"

ACCOUNT="$(aws sts get-caller-identity --query Account --output text)"
IMAGE="${ACCOUNT}.dkr.ecr.${REGION}.amazonaws.com/fusionauth/fusionauth-app:${VERSION}"
VPC_ID="$(aws eks describe-cluster --region "$REGION" --name "$CLUSTER" --query cluster.resourcesVpcConfig.vpcId --output text)"
VPC_CIDR="$(aws ec2 describe-vpcs --region "$REGION" --vpc-ids "$VPC_ID" --query 'Vpcs[0].CidrBlock' --output text)"
DB="$(aws rds describe-db-instances --region "$REGION" --db-instance-identifier "$CLUSTER" \
  --query 'DBInstances[0].[Endpoint.Address,Endpoint.Port,MasterUserSecret.SecretArn]' --output text)"
read -r DB_HOST DB_PORT DB_SECRET_ARN <<< "$DB"

# 1. The namespace, and the Secret with the two values that are made once
kubectl create namespace "$NAMESPACE" --dry-run=client --output yaml | kubectl apply --filename -
if ! kubectl get secret fusionauth --namespace "$NAMESPACE" > /dev/null 2>&1; then
  kubectl create secret generic fusionauth --namespace "$NAMESPACE" \
    --from-literal "database-password=$(openssl rand -hex 32)" \
    --from-literal "api-key=$(openssl rand -hex 32)"
fi

# 2. The role and the database, with the same statements that the account app uses for an instance
ADMIN="$(aws secretsmanager get-secret-value --region "$REGION" --secret-id "$DB_SECRET_ARN" --query SecretString --output text)"
export PGHOST="${PGHOST:-127.0.0.1}"
export PGPORT="${PGPORT:-15432}"
export PGDATABASE="postgres"
export PGSSLMODE="require"
PGUSER="$(printf '%s' "$ADMIN" | sed -E 's/.*"username":"([^"]*)".*/\1/')"
PGPASSWORD="$(printf '%s' "$ADMIN" | sed -E 's/.*"password":"([^"]*)".*/\1/')"
export PGUSER PGPASSWORD
ROLE_PASSWORD="$(kubectl get secret fusionauth --namespace "$NAMESPACE" --output 'jsonpath={.data.database-password}' | base64 --decode)"

psql --quiet --no-psqlrc --set ON_ERROR_STOP=1 --set "name=$DATABASE" --set "password=$ROLE_PASSWORD" << 'SQL'
SELECT NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = :'name') AS no_role \gset
\if :no_role
  CREATE ROLE :"name" LOGIN CONNECTION LIMIT 25;
\endif
ALTER ROLE :"name" PASSWORD :'password';
GRANT :"name" TO CURRENT_USER;
SELECT NOT EXISTS (SELECT 1 FROM pg_database WHERE datname = :'name') AS no_database \gset
\if :no_database
  CREATE DATABASE :"name" OWNER :"name";
\endif
REVOKE CONNECT ON DATABASE :"name" FROM PUBLIC;
SQL

# 3. The kickstart file, which only creates the API key
kubectl create configmap kickstart --namespace "$NAMESPACE" \
  --from-file "$ROOT/fusionauth/kickstart/kickstart.json" --dry-run=client --output yaml | kubectl apply --filename -

# 4. FusionAuth and its route
sed -e "s|{{image}}|$IMAGE|" \
    -e "s|{{databaseURL}}|jdbc:postgresql://$DB_HOST:$DB_PORT/$DATABASE?sslmode=require|" \
    -e "s|{{domain}}|$DOMAIN|" \
    -e "s|{{vpcCIDR}}|$VPC_CIDR|" \
    "$ROOT/kubernetes/auth.yaml" | kubectl apply --filename -
kubectl rollout status deployment/fusionauth --namespace "$NAMESPACE" --timeout 10m

echo "FusionAuth is running. Configure it with tofu apply in src/main/fusionauth/terraform/production."
