#!/bin/sh
# One-time local setup: the mkcert root CA, a TLS certificate for the local names, and the .env file. Safe to run again.
set -e
cd "$(dirname "$0")"

NAMES="$(./check-hosts.sh --names)"

if ! command -v mkcert >/dev/null 2>&1; then
  echo "mkcert is not installed. Run: brew install mkcert nss" >&2
  exit 1
fi

# Installs the root CA into the system, Firefox (nss) and Java trust stores. The Java store is the one that belongs to
# the `java` on PATH, asked from java itself so version-manager shims and Homebrew's libexec layout both work. An
# unrelated JAVA_HOME in the shell is ignored. The app and the tests call FusionAuth over https, so the JDK they run
# on must trust the root CA.
JAVA_HOME="$(java -XshowSettings:properties -version 2>&1 | sed -n 's/^ *java.home = //p')"
if [ ! -f "$JAVA_HOME/lib/security/cacerts" ]; then
  echo "No Java trust store at [$JAVA_HOME/lib/security/cacerts]." >&2
  exit 1
fi
export JAVA_HOME
echo "Java trust store: [$JAVA_HOME]"
mkcert -install
# shellcheck disable=SC2086
mkcert -cert-file certs/fusionauth-free-cloud.test.pem -key-file certs/fusionauth-free-cloud.test-key.pem $NAMES

if [ -f .env ]; then
  echo ".env already exists, leaving it alone."
else
  cp .env.template .env
  echo "Created .env from .env.template."
fi

./check-hosts.sh
