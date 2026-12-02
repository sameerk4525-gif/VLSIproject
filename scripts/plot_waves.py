import sys, re
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.patches import Polygon

def parse_vcd(path, want):  # want: list of (idcode,label,width)
    ids={c:(lbl,w) for c,lbl,w in want}
    series={c:[] for c,_,_ in want}   # (time,value)
    t=0
    with open(path) as f:
        indefs=True
        for line in f:
            s=line.strip()
            if s.startswith('#'):
                t=int(s[1:]); continue
            if s in ('$dumpvars','$dumpall','$end','$dumpoff','$dumpon'): continue
            if s.startswith('$'): continue
            if not s: continue
            if s[0] in 'bB':
                parts=s.split()
                if len(parts)==2:
                    val,cid=parts; val=val[1:]
                    if cid in ids: series[cid].append((t,val))
            else:
                v=s[0]; cid=s[1:]
                if cid in ids: series[cid].append((t,v))
    return series,ids

def val_to_hex(bits,width):
    try:
        if any(c in bits for c in 'xzXZ'): return bits
        return format(int(bits,2), 'X')
    except: return bits

def draw(path_vcd, want, title, out, tmax):
    series,ids=parse_vcd(path_vcd,want)
    n=len(want)
    fig,ax=plt.subplots(figsize=(11, 0.62*n+1.0))
    yh=0.62; gap=0.38
    labels=[]
    for i,(cid,lbl,w) in enumerate(want):
        y=(n-1-i)*(yh+gap)
        labels.append((y+yh/2,lbl))
        chs=series.get(cid,[])
        # build piecewise-constant
        if not chs: chs=[(0,'0')]
        if chs[0][0]!=0: chs=[(0,chs[0][1])]+chs
        chs=chs+[(tmax,chs[-1][1])]
        col='#2ca02c'
        if w==1:
            xs=[];ys=[]
            for j in range(len(chs)-1):
                t0,v0=chs[j]; t1,_=chs[j+1]
                lvl=yh if v0 in('1','H') else 0.0
                xs+= [t0,t1]; ys+=[y+lvl,y+lvl]
                if j+1<len(chs)-0 and j< len(chs)-1:
                    pass
            # draw with vertical transitions
            ax.plot(xs,[yy for yy in ys],color=col,lw=1.8,solid_joinstyle='miter')
            # verticals
            for j in range(1,len(chs)-1):
                t,_=chs[j]
                prev=chs[j-1][1]; cur=chs[j][1]
                lp=yh if prev in('1','H') else 0.0
                lc=yh if cur in('1','H') else 0.0
                if lp!=lc: ax.plot([t,t],[y+lp,y+lc],color=col,lw=1.8)
        else:
            for j in range(len(chs)-1):
                t0,v0=chs[j]; t1,_=chs[j+1]
                if t1<=t0: continue
                hexv=val_to_hex(v0,w)
                bev=min((t1-t0)*0.06, tmax*0.008)
                poly=[(t0+bev,y),(t1-bev,y),(t1,y+yh/2),(t1-bev,y+yh),(t0+bev,y+yh),(t0,y+yh/2)]
                ax.add_patch(Polygon(poly,closed=True,facecolor='#e3f2dd',edgecolor=col,lw=1.3))
                ax.text((t0+t1)/2,y+yh/2,'0x'+hexv,ha='center',va='center',fontsize=8.5,color='#14532d')
    for ty,lbl in labels:
        ax.text(-tmax*0.012,ty,lbl,ha='right',va='center',fontsize=9.5,fontweight='bold')
    # time grid
    step=tmax//8
    for gx in range(0,tmax+1,step):
        ax.axvline(gx,color='#eee',lw=0.8,zorder=0)
        ax.text(gx,-(gap),f'{gx/1000:.0f}',ha='center',va='top',fontsize=8,color='#555')
    ax.text(tmax/2,-(gap)-yh*0.9,'time (ns)',ha='center',va='top',fontsize=9,color='#333')
    ax.set_title(title,fontsize=12,fontweight='bold',pad=10)
    ax.set_xlim(-tmax*0.12,tmax*1.01); ax.set_ylim(-(gap)-yh*1.4,(n)*(yh+gap))
    ax.axis('off')
    plt.tight_layout()
    plt.savefig(out,dpi=150,bbox_inches='tight',facecolor='white')
    print("wrote",out)

import os
BASE=os.path.abspath(os.path.join(os.path.dirname(__file__),".."))
SC=sys.argv[1] if len(sys.argv)>1 else "/tmp"
# CLA4 demo
draw(f"{BASE}/verilog/cla4_demo.vcd",
     [("'","cin",1),("%","a[3:0]",4),("&","b[3:0]",4),("!","sum[3:0]",4),("$","cout",1)],
     "4-bit CLA  (A + B + Cin)  Icarus-Verilog functional simulation",
     f"{BASE}/docs/figs/cla4_wave.png", 80000)
# SIMD8 demo
draw(f"{BASE}/verilog/simd8_demo.vcd",
     [("'","simd_mode",1),("&","cin0",1),("$","a[7:0]",8),("%","b[7:0]",8),
      ("!","sum[7:0]",8),('"',"cout_low",1),("#","cout_high",1)],
     "8-bit SIMD adder  (mode 0 = 8-bit, mode 1 = dual 4-bit)  functional simulation",
     f"{BASE}/docs/figs/simd8_wave.png", 80000)
# copies for preview
import shutil
shutil.copy(f"{BASE}/docs/figs/cla4_wave.png", f"{SC}/cla4_wave.png")
shutil.copy(f"{BASE}/docs/figs/simd8_wave.png", f"{SC}/simd8_wave.png")
