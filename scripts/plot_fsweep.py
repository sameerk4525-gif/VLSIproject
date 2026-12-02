#!/usr/bin/env python3
"""f_max period sweep of the registered datapath vs the two timing formulas.
Burns the required plot title on the figure."""
import numpy as np, matplotlib
matplotlib.use("Agg"); import matplotlib.pyplot as plt
BASE="/home/sameer-khan/Desktop/VLSI/CourseProject"
d=np.genfromtxt(f"{BASE}/docs/fsweep.csv",delimiter=",",names=True)
f=d["f_GHz"]; pl=d["pl_pass"]
# experimental f_max (PL) = highest f that still passes
fmax_exp=f[pl==1].max()
fig,ax=plt.subplots(figsize=(8,4.2)); fig.patch.set_facecolor("#1a1b26"); ax.set_facecolor("#1a1b26")
ax.scatter(f[pl==1],[1]*int((pl==1).sum()),s=70,color="#9ece6a",label="correct (PASS)",zorder=3)
ax.scatter(f[pl==0],[1]*int((pl==0).sum()),s=70,marker="x",color="#f7768e",label="wrong (FAIL)",zorder=3)
# formula markers
for x,lab,c in [(1.40,"handout 1/(tpd+tsu+th) = 1.40","#e0af68"),
                (1.12,"conventional 1/(tCQ+tpd+tsu) = 1.12","#7dcfff"),
                (fmax_exp,f"experimental f_max = {fmax_exp:.2f}","#bb9af7")]:
    ax.axvline(x,color=c,ls="--",lw=1.6); ax.text(x,1.07,lab,rotation=90,va="bottom",ha="right",color=c,fontsize=8.5)
ax.set_ylim(0.8,1.35); ax.set_yticks([]); ax.set_xlabel("clock frequency (GHz)",color="#c0caf5")
ax.set_xlim(0.65,1.55)
ax.set_title("Sameer-PartI-Q10-fmax-period-sweep (post-layout)",color="#c0caf5",fontsize=11)
ax.legend(loc="lower left",facecolor="#24283b",edgecolor="#414868",labelcolor="#c0caf5",fontsize=8.5)
for s in ax.spines.values(): s.set_color("#414868")
ax.tick_params(colors="#c0caf5")
fig.tight_layout(); out=f"{BASE}/docs/figs/cla4_fsweep.png"
fig.savefig(out,dpi=130,facecolor="#1a1b26"); print("wrote",out,"fmax_exp=",fmax_exp)
