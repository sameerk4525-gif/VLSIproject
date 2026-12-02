# Unit inverter (static CMOS), W=8L devices. Router-friendly: each signal pin
# has a CLEAN 6x6 lambda metal1 landing pad (no contact beneath) so an m1-m2
# via (m2contact) lands DRC-legally.  Rails metal1 top(VDD)/bottom(GND).
drc on
snap lambda
cellname rename UNNAMED inv
select top cell
box 0 0 0 0
box -6 20 31 44 ; paint nwell
box 0  6  20 14 ; paint ndiffusion
box 0  26 20 34 ; paint pdiffusion
box 10 -8 12 37 ; paint polysilicon
box 8  -8 14 -2 ; paint polysilicon
box 9  -7 13 -3 ; paint polycontact
box 9  -7 13 -3 ; paint metal1
box 1  7  5  13 ; paint ndcontact
box 15 7  19 13 ; paint ndcontact
box 1  27 5  33 ; paint pdcontact
box 15 27 19 33 ; paint pdcontact
box -6 37 31 41 ; paint metal1
box 1  27 5  37 ; paint metal1
box -4 -14 24 -10 ; paint metal1
box 1  -10 5  13  ; paint metal1
box 15 7  19 33 ; paint metal1
# ---- well/substrate taps ----
box 24 37 28 41 ; paint nwc      ;# n-well tie -> VDD
box 24 37 28 41 ; paint metal1
box 16 -14 20 -10 ; paint psc    ;# substrate tie -> GND
# ---- clean metal1 PIN LANDINGS + pre-built m1->m2 via (router sees m2) ----
box 9  -7 19 -1 ; paint metal1   ;# input a : bridge poly-contact -> clean pad x14-19
box 14 -7 20 -1 ; paint m2contact ;# via1 on clean m1 (no contact beneath)
box 14 16 20 22 ; paint metal1   ;# output y: pad on drain column, poly-channel row
box 14 16 20 22 ; paint m2contact ;# via1 on clean m1
# ---- ports on METAL2 : index sets subckt pin order  (a y vdd gnd) ----
box 16 -5 17 -4 ; label a   ; select area label a   ; port make 1 ; port class input
box 16 18 17 19 ; label y   ; select area label y   ; port make 2 ; port class output
box -5 38 -4 39 ; label vdd ; select area label vdd ; port make 3 ; port class inout
box -3 -13 -2 -12 ; label gnd ; select area label gnd ; port make 4 ; port class inout
save inv
select top cell
drc check ; drc catchup
puts "DRC_ERRORS: [drc list count total]"
extract all
ext2spice lvs
ext2spice cthresh 0
ext2spice -o inv_ext.spice
puts "EXTRACT_DONE"
quit -noprompt
