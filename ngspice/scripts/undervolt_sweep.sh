#!/usr/bin/env bash
# undervolt_sweep.sh : voltage-scaling sweep for the 4-bit CLA critical path.
# Drives cla4_undervolt.sp once per supply (fresh ngspice process per point so
# the long transient never accumulates memory), collecting t_pd, P_avg and the
# s3 rail levels into plots/cla4_undervolt.dat. Pure ngspice does the physics.
set -e
cd "$(dirname "$0")/../sims"        # -> ngspice/sims (relative .include paths)
DECK=cla4_undervolt.sp
OUT=../plots/cla4_undervolt.dat
TMP=_uv_tmp.sp
echo "# VDD(V)  tpd_s3(s)  Pavg(W)  s3_hi(V)  s3_lo(V)" > "$OUT"
for VDD in 1.8 1.6 1.4 1.2 1.0 0.8 0.6; do
  sed "s/^\.param VDD=.*/.param VDD=${VDD}/" "$DECK" > "$TMP"
  ngspice -b "$TMP" >/dev/null 2>&1 || true
done
rm -f "$TMP"
echo "undervolt sweep complete -> plots/cla4_undervolt.dat"
cat "$OUT"
