#!/bin/sh
# Configures the local FusionAuth with Terraform: the theme, the email template, the tenant, the application and the
# users (terraform/local). Run it after `docker compose up -d`, and again after changing any of those. `latte fusionauth`
# runs it. Safe to run again.
set -e
cd "$(dirname "$0")"

if ! command -v tofu >/dev/null 2>&1; then
  echo "OpenTofu is not installed. Run: brew install opentofu" >&2
  exit 1
fi

# The same host and API key that terraform/local/main.tf uses. FusionAuth is ready once kickstart has created the key.
HOST="${TF_VAR_host:-https://auth.fusionauth-free-cloud.test}"
API_KEY="$(sed -n 's/.*KICKSTART_API_KEY:-\(.*\)}.*/\1/p' docker-compose.yml)"

printf 'Waiting for FusionAuth at [%s]' "$HOST"
TRIES=0
until curl --silent --fail --output /dev/null --header "Authorization: $API_KEY" "$HOST/api/tenant"; do
  TRIES=$((TRIES + 1))
  if [ "$TRIES" -gt 90 ]; then
    printf '\nFusionAuth did not answer. Start it with `docker compose up -d` in src/main/fusionauth.\n' >&2
    exit 1
  fi
  printf '.'
  sleep 2
done
printf '\n'

cd terraform/local
if [ ! -d .terraform ]; then
  tofu init -input=false
fi
tofu apply -auto-approve -input=false "$@"
