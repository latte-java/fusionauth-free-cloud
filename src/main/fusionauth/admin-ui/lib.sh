#!/usr/bin/env bash
#
# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Shared by the scripts in this directory. It is sourced, not run.
#
# Words used here and in the scripts:
#
#   stock         The files of a FusionAuth version as FusionAuth ships them, from fusionauth-app-<version>.zip.
#   working copy  The FusionAuth in .fusionauth that runs locally. The templates are edited there.
#   overlay       The files in `web` next to this file: every file of the working copy's `web` directory that differs
#                 from stock. It is committed, and the Docker image copies it over the stock files.

ADMIN_UI="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT="$(cd "$ADMIN_UI/../../../.." && pwd)"
OVERLAY="$ADMIN_UI/web"
TAILWIND="$PROJECT/src/main/tailwind"
VERSION="$(tr -d '[:space:]' < "$ADMIN_UI/VERSION")"
WORK="$PROJECT/.fusionauth"

# The stylesheet is built by Tailwind, so it is never merged or compared by hand.
STYLESHEET="static/css/entrypoints/fusionauth-admin.css"

TEMP="$(mktemp -d)"
trap 'rm -rf "$TEMP"' EXIT

fail() {
  echo "$*" >&2
  exit 1
}

# Prints the path of the zip of a version. Downloads it into the working copy first if it is not there.
stock_zip() {
  local version="$1"
  local zip="$WORK/fusionauth-app-$version.zip"
  if [ ! -f "$zip" ]; then
    mkdir -p "$WORK"
    echo "Downloading FusionAuth $version" >&2
    curl --fail --location --silent --show-error --output "$zip.part" \
      "https://files.fusionauth.io/products/fusionauth/$version/fusionauth-app-$version.zip" \
      || fail "Unable to download FusionAuth [$version]"
    mv "$zip.part" "$zip"
  fi
  echo "$zip"
}

# Prints the path of the stock `web` directory of a version, extracted to a temporary directory.
stock_web() {
  local version="$1"
  local zip
  zip="$(stock_zip "$version")"
  if [ ! -d "$TEMP/stock-$version" ]; then
    mkdir -p "$TEMP/stock-$version"
    unzip -q "$zip" 'fusionauth-app/web/*' -d "$TEMP/stock-$version"
  fi
  echo "$TEMP/stock-$version/fusionauth-app/web"
}

# Prints the version of the working copy. A working copy made before these scripts has no record, and is the
# version in VERSION.
work_version() {
  if [ -f "$WORK/VERSION" ]; then
    tr -d '[:space:]' < "$WORK/VERSION"
  else
    echo "$VERSION"
  fi
}

# Copies every file of the working copy that differs from stock, or that stock does not have, into a directory.
# Stops if the working copy lacks a stock file, because the overlay cannot delete a file from the image.
collect_into() {
  local target="$1"
  local stock
  stock="$(stock_web "$(work_version)")"
  [ -d "$WORK/fusionauth-app/web" ] || fail "There is no working copy in [$WORK]. Run setup.sh."

  local missing
  missing="$(cd "$stock" && find . -type f | while read -r file; do
    [ -f "$WORK/fusionauth-app/web/$file" ] || echo "  ${file#./}"
  done)"
  [ -z "$missing" ] || fail "The working copy lacks these stock files. Put them back, or empty them instead:
$missing"

  mkdir -p "$target"
  (cd "$WORK/fusionauth-app/web" && find . -type f ! -name .DS_Store) | while read -r file; do
    file="${file#./}"
    if ! cmp -s "$stock/$file" "$WORK/fusionauth-app/web/$file"; then
      mkdir -p "$target/$(dirname "$file")"
      cp "$WORK/fusionauth-app/web/$file" "$target/$file"
    fi
  done
}

# Stops if the working copy holds a change that the overlay does not, so that no script throws work away.
check_collected() {
  [ -d "$WORK/fusionauth-app/web" ] || return 0
  collect_into "$TEMP/collected"
  local difference
  difference="$(diff -rq "$OVERLAY" "$TEMP/collected" 2>&1 || true)"
  rm -rf "$TEMP/collected"
  [ -z "$difference" ] || fail "The working copy and the overlay differ. Run collect.sh to keep the working copy's changes, or
setup.sh --force to drop them:
$difference"
}

# Replaces the working copy's FusionAuth with stock of VERSION plus the overlay. The settings, the logs and the
# Java that FusionAuth downloaded are kept.
install_working_copy() {
  # The files of a running FusionAuth must not be replaced under it
  if pgrep -f "$WORK/java/current/bin/java" > /dev/null 2>&1; then
    fail "The FusionAuth in [$WORK] is running. Stop it, and the stylesheet watcher, then run this again."
  fi

  local zip
  zip="$(stock_zip "$VERSION")"
  # -n keeps what is there, so config/fusionauth.properties survives
  unzip -q -n "$zip" -x 'fusionauth-app/*' -d "$WORK"
  rm -rf "$WORK/fusionauth-app"
  unzip -q "$zip" 'fusionauth-app/*' -d "$WORK"

  # admin.css imports the stock stylesheet from here
  mkdir -p "$WORK/original"
  cp "$WORK/fusionauth-app/web/$STYLESHEET" "$WORK/original/fusionauth-admin.css"

  cp -R "$OVERLAY/." "$WORK/fusionauth-app/web/"
  echo "$VERSION" > "$WORK/VERSION"
}

# Builds the stylesheet into the working copy.
build_stylesheet() {
  [ -d "$TAILWIND/node_modules" ] || (cd "$TAILWIND" && npm install)
  (cd "$TAILWIND" && npm run --silent build:admin)
}

# Prints a short hash of the names and contents of the files under the given paths, relative to the current directory.
hash_files() {
  find "$@" -type f ! -name .DS_Store | LC_ALL=C sort | while read -r file; do
    echo "$file"
    shasum -a 256 < "$file"
  done | shasum -a 256 | cut -c 1-12
}

# Prints the tag of the Docker image: the FusionAuth version, then a hash of everything that goes into the image.
# A changed overlay gives a new tag, which matters because the cluster never pulls a tag it already holds.
image_tag() {
  echo "$VERSION-$(cd "$ADMIN_UI" && hash_files Dockerfile web)"
}

# Writes a hash of the static files of a collected overlay into its admin.ftl and the working copy's. admin.ftl adds it
# to the addresses of the stylesheet and scripts, which the browser keeps for a week, so that a changed overlay is not
# shown with the stylesheet and scripts of the one before it.
stamp_asset_hash() {
  local overlay="$1"
  local hash layout
  hash="$(cd "$overlay" && hash_files static)"
  for layout in "$overlay/templates/_layouts/admin.ftl" "$WORK/fusionauth-app/web/templates/_layouts/admin.ftl"; do
    sed -i.bak "s/^\[#local version = version + \"-[0-9a-f]*\"\/\]$/[#local version = version + \"-$hash\"\/]/" "$layout"
    rm "$layout.bak"
    grep -q "^\[#local version = version + \"-$hash\"/\]$" "$layout" || fail "Unable to write the asset hash into [$layout]"
  done
}
