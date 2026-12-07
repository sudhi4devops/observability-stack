#!/usr/bin/env sh
# Alertmanager does not expand environment variables itself.
# Render alertmanager.yml with values from .env before starting the stack.
set -eu
cd "$(dirname "$0")"
if [ -f ../.env ]; then
  set -a
  # shellcheck disable=SC1091
  . ../.env
  set +a
fi
envsubst < alertmanager.yml > alertmanager.rendered.yml
echo "wrote alertmanager/alertmanager.rendered.yml"
