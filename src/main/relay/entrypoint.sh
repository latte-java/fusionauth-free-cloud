#!/usr/bin/env bash
#
# Copyright (c) 2026 The Latte Project
# SPDX-License-Identifier: MIT
#
# Starts the email relay: writes the settings that differ from one place to another, then runs Dovecot and Postfix
# until either of them stops.
#
# The settings are environment variables:
#   RELAY_HOSTNAME            The name that Postfix gives itself.
#   RELAY_DB_HOST, RELAY_DB_PORT, RELAY_DB_NAME, RELAY_DB_USERNAME, RELAY_DB_PASSWORD
#                             The account database, and the role that reads the view smtp_logins.
#   RELAY_DB_SSLMODE          How the database connection is protected. `require` unless set.
#   RELAY_UPSTREAM            The next hop, such as [email-smtp.us-east-2.amazonaws.com]:587.
#   RELAY_UPSTREAM_USERNAME, RELAY_UPSTREAM_PASSWORD
#                             The login to the next hop. Without them, Postfix does not log in.
#   RELAY_UPSTREAM_TLS        The TLS level of the connection to the next hop. `encrypt` unless set.
set -euo pipefail

required() {
  if [ -z "${!1:-}" ]; then
    echo "The environment variable [$1] is not set." >&2
    exit 1
  fi
}

for name in RELAY_HOSTNAME RELAY_DB_HOST RELAY_DB_NAME RELAY_DB_USERNAME RELAY_DB_PASSWORD RELAY_UPSTREAM; do
  required "$name"
done

# Dovecot. The file holds the database password, so only root and Dovecot may read it.
umask 077
cat > /etc/dovecot/dovecot-sql.conf.ext << SQL
driver = pgsql
connect = host=$RELAY_DB_HOST port=${RELAY_DB_PORT:-5432} dbname=$RELAY_DB_NAME user=$RELAY_DB_USERNAME password=$RELAY_DB_PASSWORD sslmode=${RELAY_DB_SSLMODE:-require}
default_pass_scheme = SSHA256
password_query = SELECT username AS "user", password FROM smtp_logins WHERE username = '%u'
SQL
chown root:dovecot /etc/dovecot/dovecot-sql.conf.ext
chmod 640 /etc/dovecot/dovecot-sql.conf.ext

# Postfix
postconf -e "myhostname = $RELAY_HOSTNAME" "relayhost = $RELAY_UPSTREAM" "smtp_tls_security_level = ${RELAY_UPSTREAM_TLS:-encrypt}"
if [ -n "${RELAY_UPSTREAM_USERNAME:-}" ]; then
  required RELAY_UPSTREAM_PASSWORD
  printf '%s %s:%s\n' "$RELAY_UPSTREAM" "$RELAY_UPSTREAM_USERNAME" "$RELAY_UPSTREAM_PASSWORD" > /etc/postfix/sasl_passwd
  postconf -e "smtp_sasl_auth_enable = yes" "smtp_sasl_password_maps = texthash:/etc/postfix/sasl_passwd"
else
  postconf -e "smtp_sasl_auth_enable = no"
fi
umask 022

# Postfix looks names up with the files of its queue directory when a service asks for them there
mkdir -p /var/spool/postfix/etc
cp /etc/resolv.conf /etc/services /etc/hosts /var/spool/postfix/etc/

dovecot -F &
postfix start-fg &

# Either one stopping stops the container, so that Kubernetes starts both again
wait -n
echo "Dovecot or Postfix has stopped. Stopping the relay." >&2
exit 1
