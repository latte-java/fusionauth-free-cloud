#!/usr/bin/env bash
#
# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Installs what carries a request from the internal ALB to an instance: the AWS Load Balancer Controller, Envoy
# Gateway, and the gateway itself. Run it once for a new cluster, and again to upgrade either one after changing its
# version below. Running it again changes nothing that is already right.
#
# Usage: install-gateway.sh
#
# Needs the AWS CLI, logged in to the account, and helm and kubectl, pointed at the cluster. The EKS API is private,
# so run it on the admin host, or through an SSM tunnel to the API. The cluster is CLUSTER, or fafc. The region is
# AWS_REGION, or us-east-2. The domain is DOMAIN, or fusionauth-free.cloud.
set -euo pipefail

CLUSTER="${CLUSTER:-fafc}"
DOMAIN="${DOMAIN:-fusionauth-free.cloud}"
REGION="${AWS_REGION:-us-east-2}"
ENVOY_GATEWAY_VERSION="v1.10.0"
LOAD_BALANCER_CONTROLLER_VERSION="3.7.1"
NAMESPACE="envoy-gateway-system"
MANIFESTS="$(cd "$(dirname "$0")/../kubernetes" && pwd)"
VPC_ID="$(aws eks describe-cluster --region "$REGION" --name "$CLUSTER" --query cluster.resourcesVpcConfig.vpcId --output text)"

# 1. The controller that registers the gateway pods with the ALB
helm upgrade --install aws-load-balancer-controller aws-load-balancer-controller \
  --repo https://aws.github.io/eks-charts --version "$LOAD_BALANCER_CONTROLLER_VERSION" \
  --namespace kube-system \
  --values "$MANIFESTS/aws-load-balancer-controller-values.yaml" \
  --set "clusterName=$CLUSTER" --set "region=$REGION" --set "vpcId=$VPC_ID" \
  --wait --timeout 5m

# 2. Envoy Gateway, which also installs the Gateway API
helm upgrade --install envoy-gateway oci://docker.io/envoyproxy/gateway-helm \
  --version "$ENVOY_GATEWAY_VERSION" \
  --namespace "$NAMESPACE" --create-namespace \
  --wait --timeout 5m

# 3. The certificate that the gateway shows the ALB. The ALB does not check the certificate of a target, so the
#    gateway signs its own. It is made once, and its key is stored nowhere but the cluster.
if ! kubectl get secret fusionauth-gateway-tls --namespace "$NAMESPACE" > /dev/null 2>&1; then
  TLS="$(mktemp -d)"
  trap 'rm -rf "$TLS"' EXIT
  openssl req -x509 -newkey rsa:2048 -nodes -days 3650 -subj "/CN=*.origin.$DOMAIN" \
    -keyout "$TLS/tls.key" -out "$TLS/tls.crt" 2> /dev/null
  kubectl create secret tls fusionauth-gateway-tls --namespace "$NAMESPACE" --cert "$TLS/tls.crt" --key "$TLS/tls.key"
fi

# 4. The gateway, and its tie to the ALB target group
kubectl apply --filename "$MANIFESTS/gateway.yaml"
kubectl wait gateway/fusionauth --namespace "$NAMESPACE" --for condition=Programmed --timeout 5m
sed "s/{{targetGroupName}}/$CLUSTER-gateway/" "$MANIFESTS/target-group-binding.yaml" | kubectl apply --filename -

echo "provisioning.kubernetes.gatewayName=fusionauth"
