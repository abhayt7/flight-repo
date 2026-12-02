#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
BASE_URL="${BASE_URL:-http://localhost:8088}"
COMPOSE=(docker compose --env-file .env -f deploy/local/docker-compose.yml)
printf 'Checking frontend at %s ...\n' "$BASE_URL"
curl --fail --silent --show-error "$BASE_URL/" >/dev/null
printf 'Frontend reachable.\n'
for service in mysql reservation checkin frontend; do
  cid="$("${COMPOSE[@]}" ps -q "$service")"
  [[ -n "$cid" ]] || { echo "$service container is missing" >&2; exit 1; }
  state="$(docker inspect --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' "$cid")"
  printf '%-12s %s\n' "$service" "$state"
  [[ "$state" == "healthy" ]]
done
printf '\nNow manually test registration, login, flight search, booking, ticket download and check-in in the browser.\n'
