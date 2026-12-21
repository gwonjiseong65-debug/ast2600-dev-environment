#!/usr/bin/env bash
# Shared settings, not a standalone command.
set -euo pipefail
REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AST_DEV_DIR="${AST_DEV_DIR:-$HOME/development/ast2600}"
AST_CONTAINER="${AST_CONTAINER:-ast2600-dev-$(id -u)}"
AST_IMAGE="${AST_IMAGE:-localhost/ast2600-dev:24.04-$(id -u)}"
AST_CPUS="${AST_CPUS:-4}"
AST_MEMORY="${AST_MEMORY:-12g}"
AST_SSH_PORT="${AST_SSH_PORT:-2222}"
AST_WEB_PORT="${AST_WEB_PORT:-2443}"
AST_RELEASE="${AST_RELEASE:-2.18.0}"

fail() { printf 'ERROR: %s\n' "$*" >&2; exit 1; }

check_podman() {
  [[ "$(id -u)" != 0 ]] || fail "sudo/root로 실행하지 마세요."
  command -v podman >/dev/null 2>&1 || fail "관리자에게 Rootless Podman 설치 및 설정을 요청하세요. 공용 PC에는 직접 설치하지 않습니다."
  [[ "$(podman info --format '{{.Host.Security.Rootless}}')" == true ]] ||
    fail "Rootless Podman이 정상 동작해야 합니다."
}

check_container() {
  check_podman
  podman container exists "$AST_CONTAINER" || fail "먼저 bash setup.sh 를 실행하세요."
  local actual
  actual="$(podman inspect --format '{{index .Config.Labels "local.ast2600.workspace"}}' "$AST_CONTAINER")"
  [[ "$actual" == "$AST_DEV_DIR" ]] || fail "동일 이름의 다른 컨테이너입니다. AST_CONTAINER 설정을 확인하세요."
}

ensure_running() {
  check_container
  if [[ "$(podman inspect --format '{{.State.Running}}' "$AST_CONTAINER")" != true ]]; then
    podman start "$AST_CONTAINER" >/dev/null
  fi
}

container_exec() {
  ensure_running
  # Interactive for terminals; also works with redirected log output.
  if [[ -t 0 && -t 1 ]]; then
    podman exec -it "$AST_CONTAINER" "$@"
  else
    podman exec -i "$AST_CONTAINER" "$@"
  fi
}
