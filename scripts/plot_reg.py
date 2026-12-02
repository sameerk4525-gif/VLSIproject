#!/usr/bin/env python3
"""Registered 4-bit CLA datapath (Fig.1(i)) timing diagram from ngspice wrdata.
Title is burned on the figure (handout instruction #4: curplottitle)."""
import sys, numpy as np, matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
BASE="/home/sameer-khan/Desktop/VLSI/CourseProject"

def load(f):
    d=np.loadtxt(f)
    # cols: t clk t s0 t s1 t s2 t s3 t co
    t=d[:,0]*1e9
    return t, {"clk":d[:,1],"s0":d[:,3],"s1":d[:,5],"s2":d[:,7],"s3":d[:,9],"cout":d[:,11]}

def panel(ax, t, sig, title):
    names=["clk","s3","s2","s1","s0","cout"]
    for i,n in enumerate(names):
        off=(len(names)-1-i)*2.6
        ax.plot(t, sig[n]/1.8*2.0+off, lw=1.4,
                color="#e0af68" if n=="clk" else "#7aa2f7")
        ax.text(-0.3, off+1.0, n, ha="right", va="center", fontsize=9, color="#c0caf5")
    for te,lab in [(1,"E1"),(3,"E2"),(5,"E3"),(7,"E4")]:
        ax.axvline(te, color="#565f89", ls="--", lw=0.7)
    ax.set_title(title, fontsize=10, color="#c0caf5")
    ax.set_xlim(0,12); ax.set_yticks([]); ax.set_xlabel("time (ns)", fontsize=9)
    ax.set_facecolor("#1a1b26")
    for s in ax.spines.values(): s.set_color("#414868")
    ax.tick_params(colors="#c0caf5")

fig,axs=plt.subplots(2,1,figsize=(9,6)); fig.patch.set_facecolor("#1a1b26")
for ax,(suf,tag) in zip(axs,[("", "SCHEMATIC"),("_pl","POST-LAYOUT")]):
    t,sig=load(f"{BASE}/spice/cla4_reg{suf}.dat")
    panel(ax,t,sig,
      f"Sameer-PartI-Q6-registered-CLA-Fig1i  [{tag}]   "
      f"phase1@4ns: S=1111,Cout=0   phase2@8ns: S=0000,Cout=1")
fig.tight_layout()
out=f"{BASE}/docs/figs/cla4_reg_wave.png"
fig.savefig(out,dpi=130,facecolor="#1a1b26"); print("wrote",out)
