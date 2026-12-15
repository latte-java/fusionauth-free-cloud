#!/usr/bin/env bash
#
# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Copies the changes of the working copy in .fusionauth into the overlay in `web`, so that they can be committed. Run
# it after changing a template, a script or src/main/tailwind/admin.css, and before building the image.
#
# Usage: collect.sh
#
# It builds the stylesheet first, then replaces the overlay with every file under .fusionauth/fusionauth-app/web that
# differs from the stock file, or that stock does not have. A file changed back to stock leaves the overlay. It also
# writes a hash of the overlay's static files into admin.ftl, so that browsers fetch a changed stylesheet or script.
#
# Needs npm, curl and unzip.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

build_stylesheet
collect_into "$TEMP/collected"
stamp_asset_hash "$TEMP/collected"
rm -rf "$OVERLAY"
mv "$TEMP/collected" "$OVERLAY"

echo "The overlay holds $(find "$OVERLAY" -type f | wc -l | tr -d ' ') files. The image tag is now $(image_tag)."
