DFF setup-time characterization (D rises at TDATA, CLK edge fixed at 2.0n)
.include ../models/TSMC_180nm.txt
.include ../subckts/stdcells.sp
.param VDD=1.8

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
* single rising clock edge at 2.0 ns
Vclk clk 0 PWL(0 0  1.95n 0  2.0n {VDD}  5n {VDD})
* D rises 0->1 at t = TDATA (substituted by the sweep script)
Vd   d   0 PWL(0 0  __TDATA__ 0  '__TDATA__+0.05n' {VDD}  5n {VDD})
Xdff d clk q vdd 0 dff
Xld  q qb vdd 0 invout
Cl qb 0 5f
.control
tran 1p 4n
meas tran qfin FIND v(q) AT=3.5n
meas tran tcq  TRIG v(clk) VAL=0.9 RISE=1 TARG v(q) VAL=0.9 RISE=1
.endc
.end
