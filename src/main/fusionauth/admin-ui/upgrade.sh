#!/usr/bin/env bash
#
# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Moves the overlay in `web` to another FusionAuth version. Every overlay file is merged three ways: our file, the
# stock file of the version in VERSION, and the stock file of the new version. So a change that FusionAuth made to a
# file we also changed is kept, and where both changed the same lines, the file gets conflict markers.
#
# Usage: upgrade.sh <version>     For example: upgrade.sh 1.72.0
#
# It then writes VERSION, replaces the working copy in .fusionauth with the new version plus the merged overlay, and
# builds the stylesheet. It stops before changing anything if the working copy holds a change that the overlay does
# not.
#
# Afterwards:
#
#   1. Fix the files it lists, in .fusionauth, and look at the pages.
#   2. Check the tokens in src/main/tailwind/admin.css against the new stock stylesheet in .fusionauth/original.
#   3. Run collect.sh, and commit.
#
# Needs git, npm, curl and unzip.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

NEW_VERSION="${1:?Usage: upgrade.sh <version>}"
[ "$NEW_VERSION" != "$VERSION" ] || fail "The overlay is already at [$VERSION]"
[ "$(work_version)" = "$VERSION" ] || fail "The working copy is at [$(work_version)] and the overlay at [$VERSION]. Run setup.sh first."
check_collected

OLD="$(stock_web "$VERSION")"
NEW="$(stock_web "$NEW_VERSION")"

merged=0
problems=""
while read -r file; do
  file="${file#./}"
  [ "$file" != "$STYLESHEET" ] || continue

  if [ ! -f "$OLD/$file" ]; then
    # A file we added. It is only a problem if FusionAuth now ships a file of the same name.
    if [ -f "$NEW/$file" ]; then
      problems="$problems
  $file: we added it, and FusionAuth $NEW_VERSION now ships a file of that name. Ours is kept"
    fi
  elif [ ! -f "$NEW/$file" ]; then
    problems="$problems
  $file: FusionAuth $NEW_VERSION no longer ships it. Ours is kept. Delete it from .fusionauth if nothing uses it"
  elif ! git merge-file -L ours -L "$VERSION" -L "$NEW_VERSION" "$OVERLAY/$file" "$OLD/$file" "$NEW/$file" > /dev/null 2>&1; then
    problems="$problems
  $file: conflict markers"
  else
    merged=$((merged + 1))
  fi
done < <(cd "$OVERLAY" && find . -type f | LC_ALL=C sort)

echo "$NEW_VERSION" > "$ADMIN_UI/VERSION"
VERSION="$NEW_VERSION"
install_working_copy
build_stylesheet
cp "$WORK/fusionauth-app/web/$STYLESHEET" "$OVERLAY/$STYLESHEET"

echo "The overlay and the working copy are at FusionAuth $NEW_VERSION. $merged files merged cleanly."
if [ -n "$problems" ]; then
  echo "Fix these under [$WORK/fusionauth-app/web], then run collect.sh:$problems"
fi
