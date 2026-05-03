#!/usr/bin/env bash

set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
COMPOSE_FILE="$ROOT_DIR/core/docker-compose.yml"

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

compose down --remove-orphans
echo "Docker Compose preview environment is stopped."
