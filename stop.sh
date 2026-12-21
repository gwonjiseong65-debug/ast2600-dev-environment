#!/usr/bin/env bash
# Stop only this project's container. Files and container image stay intact.
source "$(dirname "${BASH_SOURCE[0]}")/common.sh"
check_container
if [[ "$(podman inspect --format '{{.State.Running}}' "$AST_CONTAINER")" == true ]]; then
  podman stop "$AST_CONTAINER"
fi
