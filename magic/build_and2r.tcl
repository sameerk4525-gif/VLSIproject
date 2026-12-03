# build_and2r.tcl : full-custom HIERARCHICAL place-and-route of AND2 = NAND2 -> INV.
# Demonstrates the Part-I.8 methodology: place two DRC/LVS-clean standard cells,
# route the inter-cell net in metal2 (with an m2 via on the NAND2 output), bring
# a/b/y/vdd/gnd out as ports, extract hierarchically and LVS against the schematic.
# Placement + routing live in and2r.mag (use nand2 @x=0, use inv @x=46, metal2 link).
load and2r
box 10 -6 12 -4 ; label a   ; select area ; port make
box 22 -6 24 -4 ; label b   ; select area ; port make
box 62 18 64 20 ; label y   ; select area ; port make
box 0  38 1  40 ; label vdd ; select area ; port make
box 0 -13 1 -11 ; label gnd ; select area ; port make
save and2r
select top cell
drc check ; puts "DRC_ERRORS: [drc list count total]"
extract all
ext2spice lvs
ext2spice subcircuit top on
ext2spice -o and2r_ext.spice
puts "DONE and2r"
quit -noprompt
