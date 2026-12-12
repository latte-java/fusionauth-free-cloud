#!/usr/bin/env bash
#
# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Builds the FusionAuth image of the customer instances and pushes it to the ECR repository that the cluster pulls
# from. The image is stock FusionAuth, of the version in src/main/fusionauth/admin-ui/VERSION, with the restyled
# admin UI files of src/main/fusionauth/admin-ui/web copied over it.
#
# Usage: build-fusionauth.sh
#
# Run it after committing a change to the overlay, then run deploy-app.sh, which makes the account app use the new
# image. The tag is the FusionAuth version and a hash of the overlay, so every change to the overlay gets a new tag.
#
# Needs the AWS CLI, logged in to the account, and Docker with buildx. The region is AWS_REGION, or us-east-2. The
# image is built for PLATFORMS, or linux/arm64, which is what the nodes run.
# The last line it prints is the setting that makes the account app use the image.
set -euo pipefail

ADMIN_UI="$(cd "$(dirname "$0")/../fusionauth/admin-ui" && pwd)"
PLATFORMS="${PLATFORMS:-linux/arm64}"
REGION="${AWS_REGION:-us-east-2}"
ACCOUNT="$(aws sts get-caller-identity --query Account --output text)"
REGISTRY="${ACCOUNT}.dkr.ecr.${REGION}.amazonaws.com"
VERSION="$(tr -d '[:space:]' < "$ADMIN_UI/VERSION")"
TARGET="${REGISTRY}/fusionauth/fusionauth-app:$("$ADMIN_UI/tag.sh")"

aws ecr get-login-password --region "$REGION" | docker login --username AWS --password-stdin "$REGISTRY"
docker buildx build --platform "$PLATFORMS" --build-arg "VERSION=$VERSION" --tag "$TARGET" --push "$ADMIN_UI"

echo "provisioning.fusionauth.image=${TARGET}"
