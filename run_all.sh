#!/usr/bin/env bash
# Re-run every simulation in the project and print PASS/FAIL + key numbers.
set -e
ROOT="$(cd "$(dirname "$0")" && pwd)"

echo "######## 1. VERILOG ########"
cd "$ROOT/verilog"
iverilog -g2012 -o cla4_tb.vvp  cla4.v cla4_gate.v tb_cla4.v   && vvp cla4_tb.vvp  | grep -E "PASS|FAIL"
iverilog -g2012 -o simd8_tb.vvp cla4.v simd_adder8.v tb_simd8.v && vvp simd8_tb.vvp | grep -E "PASS|FAIL"
# demo vectors -> CSV + VCD for the waveform figures
iverilog -g2012 -o d1.vvp cla4.v tb_cla4_demo.v && vvp d1.vvp >/dev/null
iverilog -g2012 -o d2.vvp cla4.v simd_adder8.v tb_simd8_demo.v && vvp d2.vvp >/dev/null
rm -f d1.vvp d2.vvp

echo; echo "######## 2. SPICE ########"
cd "$ROOT/spice"
echo "-- output inverter VTC --"
ngspice -b invout_vtc.sp 2>/dev/null | grep -iE "vm|voh|vol"
echo "-- D flip-flop (tCQ, setup, hold) : SCHEMATIC --"
"$ROOT/scripts/dff_char.sh"     2>/dev/null | grep -iE "tcq|setup time|hold time"
echo "-- D flip-flop (tCQ, setup, hold) : POST-LAYOUT --"
"$ROOT/scripts/dff_char.sh" _pl 2>/dev/null | grep -iE "tcq|setup time|hold time"
echo "-- Registered Fig.1(i) datapath (schematic & post-layout) --"
for d in cla4_reg cla4_reg_pl; do
  ngspice -b "$d.sp" >/dev/null 2>&1
  awk '/4n|6n|8n/{next}' /dev/null
  echo "   $d : $(awk 'function abs(x){return x<0?-x:x}{d=abs($1*1e9-8);if(NR==1||d<b){b=d;s3=$10;co=$12}}END{printf "phase2@8ns S3=%d Cout=%d (expect 1->0,1)",(s3>0.9),(co>0.9)}' $d.dat)"
done
echo "-- 4-bit CLA critical path, OWN vector (toggle a0; input->output) --"
ngspice -b cla4_critpath.sp    2>/dev/null | grep -iE "tphl_|tplh_"
echo "-- 4-bit CLA critical path, OWN vector POST-LAYOUT --"
ngspice -b cla4_critpath_pl.sp 2>/dev/null | grep -iE "tphl_|tplh_"
echo "-- 4-bit CLA critical path (c0-only example vector, for comparison) --"
ngspice -b cla4_tb.sp    2>/dev/null | grep -iE "tphl_|tplh_"
echo "-- 4-bit CLA multi-vector functional --"
ngspice -b cla4_func.sp  2>/dev/null | grep -iE "v1_|v2_|v3_|v4_"
echo "-- SIMD 8-bit both modes --"
ngspice -b simd8_func.sp 2>/dev/null | grep -iE "m0_|m1_"
echo "-- SIMD vs baseline penalty (delay/power/EDP, A=FF,B=00,Cin0 0->1) --"
ngspice -b simd8_penalty.sp 2>/dev/null | grep -iE "tpdhl_base|tpdhl_s0|p_base|p_s0|p_s1|edp_" | grep -viE "Note|let|print"
echo "-- handout Cin(c0) vector, both edges (sub-path cross-check) --"
ngspice -b cla4_tb.sp 2>/dev/null | grep -iE "tphl_s3|tplh_s3"
echo "-- SIMD worst-case delay both modes (own vector) --"
for lib in stdcells.sp stdcells_pl.sp; do sed "s/__LIB__/$lib/" simd8_mode_delay.sp > /tmp/_md.sp; echo "   $lib:"; ngspice -b /tmp/_md.sp 2>/dev/null | grep -iE "m0_tp|m1_tp" | awk '{printf "     %-8s %.1f ps\n",$1,$3*1e12}'; done
echo "-- f_max period sweep: last PASS frequency (experimental f_max) --"
printf "T,f,sch,pl\n" >/dev/null
for TPS in 1000 950 925 900 880; do tstop=$((5*TPS)); tns=$(awk "BEGIN{print 3.5*$TPS/1000}"); sed -e "s/__LIB__/stdcells_pl.sp/" -e "s/\.param TC=1n/.param TC=${TPS}p/" -e "s/__TSTOP__/${tstop}p/" cla4_reg_sweep.sp >/tmp/_s.sp; ngspice -b /tmp/_s.sp >/dev/null 2>&1; r=$(awk -v t=$tns 'function abs(x){return x<0?-x:x}{d=abs($1*1e9-t);if(NR==1||d<b){b=d;s0=$2;s1=$4;s2=$6;s3=$8;co=$10}}END{print ((s3<0.9)&&(s2<0.9)&&(s1<0.9)&&(s0<0.9)&&(co>0.9))?"PASS":"FAIL"}' cla4_reg_sweep.dat); echo "   T=${TPS}ps f=$(awk "BEGIN{printf \"%.2f\",1000.0/$TPS}")GHz : $r"; done

echo; echo "######## 3. MAGIC (standard cells: DRC + extraction) ########"
cd "$ROOT/magic"
for cell in inv invout nand2 nand3 nand4 nand5 tg tgr and2; do
  printf "-- %-7s : " "$cell"
  if [ -f "build_${cell}.tcl" ]; then
    magic -dnull -noconsole -T SCN6M_DEEP.09.tech27 "build_${cell}.tcl" 2>/dev/null \
      | grep -iE "DRC_ERRORS" | tr '\n' ' '
    echo "(rebuilt + extracted)"
  else
    cat > /tmp/_chk.tcl <<TCL
drc on
load $cell
select top cell
drc check ; drc catchup
puts "DRC_ERRORS: [drc list count total]"
quit -noprompt
TCL
    magic -dnull -noconsole -T SCN6M_DEEP.09.tech27 /tmp/_chk.tcl 2>/dev/null | grep -iE "DRC_ERRORS"
  fi
done

echo; echo "######## 4. ngspice COLOUR PLOTS (native hardcopy -> PNG) ########"
cd "$ROOT/spice"
for pair in "invout_vtc.ps:invout_vtc" "dff_wave.ps:dff_wave" "cla4_criticalpath.ps:cla4_criticalpath" "cla4_critpath.ps:cla4_critpath" "cla4_critpath_pl.ps:cla4_critpath_pl" "simd8_penalty.ps:simd8_penalty"; do
  ps="${pair%%:*}"; name="${pair##*:}"
  [ -f "$ps" ] && gs -q -dSAFER -dBATCH -dNOPAUSE -dEPSCrop -sDEVICE=png16m -r150 \
      -sOutputFile="$ROOT/docs/figs/$name.png" "$ps" 2>/dev/null && echo "  docs/figs/$name.png"
done

echo; echo "######## 4b. UNDERVOLTING SWEEP + GATE DIAGRAM (matplotlib/schemdraw) ########"
bash "$ROOT/scripts/undervolt_sweep.sh" >/dev/null 2>&1 && echo "  docs/undervolt.csv"
"$ROOT/.venv/bin/python" "$ROOT/scripts/plot_undervolt.py" 2>/dev/null
"$ROOT/.venv/bin/python" "$ROOT/scripts/gate_diagram.py"   2>/dev/null

echo; echo "Note: GUI figures (authentic tool output) are made by separate scripts that need"
echo "      the display (DISPLAY=:0):"
echo "      - GTKWave waveforms : scripts/capture_waveforms.sh"
echo "      - MAGIC layout      : scripts/plot_layout.sh"
echo "      Vivado synthesis    : scripts/run_synth equivalent (see docs/vivado_reports/)"

echo; echo "######## 5. STRUCTURAL LVS (netgen) ########"
bash "$ROOT/scripts/run_lvs.sh" 2>/dev/null | tail -11 || echo "  (needs netgen + DISPLAY=:1)"

echo; echo "######## 6. AUTOMATED P&R (qrouter: LEF/DEF -> route -> extract) ########"
if [ -x "$ROOT/tools/qrouter-src/qrouter" ]; then
  bash "$ROOT/scripts/pnr_flow.sh" dff inv tg 2>/dev/null | grep -iE "Final|DRC_dff" || true
else
  echo "  qrouter not built; see scripts/pnr.py header to rebuild from tools/qrouter-src"
fi

echo; echo "All done."
