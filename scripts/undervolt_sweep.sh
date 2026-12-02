#!/usr/bin/env bash
#======================================================================
# undervolt_sweep.sh : sweep VDD, extract t_pd,max / f_max / P_avg.
# Emits a CSV (docs/undervolt.csv) consumed by scripts/plot_undervolt.py.
#   f_max(V) = 1 / (t_pd,max + t_setup),  t_setup = 32 ps (DFF char.)
# A voltage "functions" iff s3 swings full rail (hi>0.9*VDD, lo<0.1*VDD)
# AND t_pd is finite (critical path settled within the 20 ns half-cycle).
#======================================================================
set -u
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT/spice"
NET=cla4_undervolt.sp
TSETUP=32e-12
OUT="$ROOT/docs/undervolt.csv"
echo "vdd,functions,tpd_s3,fmax_GHz,pavg_uW,s3_hi,s3_lo" > "$OUT"

for VDD in 1.80 1.60 1.40 1.20 1.00 0.90 0.80 0.70 0.60 0.50 0.45 0.40; do
  VH=$(python3 -c "print(${VDD}/2)")
  sed -e "s/^\.param VDD=.*/.param VDD=${VDD}/" -e "s/__VH__/${VH}/g" "$NET" > _uv_tmp.sp
  LOG=$(ngspice -b _uv_tmp.sp 2>/dev/null)
  tpd=$(echo "$LOG"  | awk '/^tpd_s3/ {print $3; exit}')
  iavg=$(echo "$LOG" | awk '/^iavg/   {print $3; exit}')
  s3hi=$(echo "$LOG" | awk '/^s3_hi/  {print $3; exit}')
  s3lo=$(echo "$LOG" | awk '/^s3_lo/  {print $3; exit}')
  # defaults when a measurement failed to converge/trigger
  tpd=${tpd:-fail}; iavg=${iavg:-0}; s3hi=${s3hi:-0}; s3lo=${s3lo:-9}
  read functions fmax pavg <<<"$(VDD="$VDD" TPD="$tpd" IAVG="$iavg" S3HI="$s3hi" S3LO="$s3lo" TSETUP="$TSETUP" python3 - <<'PY'
import os,math
V=float(os.environ['VDD']); tsetup=float(os.environ['TSETUP'])
tpd=os.environ['TPD']; iavg=os.environ['IAVG']; s3hi=os.environ['S3HI']; s3lo=os.environ['S3LO']
try: tpd=float(tpd)
except: tpd=None
try: iavg=abs(float(iavg))
except: iavg=0.0
try: hi=float(s3hi); lo=float(s3lo)
except: hi,lo=0.0,V
pavg=iavg*V*1e6  # uW
rail_ok = (hi > 0.9*V) and (lo < 0.1*V)
func = 1 if (rail_ok and tpd and tpd>0 and tpd<20e-9) else 0
fmax = (1.0/(tpd+tsetup))/1e9 if func else 0.0
print(func, f"{fmax:.4f}", f"{pavg:.3f}")
PY
)"
  printf "%.2f,%s,%s,%s,%s,%s,%s\n" "$VDD" "$functions" "$tpd" "$fmax" "$pavg" "$s3hi" "$s3lo" | tee -a "$OUT"
done
rm -f _uv_tmp.sp
echo "----"; echo "CSV -> $OUT"