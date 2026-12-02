#!/usr/bin/env bash
# Regenerate coloured MAGIC layout PNGs for all cells (needs display, OpenGL render).
export DISPLAY=:0 XDG_RUNTIME_DIR=/run/user/1000
BASE=/home/sameer-khan/Desktop/VLSI/CourseProject
cd "$BASE/magic"
PY="$BASE/.venv/bin/python"

render() {  # cell  llx lly urx ury
  local cell=$1 l=$2 b=$3 r=$4 t=$5
  cat > /tmp/_pl.tcl <<TCL
drc off
load $cell
box $l $b $r $t
plot pnm /tmp/${cell}_layout.pnm
quit -noprompt
TCL
  magic -d OGL -T SCN6M_DEEP.09.tech27 /tmp/_pl.tcl >/dev/null 2>&1
  "$PY" - "$cell" <<'PY'
import sys, numpy as np
from PIL import Image
cell=sys.argv[1]
def rd(p):
    d=open(p,'rb').read();i=2;t=[]
    while len(t)<3:
        while d[i:i+1].isspace():i+=1
        if d[i:i+1]==b'#':
            while d[i:i+1]!=b'\n':i+=1
            continue
        s=i
        while not d[i:i+1].isspace():i+=1
        t.append(int(d[s:i]))
    w,h,_=t;i+=1
    return np.frombuffer(d[i:i+w*h*3],np.uint8).reshape(h,w,3)
a=rd("/tmp/%s_layout.pnm.pnm"%cell)
Image.fromarray(a).save("/home/sameer-khan/Desktop/VLSI/CourseProject/docs/figs/%s_layout.png"%cell)
print("wrote %s_layout.png"%cell, a.shape)
PY
}

render invout -8 -8 34 50
render nand2  -6 -14 40 41
render nand3  -6 -14 52 41
render nand4  -6 -14 64 41
render nand5  -6 -14 76 41
