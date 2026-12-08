#!/usr/bin/env bash
#
# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Copies one version of the FusionAuth image from Docker Hub to the ECR repository that the cluster pulls from.
# The copy is made between the two registries, for every CPU type the image supports. Nothing is pulled to this
# machine.
#
# Usage: mirror-fusionauth.sh <version>     For example: mirror-fusionauth.sh 1.70.1
#
# Needs the AWS CLI, logged in to the account, and Docker with buildx. The region is AWS_REGION, or us-east-2.
# The last line it prints is the setting that makes the account app use the copied image.
set -euo pipefail

VERSION="${1:?Usage: mirror-fusionauth.sh <version>}"
REGION="${AWS_REGION:-us-east-2}"
ACCOUNT="$(aws sts get-caller-identity --query Account --output text)"
REGISTRY="${ACCOUNT}.dkr.ecr.${REGION}.amazonaws.com"
SOURCE="fusionauth/fusionauth-app:${VERSION}"
TARGET="${REGISTRY}/fusionauth/fusionauth-app:${VERSION}"

aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$REGISTRY"
docker buildx imagetools create --tag "$TARGET" "$SOURCE"

echo "provisioning.fusionauth.image=${TARGET}"
