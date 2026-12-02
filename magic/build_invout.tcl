# Output inverter : Wp/Wn = 20L/10L, L = 2L  (SCN6M_DEEP, lambda = 0.09um)
# PMOS W = 20L (y 24..44), NMOS W = 10L (y 0..10), shared poly gate, output on right.
drc on
snap lambda
cellname rename UNNAMED invout

# diffusion strips
box 0  0  16 10 ; paint ndiffusion
box 0  24 26 44 ; paint pdiffusion
box -8 18 34 50 ; paint nwell

# poly gate (L=2) across both devices, input tab out to the left
box 7 -3 9 47 ; paint polysilicon
box -4 14 9 20 ; paint polysilicon

# source/drain contacts
box 1  1  5  9  ; paint ndcontact
box 11 1  15 9  ; paint ndcontact
box 1  25 5  43 ; paint pdcontact
box 21 25 25 43 ; paint pdcontact

# GND rail -> NMOS source (left)
box -8 -8 20 -4 ; paint metal1
box -4 -4 1  9  ; paint metal1
box 1  1  5  9  ; paint metal1
# VDD rail -> PMOS source (left)
box -8 46 34 50 ; paint metal1
box -4 39 5  46 ; paint metal1
box 1  25 5  43 ; paint metal1
# output : NMOS drain up to PMOS drain (right side)
box 11 1  15 9  ; paint metal1
box 11 9  25 13 ; paint metal1
box 21 13 25 43 ; paint metal1
# input : poly-to-metal on the left tab
box -4 15 0  19 ; paint polycontact
box -8 15 -4 19 ; paint metal1

box -7 -7 -6 -6 ; label gnd metal1
box -7 47 -6 48 ; label vdd metal1
box 22 20 23 21 ; label out metal1
box -7 16 -6 17 ; label in  metal1

save invout
select top cell
drc check
drc catchup
puts "DRC_ERRORS: [drc list count total]"
extract all
ext2spice lvs
ext2spice -o invout_extracted.spice
box -8 -8 34 50
plot pnm invout.pnm
after 3500
puts "DONE invout"
quit -noprompt
