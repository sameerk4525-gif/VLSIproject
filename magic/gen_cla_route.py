#!/usr/bin/env python3
# Standard-cell router for the 4-bit CLA (reused for the 8-bit SIMD adder).
# Consumes the DRC-clean router-friendly cells (inv_r, nand2r..nand5r, and2r),
# each of which exposes every terminal as a 6x6 METAL2 pad.  The router therefore
# never places a via on a poly/diffusion contact (the cause of the earlier DRC
# failures); it only draws metal2 escapes/risers and metal3 trunks between pads.
#
# Topology (generalises the proven DFF router, which is DRC-clean):
#   * cells in one row, flattened, at a fixed pitch with a clear gap on the right
#   * output pad escapes RIGHT at its own y to the nearest gap column
#   * input pads escape DOWN (under the GND rail) to staggered levels - leftmost
#     input deepest - then RIGHT to farther columns.  The depth ordering makes the
#     whole fan-out planar (no two nets cross).
#   * every column rises on metal2 to a per-net metal3 trunk in the top channel
#   * continuous metal1 GND bar; per-cell VDD pad -> metal2 riser -> metal3 VDD trunk
# DRC: all wires/vias 6 wide, 10-lambda routing grid (=> 4 space).  LVS deferred.
import sys, re

VIA=6; GRID=10
TMAP={'inv':'inv_r','nand2':'nand2r','nand3':'nand3r','nand4':'nand4r',
      'nand5':'nand5r','and2':'and2r'}
# per router-friendly cell: content width, input pads [(name,x_lo)], output (name,x_lo,y_lo)
CELL={
 'inv_r':  {'w':31,'in':[('a',14)],                                   'out':('y',14,16)},
 'nand2r':{'w':48,'in':[('a',14),('b',34)],                           'out':('y',15,20)},
 'nand3r':{'w':68,'in':[('a',14),('b',34),('c',54)],                  'out':('y',15,20)},
 'nand4r':{'w':88,'in':[('a',14),('b',34),('c',54),('d',74)],         'out':('y',15,20)},
 'nand5r':{'w':108,'in':[('a',14),('b',34),('c',54),('d',74),('e',94)],'out':('y',15,20)},
 'and2r': {'w':90,'in':[('a',14),('b',34)],                           'out':('y',69,20)},
}
VDD_PAD=(-6,37)   # 6x6 m2 pad lo-corner, every cell

# ---------- CLA leaf netlist (verified logic) ----------
def build_cla_netlist():
    cells=[]
    def nand2(a,b,y,tag): cells.append((tag,'nand2',{'a':a,'b':b,'y':y}))
    def xor2(a,b,y,tag):
        n1,n2,n3=f"{tag}_n1",f"{tag}_n2",f"{tag}_n3"
        nand2(a,b,n1,f"{tag}_x1"); nand2(a,n1,n2,f"{tag}_x2")
        nand2(b,n1,n3,f"{tag}_x3"); nand2(n2,n3,y,f"{tag}_x4")
    for i in range(4): xor2(f"a{i}",f"b{i}",f"p{i}",f"p{i}")
    for i in range(4): cells.append((f"g{i}",'and2',{'a':f"a{i}",'b':f"b{i}",'y':f"g{i}"}))
    cells.append(("c1a",'inv',{'a':'g0','y':'nt11'}))
    cells.append(("c1b",'nand2',{'a':'p0','b':'cin','y':'nt12'}))
    cells.append(("c1y",'nand2',{'a':'nt11','b':'nt12','y':'c1'}))
    cells.append(("c2a",'inv',{'a':'g1','y':'nt21'}))
    cells.append(("c2b",'nand2',{'a':'p1','b':'g0','y':'nt22'}))
    cells.append(("c2c",'nand3',{'a':'p1','b':'p0','c':'cin','y':'nt23'}))
    cells.append(("c2y",'nand3',{'a':'nt21','b':'nt22','c':'nt23','y':'c2'}))
    cells.append(("c3a",'inv',{'a':'g2','y':'nt31'}))
    cells.append(("c3b",'nand2',{'a':'p2','b':'g1','y':'nt32'}))
    cells.append(("c3c",'nand3',{'a':'p2','b':'p1','c':'g0','y':'nt33'}))
    cells.append(("c3d",'nand4',{'a':'p2','b':'p1','c':'p0','d':'cin','y':'nt34'}))
    cells.append(("c3y",'nand4',{'a':'nt31','b':'nt32','c':'nt33','d':'nt34','y':'c3'}))
    cells.append(("c4a",'inv',{'a':'g3','y':'nt41'}))
    cells.append(("c4b",'nand2',{'a':'p3','b':'g2','y':'nt42'}))
    cells.append(("c4c",'nand3',{'a':'p3','b':'p2','c':'g1','y':'nt43'}))
    cells.append(("c4d",'nand4',{'a':'p3','b':'p2','c':'p1','d':'g0','y':'nt44'}))
    cells.append(("c4e",'nand5',{'a':'p3','b':'p2','c':'p1','d':'p0','e':'cin','y':'nt45'}))
    cells.append(("c4y",'nand5',{'a':'nt41','b':'nt42','c':'nt43','d':'nt44','e':'nt45','y':'cout'}))
    xor2('p0','cin','s0','s0'); xor2('p1','c1','s1','s1')
    xor2('p2','c2','s2','s2'); xor2('p3','c3','s3','s3')
    return cells

PORTS=["a0","a1","a2","a3","b0","b1","b2","b3","cin","s0","s1","s2","s3","cout"]

def build_simd_netlist():
    # 8-bit SIMD-reconfigurable adder: two 4-bit CLA slices + a carry gate.
    # upper_cin = lower_cout AND mode  ->  mode=1: chained 8-bit add;
    # mode=0: upper slice carry-in forced 0 => two independent 4-bit adds.
    base=build_cla_netlist()
    io_lo={**{f"a{i}":f"A{i}" for i in range(4)},**{f"b{i}":f"B{i}" for i in range(4)},
           "cin":"Cin",**{f"s{i}":f"S{i}" for i in range(4)},"cout":"CLO"}
    io_hi={**{f"a{i}":f"A{i+4}" for i in range(4)},**{f"b{i}":f"B{i+4}" for i in range(4)},
           "cin":"CUP",**{f"s{i}":f"S{i+4}" for i in range(4)},"cout":"C8"}
    cells=[]
    for suf,iom in (("_lo",io_lo),("_hi",io_hi)):
        for inst,typ,pm in base:
            npm={k:(iom[v] if v in iom else v+suf) for k,v in pm.items()}
            cells.append((inst+suf,typ,npm))
    cells.append(("cgate",'and2',{'a':'CLO','b':'mode','y':'CUP'}))
    return cells

SIMD_PORTS=[f"A{i}" for i in range(8)]+[f"B{i}" for i in range(8)]+["Cin","mode"]+\
           [f"S{i}" for i in range(8)]+["C8"]

def read_cell(ctype):
    secs={}; cur=None
    for ln in open(ctype+".mag"):
        m=re.match(r'<< (.+) >>',ln.strip())
        if m: cur=m.group(1); continue
        if ln.startswith("rect ") and cur not in("checkpaint","end","labels"):
            secs.setdefault(cur,[]).append(tuple(map(int,ln.split()[1:5])))
    return secs

def route(cells, outname, title, ports=PORTS, pitch=200):
    rects={}
    def add(L,x0,y0,x1,y1): rects.setdefault(L,[]).append((int(x0),int(y0),int(x1),int(y1)))
    ox={i:i*pitch for i in range(len(cells))}
    # ---- flatten router-friendly cell geometry ----
    for ci,(inst,ctype,pm) in enumerate(cells):
        o=ox[ci]
        for L,rs in read_cell(TMAP[ctype]).items():
            for (x0,y0,x1,y1) in rs: add(L,x0+o,y0,x1+o,y1)
    # ---- per-net metal3 trunk y ----
    nets=[]
    for _,_,pm in cells:
        for n in pm.values():
            if n not in nets: nets.append(n)
    TY={n:80+GRID*i for i,n in enumerate(nets)}
    VDDY=80+GRID*len(nets)+20
    netcols={}
    for ci,(inst,ctype,pm) in enumerate(cells):
        o=ox[ci]; C=CELL[TMAP[ctype]]
        ins=C['in']; N=len(ins)
        gapx=o+C['w']+6
        order=[('out',C['out'][0])]+[('in',ins[N-1-k][0]) for k in range(N)]
        for slot,(kind,pinname) in enumerate(order):
            col=gapx+GRID*slot
            net=pm[pinname]; T=TY[net]
            if kind=='out':
                _,xv,yv=C['out']
                add("metal2",o+xv,yv,col+VIA,yv+VIA)          # right escape at output y
                escy=yv
            else:
                xlo=dict(ins)[pinname]
                idx=[p[0] for p in ins].index(pinname)        # 0 = leftmost
                escy=-18-GRID*(N-1-idx)                        # leftmost deepest
                add("metal2",o+xlo,escy,o+xlo+VIA,-1)          # down from pad
                add("metal2",o+xlo,escy,col+VIA,escy+VIA)      # right to column
            add("metal2",col,escy,col+VIA,T+VIA)               # riser to trunk
            add("m3contact",col,T,col+VIA,T+VIA)
            netcols.setdefault(net,[]).append(col)
        # VDD pad -> riser -> VDD trunk
        vx,vy=VDD_PAD
        add("metal2",o+vx,vy,o+vx+VIA,VDDY+VIA)
        add("m3contact",o+vx,VDDY,o+vx+VIA,VDDY+VIA)
        netcols.setdefault("__vdd__",[]).append(o+vx)
    # ---- trunks ----
    for n,cols in netcols.items():
        y = VDDY if n=="__vdd__" else TY[n]
        add("metal3",min(cols),y,max(cols)+VIA,y+VIA)
    # ---- continuous GND bar (ties every cell's m1 gnd rail) ----
    xL=-10; xR=(len(cells)-1)*pitch+max(CELL[TMAP[c[1]]]['w'] for c in cells)+GRID
    add("metal1",xL,-14,xR,-10)
    # ---- emit (flat) ----
    LORDER=["nwell","ntransistor","ptransistor","ndiffusion","pdiffusion",
            "ndcontact","pdcontact","psubstratepcontact","nsubstratencontact",
            "polysilicon","polycontact","metal1","m2contact","metal2","m3contact","metal3"]
    out=["magic","tech scmos","timestamp 0","<< checkpaint >>"]
    for L in LORDER:
        if L in rects:
            out.append(f"<< {L} >>")
            for r in rects[L]: out.append("rect %d %d %d %d"%r)
    out.append("<< labels >>"); pn=1
    for p in ports:
        if p in netcols:
            c=netcols[p][0]
            out.append(f"rlabel metal3 {c} {TY[p]+2} {c+1} {TY[p]+3} 1 {p}")
            out.append(f"port {pn} n"); pn+=1
    out.append(f"rlabel metal3 {-6} {VDDY+2} {-5} {VDDY+3} 1 vdd"); out.append(f"port {pn} n"); pn+=1
    out.append(f"rlabel metal1 {xL} -13 {xL+1} -12 1 gnd"); out.append(f"port {pn} n")
    out.append("<< end >>")
    open(outname+".mag","w").write("\n".join(out)+"\n")
    print(f"wrote {outname}.mag : {len(cells)} cells, {len(nets)} signal nets, width {xR}")

if __name__=="__main__":
    allc=build_cla_netlist()
    arg = sys.argv[1] if len(sys.argv)>1 else ""
    if arg=="sub":
        sub=[c for c in allc if c[0] in ("c1a","c1b","c1y")]
        route(sub,"cla_sub","CLA subset")
    elif arg=="simd":
        route(build_simd_netlist(),"simd8_routed","8-bit SIMD adder",ports=SIMD_PORTS)
    else:
        route(allc,"cla4_routed","4-bit CLA")
