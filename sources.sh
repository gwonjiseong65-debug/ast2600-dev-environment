#!/usr/bin/env bash
# Extract the exact source version used by the selected Yocto recipe.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
recipe="${1:-}"
case "$recipe" in
  linux-aspeed|u-boot-aspeed|bmcweb|webui-vue|entity-manager|dbus-sensors) ;;
  *) fail "사용법: bash sources.sh {linux-aspeed|u-boot-aspeed|bmcweb|webui-vue|entity-manager|dbus-sensors}" ;;
esac
container_exec bash -c '
  set -e
  cd /work/openbmc
  source setup evb-ast2600 /work/build/evb-ast2600
  devtool modify "$1"
  ls workspace/sources/
' _ "$recipe"
