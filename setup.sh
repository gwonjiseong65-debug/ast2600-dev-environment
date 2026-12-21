#!/usr/bin/env bash
# Prepare a rootless personal container and the pinned OpenBMC source tree.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_podman
[[ "$AST_CPUS" =~ ^[1-9][0-9]*$ ]] || fail "AST_CPUS는 양의 정수여야 합니다."
mkdir -p "$AST_DEV_DIR"/{home,toolchains,sdk,downloads,sstate,images,build}
AST_DEV_DIR="$(cd "$AST_DEV_DIR" && pwd)"
case "$AST_DEV_DIR/" in "$HOME/"*) ;; *) fail "개인 HOME 디렉토리 아래 경로를 사용하세요." ;; esac
echo "작업 경로: $AST_DEV_DIR"
df -h "$AST_DEV_DIR"

if ! podman image exists "$AST_IMAGE"; then
  podman build --build-arg "HOST_UID=$(id -u)" --build-arg "HOST_GID=$(id -g)" \
    -t "$AST_IMAGE" "$REPO_DIR"
fi

if ! podman container exists "$AST_CONTAINER"; then
  # Only the personal work tree is mounted. No privileged container, no host networking.
  podman run -d --name "$AST_CONTAINER" \
    --userns=keep-id --cpus="$AST_CPUS" --memory="$AST_MEMORY" \
    --label "local.ast2600.workspace=$AST_DEV_DIR" \
    -v "$AST_DEV_DIR:/work" \
    -p "127.0.0.1:$AST_SSH_PORT:2222" \
    -p "127.0.0.1:$AST_WEB_PORT:2443" \
    "$AST_IMAGE" sleep infinity >/dev/null
fi

ensure_running

# Stop rather than disabling host AppArmor/security controls.
if ! podman exec "$AST_CONTAINER" unshare --user --map-root-user --net true; then
  echo "주의: 컨테이너 내부 사용자/네트워크 네임스페이스 테스트가 실패했습니다."
  echo "BitBake 빌드가 실패할 수 있습니다. 관리자에게 승인된 rootless 빌드 환경을 요청하세요."
fi

podman exec -i "$AST_CONTAINER" bash -c '
  set -e
  if [ ! -d /work/openbmc/.git ]; then
    if [ -e /work/openbmc ]; then
      echo "기존 /work/openbmc 경로가 있습니다. 변경하지 않습니다." >&2
      exit 1
    fi
    git clone --branch "$1" --single-branch https://github.com/openbmc/openbmc.git /work/openbmc
  else
    echo "기존 OpenBMC 소스를 유지합니다."
  fi
  cd /work/openbmc
  source setup evb-ast2600 /work/build/evb-ast2600
  if ! grep -q "^# AST2600 personal build settings$" conf/local.conf; then
    cat >> conf/local.conf <<CONF

# AST2600 personal build settings
BB_NUMBER_THREADS = "$2"
PARALLEL_MAKE = "-j$2"
DL_DIR = "/work/downloads"
SSTATE_DIR = "/work/sstate"
CONF
  fi
  git -C /work/openbmc rev-parse HEAD
  gcc --version | head -n 1
  arm-linux-gnueabi-gcc --version | head -n 1
  arm-none-eabi-gcc --version | head -n 1
  qemu-system-arm --version | head -n 1
' _ "$AST_RELEASE" "$AST_CPUS"

echo "개발환경 준비 완료. 다음: bash build.sh"
