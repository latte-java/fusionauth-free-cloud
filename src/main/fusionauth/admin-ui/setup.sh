#!/usr/bin/env bash
#
# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Fills the working copy in .fusionauth: the stock FusionAuth of the version in VERSION, with the overlay in `web`
# copied over it. Run it on a new machine, and after pulling a commit that changed the overlay or VERSION.
#
# Usage: setup.sh [--force]
#
# It stops if the working copy holds a change that the overlay does not. --force drops such changes.
#
# Needs curl and unzip. The settings in .fusionauth/config, the logs, and the Java that FusionAuth downloaded are kept.
set -euo pipefail
source "$(dirname "$0")/lib.sh"

if [ "${1:-}" != "--force" ]; then
  check_collected
fi

install_working_copy
echo "The working copy in [$WORK] is FusionAuth $VERSION with the overlay."
