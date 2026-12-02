# 2-input NAND : 2 PMOS parallel (pull-up) + 2 NMOS series (pull-down)
# gate pitch 12L, gates at x = 10,22 ; W = 0.72u (8L)
drc on
snap lambda
cellname rename UNNAMED nand2

box 0  6  34 14 ; paint ndiffusion
box 0  26 34 34 ; paint pdiffusion
box -6 20 40 40 ; paint nwell

# poly gates with bottom contact tabs
box 10 -8 12 37 ; paint polysilicon
box 22 -8 24 37 ; paint polysilicon
box 8  -8 14 -2 ; paint polysilicon
box 20 -8 26 -2 ; paint polysilicon
box 9  -7 13 -3 ; paint polycontact
box 21 -7 25 -3 ; paint polycontact
box 9  -7 13 -3 ; paint metal1
box 21 -7 25 -3 ; paint metal1

# NMOS series contacts : left = GND, right = Y
box 1  7  5  13 ; paint ndcontact
box 29 7  33 13 ; paint ndcontact
# PMOS parallel contacts : VDD / Y / VDD
box 1  27 5  33 ; paint pdcontact
box 15 27 19 33 ; paint pdcontact
box 29 27 33 33 ; paint pdcontact

# VDD rail + source straps
box -6 37 40 41 ; paint metal1
box 1  27 5  37 ; paint metal1
box 29 27 33 37 ; paint metal1
# GND rail + NMOS source strap
box -4 -14 38 -10 ; paint metal1
box 1  -14 5  13  ; paint metal1
# Y net : PMOS middle drain tied to NMOS right contact
box 15 27 19 33 ; paint metal1
box 15 14 19 33 ; paint metal1
box 15 14 33 18 ; paint metal1
box 29 7  33 18 ; paint metal1

box -5 38 -4 39 ; label vdd metal1
box -3 -13 -2 -12 ; label gnd metal1
box 10 -6 11 -5 ; label a metal1
box 22 -6 23 -5 ; label b metal1
box 30 9  31 10 ; label y metal1

save nand2
select top cell
drc check
drc catchup
puts "DRC_ERRORS: [drc list count total]"
extract all
ext2spice lvs
ext2spice -o nand2_extracted.spice
box -6 -14 40 41
plot pnm nand2.pnm
after 3000
puts "DONE nand2"
quit -noprompt
