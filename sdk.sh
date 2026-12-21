#!/usr/bin/env bash
# Build a matching cross-development SDK; print the installer location.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
container_exec bash -c '
  set -e
  cd /work/openbmc
  source setup evb-ast2600 /work/build/evb-ast2600
  nice -n 10 bitbake obmc-phosphor-image -c populate_sdk
  ls -lh tmp/deploy/sdk/
  echo "선택한 SDK 설치 스크립트를 bash <파일명> -d /work/toolchains/openbmc-sdk -y 로 설치하세요."
'
