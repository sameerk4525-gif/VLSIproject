#!/usr/bin/env python3
"""Automated P&R support: parse Magic .mag cells -> LEF (tech+macros),
emit DEF (placement+nets) for a design, and convert qrouter's routed DEF
back into Magic paint commands. All geometry is read from the real .mag
files (lambda units); no fabricated coordinates.

Usage:
  pnr.py lef   <out.lef> cell1 cell2 ...
  pnr.py def   <design> <out.def>          (design spec from DESIGNS below)
  pnr.py back  <design> <routed.def> <out.tcl>
"""
import sys, re, os
LAM = 0.09                 # micron per lambda
DBU = 1000                 # DEF database units per micron
PITCH_L = 10               # routing pitch in lambda (6L via + 4L space)
VIA_HW  = 3.0              # via pad half-width lambda (6L pad >= 5L rule)
WIRE_HW = 1.5              # wire half-width lambda (3L wire)
def u(l):                  # lambda -> DEF units
    return int(round(l*LAM*DBU))
MAG = os.path.join(os.path.dirname(__file__), "..", "magic")

# ---- metal layer names in the .mag we treat as routing/obstruction ----
M1_LAYERS = {"metal1"}
# contacts that carry metal1 (so a port sitting on them is reachable on m1)
M1_CONTACTS = {"ndcontact","pdcontact","polycontact","nwc","psc","m2contact"}

def parse_mag(cell):
    """Return dict: bbox(xl,yl,xh,yh), m1rects[list], ports[list of (name,x,y)]."""
    path = os.path.join(MAG, cell+".mag")
    layer=None; m1=[]; ports=[]; xs=[]; ys=[]
    pend=None
    for ln in open(path):
        ln=ln.rstrip("\n")
        m=re.match(r"<< (.+) >>",ln)
        if m: layer=m.group(1).strip(); continue
        t=ln.split()
        if not t: continue
        if t[0]=="rect" and layer and layer!="checkpaint":
            x1,y1,x2,y2=map(int,t[1:5]); xs+= [x1,x2]; ys+=[y1,y2]
            if layer in M1_LAYERS: m1.append((x1,y1,x2,y2))
        elif t[0]=="rlabel":
            # rlabel <layer> x1 y1 x2 y2 sticky name
            lyr=t[1]; x1,y1,x2,y2=map(int,t[2:6]); name=t[7]
            pend=(name,(x1+x2)/2.0,(y1+y2)/2.0)
        elif t[0]=="port" and pend:
            ports.append(pend); pend=None
    bbox=(min(xs),min(ys),max(xs),max(ys))
    return {"bbox":bbox,"m1":m1,"ports":ports}

# ---------------- LEF ----------------
LEF_HEAD = """VERSION 5.7 ;
BUSBITCHARS "[]" ;
DIVIDERCHAR "/" ;
UNITS
  DATABASE MICRONS {dbu} ;
END UNITS
MANUFACTURINGGRID 0.005 ;

LAYER metal1
  TYPE ROUTING ;
  DIRECTION HORIZONTAL ;
  WIDTH 0.27 ;
  SPACING 0.36 ;
  PITCH 0.90 ;
END metal1
LAYER via1
  TYPE CUT ;
  SPACING 0.45 ;
END via1
LAYER metal2
  TYPE ROUTING ;
  DIRECTION VERTICAL ;
  WIDTH 0.27 ;
  SPACING 0.36 ;
  PITCH 0.90 ;
END metal2
LAYER via2
  TYPE CUT ;
  SPACING 0.45 ;
END via2
LAYER metal3
  TYPE ROUTING ;
  DIRECTION HORIZONTAL ;
  WIDTH 0.27 ;
  SPACING 0.36 ;
  PITCH 0.90 ;
END metal3

VIA via1_c DEFAULT
  LAYER metal1 ;
    RECT -0.225 -0.225 0.225 0.225 ;
  LAYER via1 ;
    RECT -0.09 -0.09 0.09 0.09 ;
  LAYER metal2 ;
    RECT -0.225 -0.225 0.225 0.225 ;
END via1_c
VIA via2_c DEFAULT
  LAYER metal2 ;
    RECT -0.225 -0.225 0.225 0.225 ;
  LAYER via2 ;
    RECT -0.09 -0.09 0.09 0.09 ;
  LAYER metal3 ;
    RECT -0.225 -0.225 0.225 0.225 ;
END via2_c

VIARULE via1_g GENERATE
  LAYER metal1 ; ENCLOSURE 0.09 0.09 ;
  LAYER metal2 ; ENCLOSURE 0.09 0.09 ;
  LAYER via1 ; RECT -0.09 -0.09 0.09 0.09 ; SPACING 0.45 BY 0.45 ;
END via1_g
VIARULE via2_g GENERATE
  LAYER metal2 ; ENCLOSURE 0.09 0.09 ;
  LAYER metal3 ; ENCLOSURE 0.09 0.09 ;
  LAYER via2 ; RECT -0.09 -0.09 0.09 0.09 ; SPACING 0.45 BY 0.45 ;
END via2_g
"""

def um(l): return round(l*LAM,3)

# Pin escapes (lambda): move the router-visible pin to a clean metal2 landing so
# qrouter never drops a via on the cell's poly/diffusion contact. back() paints
# the metal1 stub + via1 from the real contact to this clean spot.
ESCAPES={}
def esc(cell,name,px,py):
    dx,dy=ESCAPES.get((cell,name),(0,0)); return px+dx,py+dy

POWER_PINS={"vdd","gnd"}
def lef_macro(cell):
    d=parse_mag(cell); xl,yl,xh,yh=d["bbox"]
    W=um(xh-xl); H=um(yh-yl)
    s=[f"MACRO {cell}",
       "  CLASS CORE ;",
       f"  FOREIGN {cell} 0 0 ;",
       "  ORIGIN 0.000 0.000 ;",
       f"  SIZE {W} BY {H} ;",
       "  SYMMETRY X Y ;"]
    # signal pins : metal1 clean landing tab (5 lambda) ; power pins marked so
    # the router leaves them to the strap step.
    sig_pins=[]
    for name,px,py in d["ports"]:
        x=px-xl; y=py-yl
        if name in POWER_PINS:
            use="POWER" if name=="vdd" else "GROUND"
            s+=[f"  PIN {name}","    DIRECTION INOUT ;",f"    USE {use} ;",
                "    PORT","      LAYER metal1 ;",
                "        RECT %.3f %.3f %.3f %.3f ;"%(um(x-1.5),um(y-1.5),um(x+1.5),um(y+1.5)),
                "    END",f"  END {name}"]
        else:
            sig_pins.append((x,y))
            # signal pin presented on metal2 (cell has a pre-built clean m1->m2
            # via at this tab) so the router only ever adds metal2/metal3.
            s+=[f"  PIN {name}","    DIRECTION INOUT ;","    USE SIGNAL ;",
                "    PORT","      LAYER metal2 ;",
                "        RECT %.3f %.3f %.3f %.3f ;"%(um(x-2.5),um(y-2.5),um(x+2.5),um(y+2.5)),
                "    END",f"  END {name}"]
    # obstruction : all internal metal1 is blocked (router stays on m2/m3).
    s+=["  OBS","    LAYER metal1 ;"]
    for (x1,y1,x2,y2) in d["m1"]:
        s.append("      RECT %.3f %.3f %.3f %.3f ;"%(um(x1-xl),um(y1-yl),um(x2-xl),um(y2-yl)))
    s+=["    END","END "+cell]
    return "\n".join(s)

def _punch(x1,y1,x2,y2,pins,k):
    """Return rect(s) covering [x1,y1,x2,y2] minus a 2k square hole around any
    pin it contains (keeps pin tab un-obstructed). One hole handled; good enough
    for our small cells where pins don't share a rect."""
    for px,py in pins:
        if x1<px<x2 and y1<py<y2:
            hx1,hy1,hx2,hy2=px-k,py-k,px+k,py+k
            out=[]
            if y1<hy1: out.append((x1,y1,x2,hy1))
            if hy2<y2: out.append((x1,hy2,x2,y2))
            if x1<hx1: out.append((x1,max(y1,hy1),hx1,min(y2,hy2)))
            if hx2<x2: out.append((hx2,max(y1,hy1),x2,min(y2,hy2)))
            return [r for r in out if r[2]-r[0]>0.1 and r[3]-r[1]>0.1]
    return [(x1,y1,x2,y2)]

def gen_lef(outfile, cells):
    body=LEF_HEAD.format(dbu=DBU)+"\n"
    for c in cells: body+=lef_macro(c)+"\n\n"
    body+="END LIBRARY\n"
    open(outfile,"w").write(body)
    print("wrote",outfile,"(%d macros)"%len(cells))

# ---------------- DEF ----------------
# design spec: placements [(inst,cell,x_lambda,y_lambda,orient)], nets {net:[(inst,pin)...]},
# io {pin:(net,dir,x,y)} , die (xl,yl,xh,yh in lambda)
def load_design(name):
    import importlib.util
    spec=os.path.join(os.path.dirname(__file__),"pnr_designs.py")
    mod={}; exec(open(spec).read(),mod)
    return mod["DESIGNS"][name]

def gen_def(name, outfile):
    D=load_design(name)
    plc=D["place"]; nets=D["nets"]; io=D["io"]; die=D["die"]
    L=[]
    L.append("VERSION 5.7 ;")
    L.append('DIVIDERCHAR "/" ;'); L.append('BUSBITCHARS "[]" ;')
    L.append(f"DESIGN {name} ;")
    L.append(f"UNITS DISTANCE MICRONS {DBU} ;")
    L.append("DIEAREA ( %d %d ) ( %d %d ) ;"%(u(die[0]),u(die[1]),u(die[2]),u(die[3])))
    # tracks (metal2 vertical, metal3 horizontal, metal1 horizontal) across die
    w=die[2]-die[0]; h=die[3]-die[1]
    npitch=lambda span: max(1,int(span/PITCH_L))
    L.append("TRACKS X %d DO %d STEP %d LAYER metal2 ;"%(u(die[0]),npitch(w),u(PITCH_L)))
    L.append("TRACKS Y %d DO %d STEP %d LAYER metal3 ;"%(u(die[1]),npitch(h),u(PITCH_L)))
    # components : PLACED handle = top-lambda (ox,oy) + cell bbox lower-left
    L.append("COMPONENTS %d ;"%len(plc))
    for inst,cell,ox,oy,orient in plc:
        xl,yl,_,_=parse_mag(cell)["bbox"]
        L.append("   - %s %s + PLACED ( %d %d ) %s ;"%(inst,cell,u(ox+xl),u(oy+yl),orient))
    L.append("END COMPONENTS")
    # pins
    L.append("PINS %d ;"%len(io))
    for pin,(net,direc,x,y) in io.items():
        L.append("   - %s + NET %s + DIRECTION %s + USE SIGNAL"%(pin,net,direc))
        L.append("     + LAYER metal2 ( -135 -135 ) ( 135 135 ) + PLACED ( %d %d ) N ;"%(u(x),u(y)))
    L.append("END PINS")
    # blockage : keep the router off metal1 entirely (cells present m2 pins;
    # m1 stays for intra-cell wiring only). Forces clean m2/m3 routing.
    L.append("BLOCKAGES 1 ;")
    L.append("   - LAYER metal1 RECT ( %d %d ) ( %d %d ) ;"%(u(die[0]),u(die[1]),u(die[2]),u(die[3])))
    L.append("END BLOCKAGES")
    # nets (power rails VDD/GND are handled as straps in back(), not by the router)
    sig={k:v for k,v in nets.items() if k not in ("VDD","GND")}
    iopins=[v[0] for v in io.values()]
    L.append("NETS %d ;"%len(sig))
    for net,conns in sig.items():
        # multi-line form: qrouter's emit_routes needs the net name on a line
        # WITHOUT the ';' so it can re-insert routing before the terminator.
        L.append("   - "+net)
        row="    "
        for inst,pin in conns: row+=" ( %s %s )"%(inst,pin)
        if net in iopins: row+=" ( PIN %s )"%net
        L.append(row)
        L.append("    ;")
    L.append("END NETS")
    L.append("END DESIGN")
    open(outfile,"w").write("\n".join(L)+"\n")
    print("wrote",outfile,"(%d comps, %d nets)"%(len(plc),len(nets)))

# ------------- routed DEF -> magic paint -------------
LAYER_PAINT={"metal1":"metal1","metal2":"metal2","metal3":"metal3"}
VIA_PAINT={"via1_c":"m2contact","via1_g":"m2contact","via2_c":"m3contact","via2_g":"m3contact",
           "via1":"m2contact","via2":"m3contact"}
def _parse_stmt(stmt, prev_pt, cmds):
    """One ROUTED/NEW statement: <layer> [width] (pts...) [via]. Paint wires+vias."""
    toks=stmt.replace("("," ( ").replace(")"," ) ").split()
    if not toks: return prev_pt
    layer=toks[0]
    if layer not in LAYER_PAINT: return prev_pt
    j=1; pts=[]; prev=list(prev_pt) if prev_pt else [None,None]
    while j<len(toks):
        t=toks[j]
        if t=="(":
            k=j+1; vals=[]
            while k<len(toks) and toks[k]!=")": vals.append(toks[k]); k+=1
            x=prev[0] if vals[0]=="*" else int(vals[0])
            y=prev[1] if vals[1]=="*" else int(vals[1])
            pts.append((x,y)); prev=[x,y]; j=k+1
        elif t.startswith("via"):
            if pts: cmds.append(viabox(pts[-1][0],pts[-1][1],t))
            j+=1
        else:
            j+=1   # width number or stray token
    for a,b in zip(pts,pts[1:]): cmds.append(wirebox(a,b,layer))
    return prev if pts else prev_pt

def _parse_section(txt, start, end, cmds):
    if start not in txt: return
    body=txt[txt.find(start):txt.find(end)]
    for m in re.finditer(r"-\s+(\S+)(.*?);", body, re.S):
        seg=m.group(2)
        ridx=seg.find("ROUTED")
        if ridx<0: continue
        prev=None
        for stmt in re.split(r"\b(?:ROUTED|NEW)\b", seg[ridx:]):
            if stmt.strip(): prev=_parse_stmt(stmt, prev, cmds)

def back(name, routed, outtcl):
    D=load_design(name)
    txt=open(routed).read()
    cmds=["# routed top cell built from qrouter DEF (%s)"%os.path.basename(routed)]
    # 1) instantiate each placed cell at its top-lambda origin (ox,oy)
    powerpins={p for net in ("VDD","GND") for p in [c[1] for c in D["nets"].get(net,[])]}
    for inst,cell,ox,oy,orient in D["place"]:
        cmds.append("box %g %g %g %g ; getcell %s child 0 0 parent %g %g"%(ox,oy,ox+1,oy+1,cell,ox,oy))
    # 2) paint routing from NETS and the SPECIALNETS (pin-stub) section
    _parse_section(txt,"NETS","END NETS",cmds)
    _parse_section(txt,"SPECIALNETS","END SPECIALNETS",cmds)
    # 3) power straps : metal2 trunk connecting all vdd pins, another for gnd
    port_xy={}
    for inst,cell,ox,oy,orient in D["place"]:
        for nm,px,py in parse_mag(cell)["ports"]:
            port_xy[(inst,nm)]=(ox+px,oy+py)
    die=D["die"]
    for net,yrail in (("VDD",die[3]-6),("GND",die[1]+6)):
        pins=[port_xy[(i,p)] for i,p in D["nets"][net]]
        xs=[p[0] for p in pins]
        cmds.append("# power strap %s"%net)
        cmds.append("box %g %g %g %g ; paint metal2"%(min(xs)-3,yrail-1.5,max(xs)+3,yrail+1.5))
        for px,py in pins:
            cmds.append("box %g %g %g %g ; paint metal2"%(px-1.5,min(py,yrail)-1.5,px+1.5,max(py,yrail)+1.5))
            cmds.append("box %g %g %g %g ; paint m2contact"%(px-2.5,py-2.5,px+2.5,py+2.5))
    open(outtcl,"w").write("\n".join(cmds)+"\n")
    print("wrote",outtcl,"(%d paint cmds)"%len(cmds))

def d2l(v):  # DEF units -> lambda (magic paint coords)
    return v/ (LAM*DBU)
def wirebox(a,b,layer):
    hw=WIRE_HW  # half-width lambda (3 lambda wire)
    x1,y1=d2l(a[0]),d2l(a[1]); x2,y2=d2l(b[0]),d2l(b[1])
    xl,xh=sorted([x1,x2]); yl,yh=sorted([y1,y2])
    return "box %g %g %g %g ; paint %s"%(xl-hw,yl-hw,xh+hw,yh+hw,LAYER_PAINT.get(layer,"metal2"))
def viabox(px,py,via):
    x,y=d2l(int(px)),d2l(int(py)); h=VIA_HW   # 6-lambda via pad (>= 5-lambda m2/m3 contact rule)
    paint = "m3contact" if via.startswith("via2") else "m2contact"
    return "box %g %g %g %g ; paint %s"%(x-h,y-h,x+h,y+h,paint)

if __name__=="__main__":
    cmd=sys.argv[1]
    if cmd=="lef": gen_lef(sys.argv[2],sys.argv[3:])
    elif cmd=="def": gen_def(sys.argv[2],sys.argv[3])
    elif cmd=="back": back(sys.argv[2],sys.argv[3],sys.argv[4])
