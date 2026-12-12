#!/usr/bin/env bash
#
# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Prints the tag of the Docker image of the committed overlay, such as 1.70.1-0123456789ab. The scripts in
# src/main/scripts use it, so the image that is built and the image that the account app asks for cannot differ.
#
# Usage: tag.sh
set -euo pipefail
source "$(dirname "$0")/lib.sh"

image_tag
