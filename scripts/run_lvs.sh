#!/usr/bin/env bash
# Structural LVS (Netgen) : MAGIC-extracted layout vs schematic SPICE, per cell.
# Uses the locally-built netgen (no system install required). Needs an X display
# for the netgenexec wish stand-in; uses :1 by default.
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
NGTCL="/home/sameer-khan/Desktop/VLSI/VLSI_CourseProject_Codex/tools/local/usr/lib/netgen/tcl"
: "${DISPLAY:=:1}"; export DISPLAY
cd "$ROOT"; mkdir -p docs/lvs
SUM=docs/lvs/SUMMARY.txt; : > "$SUM"
pass=0; fail=0
run(){ # extfile cell schemfile schcell
  "$NGTCL/netgenexec" magic/run_lvs.tcl "$1" "$2" "$3" "$4" magic/lvs_setup.tcl "docs/lvs/$2.log" >/dev/null 2>&1
  if grep -q "match uniquely" "docs/lvs/$2.log" && ! grep -q "property error" "docs/lvs/$2.log"; then
     echo "PASS  $2  (topology + properties match uniquely)" | tee -a "$SUM"; pass=$((pass+1))
  else
     echo "FAIL  $2  (see docs/lvs/$2.log)" | tee -a "$SUM"; fail=$((fail+1))
  fi
}
for c in inv invout nand2 nand3 nand4 nand5 and2; do run "magic/${c}_ext.spice" "$c" spice/stdcells.sp "$c"; done
run magic/tg_ext.spice  tg  spice/sch_tg.spice tg
run magic/tgr_ext.spice tgr spice/sch_tg.spice tg
echo "----" | tee -a "$SUM"
echo "LVS: $pass passed, $fail failed" | tee -a "$SUM"
