# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# The email relay: Postfix, which takes the email of the instances and sends it on through Amazon SES, and Dovecot,
# which only checks the logins for Postfix. See docs/design/2026-12-13-email-relay-design.md.
#
# The mail filter that Postfix asks about every message is not in this image. It is the account app's image, run
# beside this one in the same pod.
FROM debian:bookworm-slim

# Postfix is installed with no configuration of its own, because every file it reads is written below.
RUN echo "postfix postfix/main_mailer_type select No configuration" | debconf-set-selections \
    && apt-get update \
    && DEBIAN_FRONTEND=noninteractive apt-get install --yes --no-install-recommends \
        ca-certificates dovecot-core dovecot-pgsql libsasl2-modules postfix \
    && rm -rf /var/lib/apt/lists/*

COPY main.cf master.cf /etc/postfix/
COPY dovecot.conf /etc/dovecot/dovecot.conf
COPY entrypoint.sh /entrypoint.sh

EXPOSE 587

CMD ["/entrypoint.sh"]
