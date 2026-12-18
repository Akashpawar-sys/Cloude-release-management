#!/usr/bin/env bash
set -Eeuo pipefail
APP_DIR="/opt/ecrmp"; ENV_FILE="$APP_DIR/.env"; COMPOSE="$APP_DIR/docker-compose.yml"
PREV_FILE="$APP_DIR/.previous-release"
[[ -s "$PREV_FILE" ]] || { echo "No previous release recorded" >&2; exit 1; }
PREVIOUS="$(cat "$PREV_FILE")"
CURRENT="$(grep '^APP_IMAGE=' "$ENV_FILE" | cut -d= -f2- || true)"
docker pull "$PREVIOUS"
sed "s#^APP_IMAGE=.*#APP_IMAGE=$PREVIOUS#;s#^APP_VERSION=.*#APP_VERSION=rollback#" "$ENV_FILE" > "$ENV_FILE.rollback"
mv "$ENV_FILE.rollback" "$ENV_FILE"
docker compose --env-file "$ENV_FILE" -f "$COMPOSE" up -d app
for i in $(seq 1 24); do
  if curl --fail --silent http://127.0.0.1:8080/health >/dev/null; then
    [[ -n "$CURRENT" ]] && echo "$CURRENT" > "$PREV_FILE"
    echo "Rollback successful: $PREVIOUS"; exit 0
  fi
  sleep 5
done
echo "Rollback health check failed" >&2; exit 1
