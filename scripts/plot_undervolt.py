#!/usr/bin/env python3
"""Plot f_max and P_avg vs VDD from docs/undervolt.csv (undervolting study)."""
import csv, os
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

BASE = os.path.join(os.path.dirname(__file__), "..")
rows = []
with open(os.path.join(BASE, "docs/undervolt.csv")) as f:
    for r in csv.DictReader(f):
        rows.append(r)

ok = [r for r in rows if r["functions"] == "1"]
V    = [float(r["vdd"]) for r in ok]
fmax = [float(r["fmax_GHz"]) for r in ok]
pavg = [float(r["pavg_uW"]) for r in ok]
tpd  = [float(r["tpd_s3"])*1e9 for r in ok]
vmin = min(V)

fig, ax1 = plt.subplots(figsize=(7.2, 4.3))
l1, = ax1.plot(V, fmax, "o-", color="#2563eb", lw=2, ms=6, label="$f_{max}$ (GHz)")
ax1.set_xlabel("Supply voltage $V_{DD}$ (V)")
ax1.set_ylabel("$f_{max}$ (GHz)", color="#2563eb")
ax1.tick_params(axis="y", labelcolor="#2563eb")
ax1.grid(True, alpha=0.3)
ax1.invert_xaxis()  # undervolting: high -> low

ax2 = ax1.twinx()
l2, = ax2.plot(V, pavg, "s-", color="#dc2626", lw=2, ms=6, label="$P_{avg}$ (µW)")
ax2.set_ylabel("$P_{avg}$ (µW)", color="#dc2626")
ax2.tick_params(axis="y", labelcolor="#dc2626")

ax1.axvline(vmin, ls="--", color="gray", lw=1)
ax1.annotate(f"$V_{{min}}\\approx{vmin:.1f}$ V\n(fails below)",
             xy=(vmin, min(fmax)), xytext=(vmin+0.02, max(fmax)*0.45),
             fontsize=9, color="gray")

ax1.set_title("CLA undervolting: $f_{max}$ and $P_{avg}$ vs $V_{DD}$\n"
              "Sameer- — Part I (own critical-path vector)",
              fontsize=10)
ax1.legend(handles=[l1, l2], loc="upper left", fontsize=9)
fig.tight_layout()
out = os.path.join(BASE, "docs/figs/cla4_undervolt.png")
fig.savefig(out, dpi=150)
print("wrote", out)

# quick numeric summary
pnom = next(float(r["pavg_uW"]) for r in ok if abs(float(r["vdd"])-1.8)<1e-6)
pmin = next(float(r["pavg_uW"]) for r in ok if abs(float(r["vdd"])-vmin)<1e-6)
print(f"V_min={vmin} V; P: {pnom:.1f} uW @1.8V -> {pmin:.1f} uW @{vmin}V ({pnom/pmin:.1f}x reduction)")
