Sameer-2025102012-PartI-registered-CLA-fsweep
*======================================================================
* cla4_reg_sweep.sp : experimental f_max of the registered Fig.1(i)
* datapath by CLOCK-PERIOD sweep.  Parameter TC (clock period) is set by
* the driver script. Operands: phase1 (A=1010,B=0101 -> S=1111) held, then
* switched to phase2 (A=1111,B=0001 -> S=0000,Cout=1) just after edge-1.
* Edges at TC,2TC,3TC,...  Output register captures phase-2 result at
* edge-3; it is sampled at 3.5*TC. If TC < tCQ+tpd+tsetup the CLA cannot
* settle between edge-2 and edge-3 and the captured result is wrong.
* default = schematic stdcells.sp; use stdcells_pl.sp for the post-layout sweep.
*======================================================================
.include ../models/TSMC_180nm.txt
.include ../subckts/stdcells.sp   ;; schematic; swap to stdcells_pl.sp for post-layout
.include ../subckts/cla4_core.sp
.param VDD=1.8
.param TC=1n

.subckt tg in out ng pg vdd gnd
MN in ng out gnd CMOSN W=0.72u L=0.18u
MP in pg out vdd CMOSP W=0.72u L=0.18u
.ends
.subckt dff d clk q vdd gnd
Xclkb clk clkb vdd gnd inv
Xtgm   d   mi  clkb clk vdd gnd tg
Xim1   mi  mo  vdd gnd inv
Xim2   mo  mfb vdd gnd inv
Xtgmf  mfb mi  clk clkb vdd gnd tg
Xtgs   mo  si  clk clkb vdd gnd tg
Xisq   si  q   vdd gnd inv
Xisfb  q   sfb vdd gnd inv
Xtgsf  sfb si  clkb clk vdd gnd tg
.ends

Vdd vdd 0 DC {VDD}
* clock: rising edges at TC, 2TC, 3TC, 4TC ...
Vclk clk 0 PULSE(0 {VDD} {TC} 30p 30p '{TC}/2-30p' {TC})
* operands: phase1 until just after edge-1, then phase2 (switch at 1.25*TC)
Va0 a0_in 0 PWL(0 0     '1.2*TC' 0     '1.25*TC' {VDD} '10*TC' {VDD})
Va1 a1_in 0 DC {VDD}
Va2 a2_in 0 PWL(0 0     '1.2*TC' 0     '1.25*TC' {VDD} '10*TC' {VDD})
Va3 a3_in 0 DC {VDD}
Vb0 b0_in 0 DC {VDD}
Vb1 b1_in 0 PWL(0 0     '1.2*TC' 0     '1.25*TC' 0     '10*TC' 0)
Vb2 b2_in 0 PWL(0 {VDD} '1.2*TC' {VDD} '1.25*TC' 0     '10*TC' 0)
Vb3 b3_in 0 DC 0
Vci cin_in 0 DC 0

Xra0 a0_in clk a0q vdd 0 dff
Xra1 a1_in clk a1q vdd 0 dff
Xra2 a2_in clk a2q vdd 0 dff
Xra3 a3_in clk a3q vdd 0 dff
Xrb0 b0_in clk b0q vdd 0 dff
Xrb1 b1_in clk b1q vdd 0 dff
Xrb2 b2_in clk b2q vdd 0 dff
Xrb3 b3_in clk b3q vdd 0 dff
Xrci cin_in clk ciq vdd 0 dff
Xcla a0q a1q a2q a3q b0q b1q b2q b3q ciq s0c s1c s2c s3c coutc vdd 0 cla4
Xrs0 s0c clk s0q vdd 0 dff
Xrs1 s1c clk s1q vdd 0 dff
Xrs2 s2c clk s2q vdd 0 dff
Xrs3 s3c clk s3q vdd 0 dff
Xrco coutc clk coq vdd 0 dff
Xl0 s0q s0b vdd 0 invout
Xl1 s1q s1b vdd 0 invout
Xl2 s2q s2b vdd 0 invout
Xl3 s3q s3b vdd 0 invout
Xlc coq cob vdd 0 invout
Cl0 s0b 0 5f
Cl1 s1b 0 5f
Cl2 s2b 0 5f
Cl3 s3b 0 5f
Clc cob 0 5f

.control
tran 2p 10n   ;; 10 clock periods at default TC=1n (driver overrides TC/TSTOP for the sweep)
* sample phase-2 registered result at 3.5*TC (expect S=0000, Cout=1)
wrdata cla4_reg_sweep.dat v(s0q) v(s1q) v(s2q) v(s3q) v(coq)
.endc
.end
