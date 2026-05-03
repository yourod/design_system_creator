#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PREVIEW_PORT="${PREVIEW_PORT:-8080}"
COMPOSE_FILE="$ROOT_DIR/core/docker-compose.yml"
FLUTTER_TOOLCHAIN_IMAGE="${FLUTTER_TOOLCHAIN_IMAGE:-design_system_flutter_toolchain:local}"
FORCE_DOCKER_BUILD="${FORCE_DOCKER_BUILD:-0}"

compose() {
  if docker compose version >/dev/null 2>&1; then
    REPO_ROOT="$ROOT_DIR" docker compose -f "$COMPOSE_FILE" "$@"
    return
  fi

  if command -v docker-compose >/dev/null 2>&1; then
    REPO_ROOT="$ROOT_DIR" docker-compose -f "$COMPOSE_FILE" "$@"
    return
  fi

  echo "Docker Compose is not installed or not available in PATH." >&2
  exit 1
}

ensure_toolchain_image() {
  if [[ "$FORCE_DOCKER_BUILD" != "1" ]] &&
    docker image inspect "$FLUTTER_TOOLCHAIN_IMAGE" >/dev/null 2>&1; then
    echo "[1/4] Docker toolchain image already exists: $FLUTTER_TOOLCHAIN_IMAGE"
    echo "      Set FORCE_DOCKER_BUILD=1 to rebuild it."
    return
  fi

  echo "[1/4] Building Docker toolchain image..."
  if compose build generator preview_builder; then
    return
  fi

  cat >&2 <<EOF

Failed to build Docker toolchain image.

Docker could not resolve or pull the Flutter base image. This is usually a
network/DNS issue with ghcr.io, or the base image is not available locally.

Options:
  1. Retry when Docker can reach ghcr.io.
  2. Pre-pull the base image:
       docker pull ghcr.io/cirruslabs/flutter:beta
  3. Use another local/prebuilt Flutter image:
       FLUTTER_TOOLCHAIN_IMAGE=your_flutter_image:tag ./scripts/up.sh
  4. Force rebuild when network is available:
       FORCE_DOCKER_BUILD=1 ./scripts/up.sh

EOF
  exit 1
}

echo "[0/4] Stopping existing preview server..."
compose rm -sf preview_server >/dev/null 2>&1 || true

ensure_toolchain_image

echo "[2/4] Validating YAML and generating design system..."
compose run --rm generator

echo "[3/4] Building Flutter Web preview..."
compose run --rm preview_builder

echo "[4/4] Starting local preview server..."
PREVIEW_PORT="$PREVIEW_PORT" compose up -d --force-recreate preview_server

container_id="$(compose ps -q preview_server)"
if [[ -z "$container_id" ]]; then
  echo "Failed to resolve preview_server container id." >&2
  exit 1
fi

deadline=$((SECONDS + 30))
while ((SECONDS < deadline)); do
  status="$(
    docker inspect \
      --format '{{if .State.Health}}{{.State.Health.Status}}{{else}}{{.State.Status}}{{end}}' \
      "$container_id" 2>/dev/null || true
  )"

  if [[ "$status" == "healthy" || "$status" == "running" ]]; then
    echo
    echo "Preview is available at http://127.0.0.1:${PREVIEW_PORT}"
    echo "Stop it with ./scripts/down.sh"
    exit 0
  fi

  sleep 1
done

echo "Preview server did not become ready in time." >&2
compose logs --tail=80 preview_server >&2 || true
exit 1
