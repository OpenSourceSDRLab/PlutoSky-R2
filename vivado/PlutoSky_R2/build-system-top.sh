#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")" && pwd)"
export PATH="$ROOT/bin:/usr/bin:/c/Windows/System32:/c/Windows:$PATH"
cd "$ROOT/hdl/projects/pluto"
make
cp -f pluto.sdk/system_top.xsa "$ROOT/system_top.xsa"
cp -f pluto.runs/impl_1/system_top.bit "$ROOT/system_top.bit"
ls -lh "$ROOT/system_top.xsa" "$ROOT/system_top.bit"