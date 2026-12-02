#!/usr/bin/env bash
export DISPLAY=:0 XDG_RUNTIME_DIR=/run/user/1000
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/1000/bus GDK_BACKEND=x11
BASE=/home/sameer-khan/Desktop/VLSI/CourseProject
cd "$BASE/verilog"
PY="$BASE/.venv/bin/python"; X2P="$BASE/docs/xwd2png.py"; TCL="$BASE/verilog/_zoomfit.tcl"
LOG=/tmp/wavecap3.log; : > "$LOG"
grab() {
  local vcd=$1 gtkw=$2 out=$3
  pkill -x gtkwave; sleep 1
  gtkwave --giga "$vcd" "$gtkw" -S "$TCL" >>"$LOG" 2>&1 &
  local pid=$!; sleep 9
  local wid; wid=$(xwininfo -root -tree 2>/dev/null | grep -iE "gtkwave" | grep -oE '0x[0-9a-f]+' | head -1)
  echo "$out wid=$wid" >>"$LOG"
  [ -n "$wid" ] && xwd -id "$wid" -out "/tmp/$out.xwd" 2>>"$LOG" && "$PY" "$X2P" "/tmp/$out.xwd" "$BASE/docs/figs/$out.png" >>"$LOG" 2>&1
  kill "$pid" 2>/dev/null; pkill -x gtkwave; sleep 1
  echo "done $out png=$(ls -la $BASE/docs/figs/$out.png 2>/dev/null | awk '{print $5}')" >>"$LOG"
}
grab cla4_demo.vcd  cla4_demo.gtkw  cla4_wave
grab simd8_demo.vcd simd8_demo.gtkw simd8_wave
echo DONE3 >>"$LOG"
