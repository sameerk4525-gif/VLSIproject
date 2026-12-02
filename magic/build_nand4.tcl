# 4-input NAND : 4 PMOS parallel + 4 NMOS series ; gates at x = 10,22,34,46
drc on
snap lambda
cellname rename UNNAMED nand4

box 0  6  58 14 ; paint ndiffusion
box 0  26 58 34 ; paint pdiffusion
box -6 20 64 40 ; paint nwell

box 10 -8 12 37 ; paint polysilicon
box 22 -8 24 37 ; paint polysilicon
box 34 -8 36 37 ; paint polysilicon
box 46 -8 48 37 ; paint polysilicon
box 8  -8 14 -2 ; paint polysilicon
box 20 -8 26 -2 ; paint polysilicon
box 32 -8 38 -2 ; paint polysilicon
box 44 -8 50 -2 ; paint polysilicon
box 9  -7 13 -3 ; paint polycontact
box 21 -7 25 -3 ; paint polycontact
box 33 -7 37 -3 ; paint polycontact
box 45 -7 49 -3 ; paint polycontact
box 9  -7 13 -3 ; paint metal1
box 21 -7 25 -3 ; paint metal1
box 33 -7 37 -3 ; paint metal1
box 45 -7 49 -3 ; paint metal1

box 1  7  5  13 ; paint ndcontact
box 51 7  55 13 ; paint ndcontact
box 1  27 5  33 ; paint pdcontact
box 15 27 19 33 ; paint pdcontact
box 27 27 31 33 ; paint pdcontact
box 39 27 43 33 ; paint pdcontact
box 51 27 55 33 ; paint pdcontact

box -6 37 64 41 ; paint metal1
box 1  27 5  37 ; paint metal1
box 27 27 31 37 ; paint metal1
box 51 27 55 37 ; paint metal1
box -6 -14 64 -10 ; paint metal1
box 1  -14 5  13  ; paint metal1
box 15 27 19 33 ; paint metal1
box 15 14 19 33 ; paint metal1
box 15 14 55 18 ; paint metal1
box 39 14 43 33 ; paint metal1
box 51 7  55 18 ; paint metal1

box -5 38 -4 39 ; label vdd metal1
box -5 -13 -4 -12 ; label gnd metal1
box 10 -6 11 -5 ; label a metal1
box 22 -6 23 -5 ; label b metal1
box 34 -6 35 -5 ; label c metal1
box 46 -6 47 -5 ; label d metal1
box 52 9  53 10 ; label y metal1

save nand4
select top cell
drc check
drc catchup
puts "DRC_ERRORS: [drc list count total]"
extract all
ext2spice lvs
ext2spice -o nand4_extracted.spice
box -6 -14 64 41
plot pnm nand4.pnm
after 3000
puts "DONE nand4"
quit -noprompt
