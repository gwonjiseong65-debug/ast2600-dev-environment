#!/usr/bin/env bash
# Optional: download official portable VS Code to personal files only (x86-64).
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
[[ "$(uname -m)" == "x86_64" ]] || fail "이 스크립트는 x86-64 Linux용입니다."
container_exec bash -c '
  set -e
  test ! -e /work/vscode || { echo "기존 VS Code 설치를 유지합니다."; exit 0; }
  curl -fL https://update.code.visualstudio.com/latest/linux-x64/stable -o /work/downloads/vscode.tar.gz
  dest=$(mktemp -d /work/vscode-install.XXXXXX)
  trap "rm -rf -- \"$dest\"" EXIT
  tar -xzf /work/downloads/vscode.tar.gz -C "$dest" --strip-components=1
  mkdir -p "$dest/data"
  mv "$dest" /work/vscode
'
echo "Ubuntu GUI에서 다음 명령으로 실행: $AST_DEV_DIR/vscode/code $AST_DEV_DIR"
