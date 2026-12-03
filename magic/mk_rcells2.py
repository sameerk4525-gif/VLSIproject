#!/usr/bin/env python3
# Build DRC-clean, router-friendly NAND2..NAND5 (and AND2) cells with wide
# pin-access spacing.  Method: take the DRC-clean originals and STRETCH them
# horizontally (input pitch 12 -> 20) by inserting 8 lambda of diffusion in the
# inter-gate source/drain regions ONLY (cut lines pass through plain diffusion,
# never a contact/gate/pad), so every transistor W/L and the topology are
# preserved and no min-width is ever violated.  Then add inv-style pins: for each
# input a 6x6 m2 via OFFSET to the right of its poly contact on shared metal1
# (never stacked on the contact), an m2 via on the output net, and a VDD m2 tab.
# nand2's substrate taps (its 2 pre-existing DRC errors) are dropped to match the
# clean tap-less nand3/4/5 style (body ties come from inv cells + rails at top).
import re, sys

D = 8                       # lambda inserted per cut  (pitch 12 -> 20)
GEOM = ["nwell","ntransistor","ptransistor","ndiffusion","pdiffusion",
        "ndcontact","pdcontact","polysilicon","polycontact",
        "metal1","m2contact","metal2","m3contact","metal3"]

def load(fn):
    secs={}; order=[]; cur=None
    for ln in open(fn):
        s=ln.rstrip("\n"); t=s.strip()
        m=re.match(r'<< (.+) >>',t)
        if m:
            cur=m.group(1)
            if cur not in secs: secs[cur]=[]; order.append(cur)
            continue
        if s.startswith("rect ") and cur:
            secs[cur].append(list(map(int,s.split()[1:5])))
    return secs,order

def mk(cell, k):
    secs,order=load(cell+".mag")
    cuts=[19+12*i for i in range(k-1)]          # one cut between each gate pair
    def sx(v): return v + D*sum(1 for c in cuts if c<v)   # strictly-greater shift
    # drop substrate taps for nand2 (its 2 pre-existing errors); match nand3 style
    drop_secs={"psubstratepcontact","nsubstratencontact","checkpaint","labels","end"}
    out_secs={}
    for L in order:
        if L in drop_secs: continue
        rs=[]
        for (x0,y0,x1,y1) in secs[L]:
            if cell=="nand2" and L=="metal1":
                if [x0,y0,x1,y1]==[38,37,40,40]: continue   # nsub-tap stub
                if [x0,y0,x1,y1]==[-6,40,40,41]: continue   # 1-tall rail sliver
                if [x0,y0,x1,y1]==[-6,37,34,40]: y1=41      # make rail 4-tall
            rs.append([sx(x0),y0,sx(x1),y1])
        if rs: out_secs[L]=rs
    for L in ("metal1","m2contact"):
        out_secs.setdefault(L,[])
    # ---- input pins: 6x6 via offset right of each poly contact ----
    pins=[]
    for i in range(k):
        px=9+20*i                                # new poly-contact left edge
        out_secs["metal1"].append([px,-7,px+11,-1])     # metal1 contact->via bridge
        out_secs["m2contact"].append([px+5,-7,px+11,-1]) # 6x6 via (x14..20 for i=0)
        pins.append(("abcde"[i], px+8, -4))              # label pos (on via)
    # ---- output pin: 6x6 via on seg1 output metal1 (x15-19 stays put) ----
    out_secs["metal1"].append([15,18,21,27])
    out_secs["m2contact"].append([15,20,21,26])
    pins.append(("y",18,23))
    # ---- VDD tab: 6x6 via on left end of VDD rail ----
    out_secs["metal1"].append([-6,37,0,43])
    out_secs["m2contact"].append([-6,37,0,43])
    # emit
    xR=sx(1000); xR=max(r[2] for L in out_secs for r in out_secs[L])+6
    lines=["magic","tech scmos","timestamp 0","<< checkpaint >>",
           f"rect -10 -20 {xR} 48"]
    for L in GEOM:
        if L in out_secs and out_secs[L]:
            lines.append(f"<< {L} >>")
            for r in out_secs[L]: lines.append("rect %d %d %d %d"%tuple(r))
    lines.append("<< labels >>")
    pn=1
    for name,lx,ly in pins:
        lay = "m2contact"
        lines.append(f"rlabel {lay} {lx} {ly} {lx+1} {ly+1} 1 {name}")
        lines.append(f"port {pn} n"); pn+=1
    lines.append(f"rlabel m2contact -4 39 -3 40 1 vdd"); lines.append(f"port {pn} n"); pn+=1
    lines.append(f"rlabel metal1 -3 -13 -2 -12 1 gnd"); lines.append(f"port {pn} n")
    lines.append("<< end >>")
    open(cell+"r.mag","w").write("\n".join(lines)+"\n")
    print("wrote",cell+"r.mag  (pitch 20, k=%d)"%k)

def mk_and2():
    cell="and2"; secs,order=load(cell+".mag")
    cuts=[19]                                   # space the two inputs a,b
    def sx(v): return v + D*sum(1 for c in cuts if c<v)
    drop={"checkpaint","labels","end"}
    out_secs={}
    for L in order:
        if L in drop: continue
        rs=[[sx(x0),y0,sx(x1),y1] for (x0,y0,x1,y1) in secs[L]]
        if rs: out_secs[L]=rs
    out_secs.setdefault("metal1",[]); out_secs.setdefault("m2contact",[])
    pins=[]
    for i,px in enumerate([9,29]):              # a @9, b @29 (pitch 20)
        out_secs["metal1"].append([px,-7,px+11,-1])
        out_secs["m2contact"].append([px+5,-7,px+11,-1])
        pins.append(("ab"[i], px+8, -4))
    ox=sx(61)                                   # inverter output metal1 (x61->69)
    out_secs["metal1"].append([ox,18,ox+6,27])
    out_secs["m2contact"].append([ox,20,ox+6,26])
    pins.append(("y",ox+3,23))
    out_secs["metal1"].append([-6,37,0,43]); out_secs["m2contact"].append([-6,37,0,43])
    xR=max(r[2] for L in out_secs for r in out_secs[L])+6
    lines=["magic","tech scmos","timestamp 0","<< checkpaint >>",f"rect -10 -20 {xR} 52"]
    for L in GEOM:
        if L in out_secs and out_secs[L]:
            lines.append(f"<< {L} >>")
            for r in out_secs[L]: lines.append("rect %d %d %d %d"%tuple(r))
    lines.append("<< labels >>"); pn=1
    for name,lx,ly in pins:
        lines.append(f"rlabel m2contact {lx} {ly} {lx+1} {ly+1} 1 {name}"); lines.append(f"port {pn} n"); pn+=1
    lines.append("rlabel m2contact -4 39 -3 40 1 vdd"); lines.append(f"port {pn} n"); pn+=1
    lines.append("rlabel metal1 -3 -13 -2 -12 1 gnd"); lines.append(f"port {pn} n")
    lines.append("<< end >>")
    open("and2r.mag","w").write("\n".join(lines)+"\n"); print("wrote and2r.mag (pitch 20)")

for cell,k in [("nand2",2),("nand3",3),("nand4",4),("nand5",5)]:
    mk(cell,k)
mk_and2()
