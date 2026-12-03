#!/usr/bin/env python3
# Clean full-custom router for the D flip-flop (5 inv + 4 tg).
# Scheme:  metal1 pin-escapes -> metal2 risers in inter-cell gaps -> one metal3
# trunk per net in a top channel.  Continuous metal1 GND bar; per-cell VDD taps.
# Emits dff_routed.mag ; DRC rules: m1/m2/m3 width 3, m2/m3 space 4, via 6x6.
import sys

PITCH = 80
VIA   = 6          # contact size (>=5)
# cell -> list of (inst, kind)   row order == dff.sp instance order
ROW = [("inv_0","inv"),("tg_0","tg"),("inv_1","inv"),("inv_2","inv"),
       ("tg_1","tg"),("tg_2","tg"),("inv_3","inv"),("inv_4","inv"),("tg_3","tg")]
# per-instance pin -> net
NET = {
 "inv_0":{"a":"clk","y":"clkb"},
 "tg_0":{"in":"d","out":"mi","ng":"clkb","pg":"clk"},
 "inv_1":{"a":"mi","y":"mo"},
 "inv_2":{"a":"mo","y":"mfb"},
 "tg_1":{"in":"mfb","out":"mi","ng":"clk","pg":"clkb"},
 "tg_2":{"in":"mo","out":"si","ng":"clk","pg":"clkb"},
 "inv_3":{"a":"si","y":"q"},
 "inv_4":{"a":"q","y":"sfb"},
 "tg_3":{"in":"sfb","out":"si","ng":"clkb","pg":"clk"},
}
# pin local geometry: (xlo,xhi, ylo,yhi, yesc, side)  side: 'R' escape right, 'L' escape left
# yesc = y of the 3-wide metal1 escape centerline band [yesc,yesc+3]
PIN = {
 "inv":{"a":(14,20,-7,-1,-6,"R"), "y":(14,20,16,22,17,"R")},
 "tg":{"in":(0,6,16,22,17,"L"), "out":(14,20,16,22,17,"R"),
       "ng":(14,20,-7,-1,-6,"R"), "pg":(14,20,41,47,42,"L")},
}
# vdd rail y per kind (m1), and tap x-window (local)
VDD_RAIL = {"inv":(37,41,-6,0), "tg":(52,56,25,31)}

# ---- trunk tracks (top channel), 6-wide m3, pitch 10 ----
TRUNK = {"clk":70,"clkb":80,"d":90,"mi":100,"mo":110,"mfb":120,
         "si":130,"q":140,"sfb":150}
VDD_TRUNK_Y = 162            # m3
GND_BAR = (-16,-10)          # m1 continuous bar y-window

rects = {}   # layer -> list of (xlo,ylo,xhi,yhi)
def add(layer,xlo,ylo,xhi,yhi):
    rects.setdefault(layer,[]).append((int(xlo),int(ylo),int(xhi),int(yhi)))

ox = {inst:i*PITCH for i,(inst,_) in enumerate(ROW)}
N  = len(ROW)
rowL = -6
rowR = (N-1)*PITCH + 31

# ----- gaps & column allocator -----
# gap g lives between cell g and g+1 : x (ox_g+31 .. ox_{g+1}-6)
# reserve far-right 12 lambda of each gap for VDD risers of cell g+1
def gap_cols(g):
    x0 = g*PITCH + 36
    # reserve 10 lambda for an inv VDD riser only when the next cell is an inv
    nxt = ROW[g+1][1] if 0 <= g+1 < N else None
    x1 = (g+1)*PITCH - 6 - (10 if nxt=="inv" else 0)
    cols=[]
    x=x0
    while x+VIA <= x1:
        cols.append(x); x += 10
    return cols
alloc = {g:[] for g in range(-1,N)}   # g -> list of used (x, yesc)
def take_col(g, yesc, prefer_far=False):
    cols = gap_cols(g)
    if prefer_far: cols = list(reversed(cols))
    used = [c for c,_ in alloc[g]]
    for x in cols:
        if x in used: continue
        # avoid another via at a near y in same column already handled by uniqueness
        alloc[g].append((x,yesc)); return x
    raise RuntimeError(f"no column in gap {g}")

# collect pin routes ; group by net for trunk span
net_cols = {}   # net -> list of (x, yvia)  (yvia = pin yhi band center for m3c placement we use trunk)
net_feed = {}   # net -> list of column x (for trunk span)

def route_pin(inst, kind, pin):
    net = NET[inst][pin]
    xl,xh,yl,yh,yesc,side = PIN[kind][pin]
    o = ox[inst]
    pxl,pxh = o+xl, o+xh
    # which gap
    if side=="R":
        g = ROW_index(inst)
    else:
        g = ROW_index(inst)-1
    col = take_col(g, yesc, prefer_far=(side=="L"))
    # metal1 escape band [yesc,yesc+3] from pin to column (inclusive)
    exl = min(pxh, col); exr = max(pxh, col+VIA)
    if side=="R":
        ex_lo = pxl ; ex_hi = col+VIA
    else:
        ex_lo = col ; ex_hi = pxh
    add("metal1", ex_lo, yesc, ex_hi, yesc+3)
    # ensure m1 connects to pin: pin already has m1 under its m2contact at [pxl,pxh,yl,yh];
    # add a small m1 patch bridging pin band to escape band
    add("metal1", pxl, min(yesc,yl), pxh, max(yesc+3,yh))
    # m2contact at column bottom (connect m1 escape -> m2 riser)
    add("m2contact", col, yesc, col+VIA, yesc+VIA)
    # m2 riser from via up to trunk
    T = TRUNK[net]
    add("metal2", col, yesc, col+VIA, T+VIA)
    # m3contact riser->trunk
    add("m3contact", col, T, col+VIA, T+VIA)
    net_feed.setdefault(net,[]).append(col)

def ROW_index(inst):
    for i,(nm,_) in enumerate(ROW):
        if nm==inst: return i
    return -1

# order: do R-side first then L so columns pack left
order=[]
for inst,kind in ROW:
    for pin in PIN[kind]:
        order.append((inst,kind,pin))
# sort so that within a gap, bottom(yesc small) pins take farther columns -> escapes nest
order.sort(key=lambda t:(ROW_index(t[0]), PIN[t[1]][t[2]][4]))
for inst,kind,pin in order:
    route_pin(inst,kind,pin)

# ---- trunks (m3) ----
for net,T in TRUNK.items():
    cols = net_feed.get(net,[])
    if not cols: continue
    xlo = min(cols); xhi = max(cols)+VIA
    add("metal3", xlo, T, xhi, T+6)

# ---- GND continuous m1 bar ----
add("metal1", rowL-4, GND_BAR[0], rowR+4, GND_BAR[1])

# ---- VDD per-cell taps + VDD m3 trunk ----
vdd_cols=[]
for inst,kind in ROW:
    o=ox[inst]; ry0,ry1,tx0,tx1 = VDD_RAIL[kind]
    cx0,cx1 = o+tx0, o+tx1
    # widen rail m1 to a 6x6 landing (extend upward)
    add("metal1", cx0, ry0, cx0+VIA, ry0+VIA)
    # m2contact m1->m2
    add("m2contact", cx0, ry0, cx0+VIA, ry0+VIA)
    # m2 riser up to vdd trunk
    add("metal2", cx0, ry0, cx0+VIA, VDD_TRUNK_Y+VIA)
    # m3contact
    add("m3contact", cx0, VDD_TRUNK_Y, cx0+VIA, VDD_TRUNK_Y+VIA)
    vdd_cols.append(cx0)
add("metal3", min(vdd_cols), VDD_TRUNK_Y, max(vdd_cols)+VIA, VDD_TRUNK_Y+6)

# ===== emit mag =====
out=["magic","tech scmos","timestamp 0","<< checkpaint >>"]
# a bounding checkpaint rect (optional)
LAYER_ORDER=["metal1","m2contact","metal2","m3contact","metal3"]
for L in LAYER_ORDER:
    if L not in rects: continue
    out.append(f"<< {L} >>")
    for (xl,yl,xh,yh) in rects[L]:
        out.append(f"rect {xl} {yl} {xh} {yh}")
# cell uses
for inst,kind in ROW:
    out.append(f"use {kind}  {inst}")
    out.append("timestamp 0")
    out.append(f"transform 1 0 {ox[inst]} 0 1 0")
    bb = (-6,-14,31,44) if kind=="inv" else (-6,-16,31,56)
    out.append(f"box {bb[0]} {bb[1]} {bb[2]} {bb[3]}")
# labels / ports
out.append("<< labels >>")
def lab(layer,x,y,text,port,dirn):
    out.append(f"rlabel {layer} {x} {y} {x+1} {y+1} 1 {text}")
    out.append(f"port {port} {dirn}")
# external ports on their trunks
lab("metal3", int(min(net_feed['d'])), TRUNK['d']+2, "d", 1, "w")
lab("metal3", (N-1)*PITCH//2, TRUNK['clk']+2, "clk", 2, "w")
lab("metal3", int(max(net_feed['q'])), TRUNK['q']+2, "q", 3, "e")
lab("metal2", VDD_RAIL['inv'][2], VDD_TRUNK_Y+2, "vdd", 4, "n")
lab("metal1", rowL, GND_BAR[0]+2, "gnd", 5, "s")
out.append("<< end >>")
open("dff_routed.mag","w").write("\n".join(out)+"\n")
print("wrote dff_routed.mag ; feeders:", {k:len(v) for k,v in net_feed.items()})
