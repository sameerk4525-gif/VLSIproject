Sameer-2025102012-PartI-registered-CLA-Fig1i
*======================================================================
* cla4_reg.sp : FULL registered 4-bit CLA datapath of Fig.1(i)
*   input DFFs (a0..3,b0..3,cin) -> cla4 core -> output DFFs (s0..3,cout)
*   all flip-flops share one clock; each sum bit drives the 20L/10L inverter.
*   Demonstrates single-cycle registered operation: operands launched before
*   a rising edge appear, added, and are re-registered at the next edge.
* Schematic deck (stdcells.sp). Post-layout = cla4_reg_pl.sp.
*======================================================================
.include ../models/TSMC_180nm.txt
.include ../subckts/stdcells.sp
.include ../subckts/cla4_core.sp
.param VDD=1.8

* ---- transmission gate + master-slave DFF ----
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
* ---- clock : period 2 ns (rising edges at 1,3,5,7,9 ns) ----
Vclk clk 0 PULSE(0 {VDD} 1n 60p 60p 0.94n 2n)

* ---- operand stimulus : held stable across each capture edge ----
* Phase 1 (<3n): A=1010(0xA) B=0101(0x5) cin=0 -> sum=1111 cout=0
* Phase 2 (>4n): A=1111(0xF) B=0001(0x1) cin=0 -> sum=0000 cout=1
Va0 a0_in 0 PWL(0 0        4n 0     4.05n {VDD}  12n {VDD})
Va1 a1_in 0 PWL(0 {VDD}    12n {VDD})
Va2 a2_in 0 PWL(0 0        4n 0     4.05n {VDD}  12n {VDD})
Va3 a3_in 0 PWL(0 {VDD}    12n {VDD})
Vb0 b0_in 0 PWL(0 {VDD}    12n {VDD})
Vb1 b1_in 0 PWL(0 0        4n 0     4.05n 0      12n 0)
Vb2 b2_in 0 PWL(0 {VDD}    4n {VDD} 4.05n 0      12n 0)
Vb3 b3_in 0 PWL(0 0        12n 0)
Vci cin_in 0 PWL(0 0       12n 0)

* ---- input register bank ----
Xra0 a0_in clk a0q vdd 0 dff
Xra1 a1_in clk a1q vdd 0 dff
Xra2 a2_in clk a2q vdd 0 dff
Xra3 a3_in clk a3q vdd 0 dff
Xrb0 b0_in clk b0q vdd 0 dff
Xrb1 b1_in clk b1q vdd 0 dff
Xrb2 b2_in clk b2q vdd 0 dff
Xrb3 b3_in clk b3q vdd 0 dff
Xrci cin_in clk ciq vdd 0 dff

* ---- combinational CLA core ----
Xcla a0q a1q a2q a3q b0q b1q b2q b3q ciq  s0c s1c s2c s3c coutc vdd 0 cla4

* ---- output register bank ----
Xrs0 s0c clk s0q vdd 0 dff
Xrs1 s1c clk s1q vdd 0 dff
Xrs2 s2c clk s2q vdd 0 dff
Xrs3 s3c clk s3q vdd 0 dff
Xrco coutc clk coq vdd 0 dff

* ---- required 20L/10L output inverter load on each registered sum bit ----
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
* NOTE: plot title "Sameer-2025102012-PartI-Q6-registered-CLA-Fig1i" is applied
* on the matplotlib figure (scripts/plot_reg.py); ngspice 'set curplottitle' is
* omitted here because it corrupts the heap on this large (14-DFF) deck.
tran 2p 12n
* registered outputs captured one edge after operands are launched;
* sampled by the external parser at 4 ns (phase 1: S=1111, cout=0) and
* 6 ns (phase 2: S=0000, cout=1).
set hcopydevtype=postscript
set hcopypscolor=1
hardcopy cla4_reg.ps v(clk) v(s0q) v(s1q) v(s2q) v(s3q) v(coq)
wrdata cla4_reg.dat v(clk) v(s0q) v(s1q) v(s2q) v(s3q) v(coq)
.endc
.end
