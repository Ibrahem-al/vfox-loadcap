#!/usr/bin/env bash
# tests/install.sh FILE.zip: pack the plugin into FILE.zip, install loadcap with it in the current vfox, and run a job
# through loadcap with its own port and data. The job must get the user's Python, not the one of loadcap.
set -euo pipefail
version=${LOADCAP_VERSION:-latest}
export LOADCAP_PORT=${LOADCAP_PORT:-7990}
LOADCAP_HOME=$(mktemp -d); export LOADCAP_HOME

(cd "$(dirname "$0")/.." && zip -qr "$1" metadata.lua LICENSE hooks lib)
vfox add --source "$1" loadcap
vfox install "loadcap@$version"
version=$(vfox list loadcap | grep -Eo '[0-9]+\.[0-9]+\.[0-9]+' | head -1)
with() { vfox exec "loadcap@$version" -- "$@"; }

trap 'with loadcap shutdown || true' EXIT
with loadcap --version | grep -F "$version"
with loadcap start
with loadcap run --cpu 1 --ram 0.5 -- sh -c 'command -v python3' 2>&1 | tee "$LOADCAP_HOME/out"
grep -Fx "$(command -v python3)" "$LOADCAP_HOME/out"
if grep -F "coordinator unavailable" "$LOADCAP_HOME/out"; then exit 1; fi
