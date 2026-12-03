Sameer-2025102012-PartI-DFF-timing
* dff.sp : Positive-edge-triggered master-slave D flip-flop (TG based)
* Uses transmission gates + inverters (Weste-Harris style).
* Q = D sampled on the rising edge of CLK.
*======================================================================

* transmission gate: conducts in->out when ng=1 (NMOS) and pg=0 (PMOS)
.subckt tg in out ng pg vdd gnd
MN in ng out gnd CMOSN W=0.72u L=0.18u
MP in pg out vdd CMOSP W=0.72u L=0.18u
.ends

.subckt dff d clk q vdd gnd
* clock inverter
Xclkb clk clkb vdd gnd inv
* ---- Master latch (transparent when CLK=0) ----
Xtgm   d   mi  clkb clk vdd gnd tg        ; D -> mi when clk=0
Xim1   mi  mo  vdd gnd inv
Xim2   mo  mfb vdd gnd inv
Xtgmf  mfb mi  clk clkb vdd gnd tg        ; feedback hold when clk=1
* ---- Slave latch (transparent when CLK=1) ----
Xtgs   mo  si  clk clkb vdd gnd tg        ; mo -> si when clk=1
Xisq   si  q   vdd gnd inv                ; Q = inv(si) = D
Xisfb  q   sfb vdd gnd inv
Xtgsf  sfb si  clkb clk vdd gnd tg        ; feedback hold when clk=0
.ends

*----------------------------------------------------------------------
* Testbench : verify Q captures D on rising clock edge; measure tCQ
*----------------------------------------------------------------------
.include ../models/TSMC_180nm.txt
.include ../subckts/stdcells.sp
.param VDD=1.8
Vdd vdd 0 DC {VDD}

* CLK : 1 GHz (period 1ns), rising edges at 0.5n,1.5n,2.5n,...
Vclk clk 0 PULSE(0 {VDD} 0.5n 50p 50p 0.45n 1n)
* D pattern : changes well away from clock edges so captured value is clear
Vd   d   0 PWL(0 0  0.9n 0  1.0n {VDD}  1.9n {VDD}  2.0n 0  2.9n 0  3.0n {VDD} 4.5n {VDD})

Xdff d clk q vdd 0 dff
* output drives the specified 20L/10L inverter load
Xld  q qb vdd 0 invout
Cl qb 0 5f

.control
tran 2p 5n
* clock-to-Q delay on a rising-data capture (edge at 1.5n, Q should go high)
meas tran tcq_r TRIG v(clk) VAL=0.9 RISE=2 TARG v(q) VAL=0.9 RISE=1
* clock-to-Q on a falling-data capture (edge at 2.5n, Q should go low)
meas tran tcq_f TRIG v(clk) VAL=0.9 RISE=3 TARG v(q) VAL=0.9 FALL=LAST
* sampled Q values right after each relevant edge
meas tran q_at_1p0 FIND v(q) AT=1.0n       $ before 1.5n edge, expect ~0
meas tran q_at_2p0 FIND v(q) AT=2.0n       $ after 1.5n edge captured D=1
meas tran q_at_3p0 FIND v(q) AT=3.0n       $ after 2.5n edge captured D=0
plot v(clk) v(d) v(q)
set hcopydevtype=postscript
set hcopypscolor=1
hardcopy dff_wave.ps v(clk) v(d) v(q)
wrdata dff_wave.dat v(clk) v(d) v(q)
.endc
.end
