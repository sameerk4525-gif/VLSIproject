# Transmission gate : NMOS||PMOS. Router-friendly clean m1 pin landings.
# ng(bottom)/pg(top) gate tabs, in/out pass nodes. W=8L, L=2L.
drc on
snap lambda
cellname rename UNNAMED tg
select top cell
box 0 0 0 0
box -6 24 31 53 ; paint nwell
box 0  6  20 14 ; paint ndiffusion
box 0  30 20 38 ; paint pdiffusion
# NMOS gate ng
box 10 -8 12 17 ; paint polysilicon
box 8  -8 14 -4 ; paint polysilicon
box 9  -7 13 -3 ; paint polycontact
box 9  -7 13 -3 ; paint metal1
# PMOS gate pg
box 10 27 12 47 ; paint polysilicon
box 8  41 14 47 ; paint polysilicon
box 9  42 13 46 ; paint polycontact
box 9  42 13 46 ; paint metal1
# diffusion contacts
box 1  7  5  13 ; paint ndcontact
box 15 7  19 13 ; paint ndcontact
box 1  31 5  37 ; paint pdcontact
box 15 31 19 37 ; paint pdcontact
# in net (left column) / out net (right column)
box 1  7  5  37 ; paint metal1
box 15 7  19 37 ; paint metal1
# VDD rail + n-well tie
box -6 52 31 56 ; paint metal1
box 24 44 28 48 ; paint nwc
box 24 44 28 56 ; paint metal1
# GND rail + substrate tie
box -4 -16 24 -12 ; paint metal1
box 16 -16 20 -12 ; paint psc
box 16 -16 20 -12 ; paint metal1
# ---- clean metal1 PIN LANDINGS + pre-built m1->m2 via (router sees m2) ----
box 0  16 6  22 ; paint metal1   ;# in  pad (left column, poly channel row)
box 0  16 6  22 ; paint m2contact
box 14 16 20 22 ; paint metal1   ;# out pad (right column)
box 14 16 20 22 ; paint m2contact
box 9  -7 19 -1 ; paint metal1   ;# ng  pad (bridge poly-contact -> clean x14-19)
box 14 -7 20 -1 ; paint m2contact
box 9  41 19 47 ; paint metal1   ;# pg  pad (bridge poly-contact -> clean x14-19)
box 14 41 20 47 ; paint m2contact
# ---- ports on METAL2 : order (in out ng pg vdd gnd) ----
box 2  18 3  19  ; label in  ; select area label in  ; port make 1 ; port class input
box 16 18 17 19  ; label out ; select area label out ; port make 2 ; port class output
box 16 -5 17 -4  ; label ng  ; select area label ng  ; port make 3 ; port class input
box 16 43 17 44  ; label pg  ; select area label pg  ; port make 4 ; port class input
box -5 53 -4 54  ; label vdd ; select area label vdd ; port make 5 ; port class inout
box -3 -15 -2 -14; label gnd ; select area label gnd ; port make 6 ; port class inout
save tg
select top cell
drc check ; drc catchup
puts "DRC_ERRORS: [drc list count total]"
extract all
ext2spice lvs
ext2spice cthresh 0
ext2spice -o tg_ext.spice
puts "EXTRACT_DONE"
quit -noprompt
