#!/usr/bin/env bash

compose_bin() {
  if docker compose version >/dev/null 2>&1; then
    echo "docker compose"
    return 0
  fi

  if command -v docker-compose >/dev/null 2>&1; then
    echo "docker-compose"
    return 0
  fi

  echo "Neither docker compose nor docker-compose is available." >&2
  return 1
}
