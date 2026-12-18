#!/usr/bin/env bash
set -Eeuo pipefail
TAG="${1:?Usage: deploy.sh <tag>}"
APP_DIR="/opt/ecrmp"
ENV_FILE="$APP_DIR/.env"
COMPOSE="$APP_DIR/docker-compose.yml"
REPO="${IMAGE_REPOSITORY:-ghcr.io/OWNER/REPOSITORY}"
IMAGE="$REPO:$TAG"
[[ "$TAG" =~ ^[A-Za-z0-9._-]+$ ]] || { echo "Invalid tag" >&2; exit 2; }
cd "$APP_DIR"
PREVIOUS="$(grep '^APP_IMAGE=' "$ENV_FILE" 2>/dev/null | cut -d= -f2- || true)"
docker pull "$IMAGE"
cat > "$ENV_FILE.new" <<EOF
APP_IMAGE=$IMAGE
APP_VERSION=$TAG
APP_ENV=production
GRAFANA_ADMIN_USER=admin
GRAFANA_ADMIN_PASSWORD=${GRAFANA_ADMIN_PASSWORD:-CHANGE_ME_BEFORE_MONITORING}
EOF
chmod 600 "$ENV_FILE.new"; mv "$ENV_FILE.new" "$ENV_FILE"
docker compose --env-file "$ENV_FILE" -f "$COMPOSE" up -d app
ok=0
for i in $(seq 1 24); do
  if curl --fail --silent http://127.0.0.1:8080/health >/dev/null; then ok=1; break; fi
  sleep 5
done
if [[ "$ok" -eq 1 ]]; then
  if [[ -n "$PREVIOUS" && "$PREVIOUS" != "$IMAGE" ]]; then echo "$PREVIOUS" > "$APP_DIR/.previous-release"; fi
  echo "$IMAGE" > "$APP_DIR/.last-known-good"
  echo "Release successful: $IMAGE"; exit 0
fi
echo "Health check failed for $IMAGE" >&2
if [[ -n "$PREVIOUS" ]]; then
  sed "s#^APP_IMAGE=.*#APP_IMAGE=$PREVIOUS#;s#^APP_VERSION=.*#APP_VERSION=rollback#" "$ENV_FILE" > "$ENV_FILE.rollback"
  mv "$ENV_FILE.rollback" "$ENV_FILE"
  docker compose --env-file "$ENV_FILE" -f "$COMPOSE" up -d app
else
  echo "No previous image known; manual intervention required." >&2
fi
exit 1
