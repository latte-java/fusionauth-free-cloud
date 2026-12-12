# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# The FusionAuth image of the customer instances: stock FusionAuth, with the restyled admin UI files in `web` copied
# over FusionAuth's own. src/main/scripts/build-fusionauth.sh builds it, with VERSION from the file of that name.
ARG VERSION
FROM fusionauth/fusionauth-app:${VERSION}

COPY --chown=fusionauth:fusionauth web/ /usr/local/fusionauth/fusionauth-app/web/
