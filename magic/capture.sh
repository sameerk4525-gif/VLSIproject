#!/usr/bin/env bash
# Capture genuine MAGIC window screenshots of cells/layouts via a background
# magic X11 window + xwd, then decode to cropped PNG.  Usage: capture.sh cell png
set -e
SP="${CAP_TMP:-/tmp/magic_cap}"
mkdir -p "$SP"
VENV=~/Desktop/VLSI/CourseProject/.venv/bin/python
cell="$1"; outpng="$2"
printf 'load %s\nview\n' "$cell" > "$SP/live.tcl"
env DISPLAY=:1 magic -d X11 -T SCN6M_DEEP.09.tech27 "$SP/live.tcl" >"$SP/mag.log" 2>&1 &
MAGPID=$!
sleep 6
WID=$(DISPLAY=:1 xwininfo -root -tree 2>/dev/null | grep "\"$cell\": (\"magic\"" | grep -oE '0x[0-9a-f]+' | head -1)
DISPLAY=:1 xwd -id "$WID" -out "$SP/$cell.xwd" 2>/dev/null
kill $MAGPID 2>/dev/null || true
wait $MAGPID 2>/dev/null || true
$VENV "$(dirname "$0")/xwd2png.py" "$SP/$cell.xwd" "$outpng"
