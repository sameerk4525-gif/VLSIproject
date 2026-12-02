# and2 (FLAT compound cell) = NAND2 stage + inverter stage, yb routed in the
# clear mid-channel (y15..24) on metal1.  y = (a.b).
drc on
snap lambda
cellname rename UNNAMED and2
select top cell
box 0 0 0 0

# ======== NAND2 stage (x -6..40), identical to stand-alone nand2 ========
box 0  6  34 14 ; paint ndiffusion
box 0  26 34 34 ; paint pdiffusion
box -6 20 82 44 ; paint nwell
# poly gates a,b with bottom contact tabs
box 10 -8 12 37 ; paint polysilicon
box 22 -8 24 37 ; paint polysilicon
box 8  -8 14 -2 ; paint polysilicon
box 20 -8 26 -2 ; paint polysilicon
box 9  -7 13 -3 ; paint polycontact
box 21 -7 25 -3 ; paint polycontact
box 9  -7 13 -3 ; paint metal1
box 21 -7 25 -3 ; paint metal1
# NMOS series contacts : left = GND, right = yb
box 1  7  5  13 ; paint ndcontact
box 29 7  33 13 ; paint ndcontact
# PMOS parallel contacts : VDD / yb / VDD
box 1  27 5  33 ; paint pdcontact
box 15 27 19 33 ; paint pdcontact
box 29 27 33 33 ; paint pdcontact
# yb net : PMOS middle drain tied to NMOS right contact (up into mid-channel)
box 15 27 19 33 ; paint metal1
box 15 14 19 33 ; paint metal1
box 15 14 33 18 ; paint metal1
box 29 7  33 18 ; paint metal1

# ======== Inverter stage (x 46..66) ========
box 46 6  66 14 ; paint ndiffusion
box 46 26 66 34 ; paint pdiffusion
# inverter gate poly (through both diffs) + contact tab in mid-channel
box 56 -8 58 37 ; paint polysilicon
box 50 18 58 24 ; paint polysilicon
box 51 19 55 23 ; paint polycontact
box 51 19 55 23 ; paint metal1
# source contacts (left = supplies) / drain contacts (right = y out)
box 47 7  51 13 ; paint ndcontact      ;# GND
box 61 7  65 13 ; paint ndcontact      ;# y
box 47 27 51 33 ; paint pdcontact      ;# VDD
box 61 27 65 33 ; paint pdcontact      ;# y
# y output net (right contacts tied)
box 61 7  65 33 ; paint metal1

# ======== yb strap : nand2 yb (x15..19 up-channel) -> inv gate tab (x55..59) ========
box 15 18 55 22 ; paint metal1

# ======== Power rails ========
box -6 37 82 41 ; paint metal1         ;# VDD rail
box 1  27 5  37 ; paint metal1         ;# nand2 PMOS-L source strap
box 29 27 33 37 ; paint metal1         ;# nand2 PMOS-R source strap
box 47 27 51 37 ; paint metal1         ;# inv PMOS source strap
box -4 -14 70 -10 ; paint metal1       ;# GND rail
box 1  -14 5  13 ; paint metal1        ;# nand2 NMOS source strap
box 47 -14 51 13 ; paint metal1        ;# inv NMOS source strap

# ======== well / substrate taps ========
box 74 37 78 41 ; paint nwc
box 74 37 78 41 ; paint metal1
box 58 -14 62 -10 ; paint psc
box 58 -14 62 -10 ; paint metal1

# ======== ports : order (a b y vdd gnd) ========
box 10 -6 11 -5  ; label a   ; select area label a   ; port make 1 ; port class input
box 22 -6 23 -5  ; label b   ; select area label b   ; port make 2 ; port class input
box 62 9  63 10  ; label y   ; select area label y   ; port make 3 ; port class output
box -5 38 -4 39  ; label vdd ; select area label vdd ; port make 4 ; port class inout
box -3 -13 -2 -12; label gnd ; select area label gnd ; port make 5 ; port class inout

save and2
select top cell
drc check ; drc catchup
puts "DRC_ERRORS: [drc list count total]"
extract all
ext2spice lvs
ext2spice cthresh 0
ext2spice -o and2_ext.spice
puts "EXTRACT_DONE"
quit -noprompt
