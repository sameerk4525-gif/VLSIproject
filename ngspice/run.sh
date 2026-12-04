#!/usr/bin/env bash
# Run any ngspice deck in this project from ANY directory.
# Usage:  ./run.sh tb/tb_inv.sp        (or give an absolute/any path to a deck)
#         ./run.sh                     (lists runnable decks)
#
# Why this exists: the decks use RELATIVE includes (.include models/tsmc180.lib,
# cells/inv.sp, layout/*.spice) and write results with `wrdata out/...`.
# ngspice resolves both against the current working directory, so a deck only
# works when ngspice is launched from this ngspice/ folder with out/ present.
# This script guarantees both, so you never see "Could not find include file".

set -euo pipefail
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$HERE"
mkdir -p out

if [ "$#" -eq 0 ]; then
  echo "Runnable decks (run from anywhere):  ./run.sh <deck>"
  echo
  ls tb/*.sp netlists/*.sp 2>/dev/null | sed 's/^/  /'
  exit 0
fi

# Accept a path given relative to the caller's dir, this dir, or absolute.
deck="$1"; shift || true
if [ ! -f "$deck" ]; then
  echo "No such deck: $deck (paths are relative to $HERE)" >&2
  exit 1
fi

echo ">>> ngspice -b $deck   (cwd: $HERE)"
exec ngspice -b "$deck" "$@"
