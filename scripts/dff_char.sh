#!/usr/bin/env bash
# DFF characterization: clk-to-Q, setup, hold.
# Setup/hold are found by sweeping the data edge against the fixed clock edge
# and measuring the real 50%-crossing times from the waveform (not assumed).
# A point "captures" if Q settles to the value present at the clock edge.
set -e
SP="$(cd "$(dirname "$0")/../spice" && pwd)"
cd "$SP"
SUF="${1:-}"      # ""=schematic, "_pl"=post-layout
DFF="dff${SUF}.sp"
SETUP="dff_setup_tmpl${SUF}.sp"
HOLD="dff_hold_tmpl${SUF}.sp"
echo "###### DFF characterization  (deck set: ${SUF:-schematic}) ######"

# --- inject measurement lines into a template, substitute data time, run ---
# Measures the real 50% crossing times of clk and d, and the captured Q.
run() {  # template  tdata  dir(RISE|FALL)
  local tmpl=$1 td=$2 dir=$3
  local f=/tmp/_dffc.sp
  awk -v td="${td}n" -v dir="$dir" '
    { gsub(/__TDATA__/, td) }
    /^\.endc/ {
      print "meas tran tclk WHEN v(clk)=0.9 RISE=1"
      print "meas tran tdat WHEN v(d)=0.9 " dir "=1"
      print "meas tran qff FIND v(q) AT=3.5n"
    }
    { print }
  ' "$tmpl" > "$f"
  ngspice -b "$f" 2>/dev/null
}

echo "=================== 1. Clock-to-Q (nominal) ==================="
ngspice -b "$DFF" 2>/dev/null | awk '/tcq_r|tcq_f/{printf "  %s = %.1f ps\n",$1,$3*1e12}'

echo "=================== 2. Setup time ==================="
echo "   (data rises before CLK edge; find smallest setup that still captures '1')"
printf "   %-10s %-12s %-10s %s\n" "Tdata(ns)" "setup(ps)" "Qfinal(V)" "capture"
best_su=""
for TD in 1.80 1.85 1.88 1.90 1.905 1.910 1.915 1.918 1.920 1.925 1.93; do
  O=$(run "$SETUP" $TD RISE)
  QF=$(echo "$O" | awk '/^qff /{print $3}')
  TCLK=$(echo "$O" | awk '/^tclk/{print $3}')
  TDAT=$(echo "$O" | awk '/^tdat/{print $3}')
  SU=$(awk -v a=$TCLK -v b=$TDAT 'BEGIN{printf "%.1f",(a-b)*1e12}')
  CAP=$(awk -v q=$QF 'BEGIN{print (q>0.9)?"PASS":"FAIL"}')
  printf "   %-10s %-12s %-10.3f %s\n" "$TD" "$SU" "$QF" "$CAP"
  [ "$CAP" = "PASS" ] && best_su=$SU
done
echo "   -> setup time t_su ~ ${best_su} ps (last correct capture)"

echo "=================== 3. Hold time ==================="
echo "   (data falls after CLK edge; find smallest hold that still captures '1')"
printf "   %-10s %-12s %-10s %s\n" "Tdata(ns)" "hold(ps)" "Qfinal(V)" "capture"
best_hd=""
for TD in 2.05 2.00 1.97 1.95 1.93 1.92 1.91 1.90 1.89 1.88 1.86; do
  O=$(run "$HOLD" $TD FALL)
  QF=$(echo "$O" | awk '/^qff /{print $3}')
  TCLK=$(echo "$O" | awk '/^tclk/{print $3}')
  TDAT=$(echo "$O" | awk '/^tdat/{print $3}')
  HD=$(awk -v a=$TDAT -v b=$TCLK 'BEGIN{printf "%.1f",(a-b)*1e12}')
  CAP=$(awk -v q=$QF 'BEGIN{print (q>0.9)?"PASS":"FAIL"}')
  printf "   %-10s %-12s %-10.3f %s\n" "$TD" "$HD" "$QF" "$CAP"
  [ "$CAP" = "PASS" ] && best_hd=$HD
done
echo "   -> hold time t_hold ~ ${best_hd} ps (negative = margin to spare)"
