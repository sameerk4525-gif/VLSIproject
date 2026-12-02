# tgr : rail-MATCHED transmission gate (template VDD 37-41, GND -14..-10).
# ng gate contact at bottom, pg gate contact in the mid-channel (y17-23),
# gates well separated (ng x8, pg x16). N||P, W=0.72u. For the routed DFF.
drc on
snap lambda
cellname rename UNNAMED tgr
select top cell
box 0 0 0 0

box -6 20 44 44 ; paint nwell
box 0  6  28 14 ; paint ndiffusion
box 0  26 28 34 ; paint pdiffusion

# ---- ng gate (NMOS) : poly over ndiff, bottom contact ----
box 8  -8 10 17 ; paint polysilicon
box 6  -8 12 -2 ; paint polysilicon
box 7  -7 11 -3 ; paint polycontact
box 7  -7 11 -3 ; paint metal1
# ---- pg gate (PMOS) : poly over pdiff, mid-channel contact ----
box 16 17 18 37 ; paint polysilicon
box 14 17 20 23 ; paint polysilicon
box 15 18 19 22 ; paint polycontact
box 15 18 19 22 ; paint metal1

# ---- in / out diffusion contacts + straps ----
box 1  7  5  13 ; paint ndcontact
box 1  27 5  33 ; paint pdcontact
box 1  7  5  33 ; paint metal1          ;# in strap
box 23 7  27 13 ; paint ndcontact
box 23 27 27 33 ; paint pdcontact
box 23 7  27 33 ; paint metal1          ;# out strap

# ---- VDD rail + n-well tie ----
box -6 37 44 41 ; paint metal1
box 34 37 38 41 ; paint nwc
box 34 37 38 41 ; paint metal1
# ---- GND rail + substrate tie ----
box -4 -14 40 -10 ; paint metal1
box 30 -14 34 -10 ; paint psc
box 30 -14 34 -10 ; paint metal1

# ---- ports : order (in out ng pg vdd gnd) ----
box 2  8  3  9   ; label in  ; select area label in  ; port make 1 ; port class input
box 24 8  25 9   ; label out ; select area label out ; port make 2 ; port class output
box 8  -6 9  -5  ; label ng  ; select area label ng  ; port make 3 ; port class input
box 16 19 17 20  ; label pg  ; select area label pg  ; port make 4 ; port class input
box -5 38 -4 39  ; label vdd ; select area label vdd ; port make 5 ; port class inout
box -3 -13 -2 -12; label gnd ; select area label gnd ; port make 6 ; port class inout

save tgr
select top cell
drc check ; drc catchup
puts "DRC_ERRORS: [drc list count total]"
extract all
ext2spice lvs
ext2spice cthresh 0
ext2spice -o tgr_ext.spice
puts "EXTRACT_DONE"
quit -noprompt
