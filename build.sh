#!/usr/bin/env bash
# Compile the OpenBMC image, without writing to a physical EVB.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
container_exec bash -c '
  set -e
  cd /work/openbmc
  source setup evb-ast2600 /work/build/evb-ast2600
  nice -n 10 bitbake obmc-phosphor-image
  ls -lh tmp/deploy/images/evb-ast2600/
'
