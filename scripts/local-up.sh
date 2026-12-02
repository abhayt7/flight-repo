#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ ! -f .env ]]; then
  cp .env.example .env
  echo "Created .env. Edit it and set strong local-only passwords, then rerun."
  exit 1
fi
docker compose --env-file .env -f deploy/local/docker-compose.yml config >/dev/null
docker compose --env-file .env -f deploy/local/docker-compose.yml build
docker compose --env-file .env -f deploy/local/docker-compose.yml up -d
docker compose --env-file .env -f deploy/local/docker-compose.yml ps
