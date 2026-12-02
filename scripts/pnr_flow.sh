#!/usr/bin/env bash
# Full P&R flow for one design: LEF -> DEF -> qrouter -> magic build+flatten+DRC+extract.
set -u
ROOT=/home/sameer-khan/Desktop/VLSI/CourseProject
QR=$ROOT/tools/qrouter-src/qrouter
D=$1; shift; CELLS="$*"
cd $ROOT
python3 scripts/pnr.py lef pnr/cells.lef $CELLS >/dev/null
python3 scripts/pnr.py def $D pnr/$D.def >/dev/null
cd pnr
printf 'lef cells.lef\n' > route.cfg
rm -f ${D}_route.def
"$QR" -c route.cfg $D 2>&1 | grep -iE "Final:" 
cd $ROOT
python3 scripts/pnr.py back $D pnr/${D}_route.def pnr/${D}_build.tcl >/dev/null
cd magic
cat > /tmp/bf.tcl <<TCL
drc on
drc euclidean on
cellname rename UNNAMED ${D}_routed
source $ROOT/pnr/${D}_build.tcl
save ${D}_routed
flatten ${D}_flat
load ${D}_flat
select top cell
drc check ; drc catchup
puts "DRC_${D} [drc list count total]"
set e [drc listall why]
foreach {msg boxes} \$e { puts "WHY [llength \$boxes] :: \$msg" }
save ${D}_flat
quit -noprompt
TCL
magic -dnull -noconsole -T SCN6M_DEEP.09.tech27 /tmp/bf.tcl 2>&1 | grep -iE "DRC_${D}|WHY"
