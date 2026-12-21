#!/usr/bin/env bash
# Start a virtual EVB using a disposable copy of the flash image.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
echo "WebUI (포함된 경우): https://localhost:$AST_WEB_PORT"
echo "SSH: ssh -p $AST_SSH_PORT root@127.0.0.1"
echo "종료: Ctrl+A, X"
container_exec bash -c '
  set -e
  image=/work/build/evb-ast2600/tmp/deploy/images/evb-ast2600/obmc-phosphor-image-evb-ast2600.static.mtd
  if [ ! -f "$image" ]; then
    echo "MTD 이미지가 없습니다. build.sh 결과 및 deploy 이미지 형식을 확인하세요." >&2
    exit 1
  fi
  mkdir -p /work/images
  test_image=$(mktemp /work/images/ast2600-qemu.XXXXXX.mtd)
  trap "rm -f -- \"$test_image\"" EXIT
  cp -L "$image" "$test_image"
  qemu-system-arm -M ast2600-evb -m 1024 -nographic \
    -drive "file=$test_image,format=raw,if=mtd" \
    -nic user,hostfwd=tcp:0.0.0.0:2222-:22,hostfwd=tcp:0.0.0.0:2443-:443
'
