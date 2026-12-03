DFF hold-time characterization
.include ../models/TSMC_180nm.txt
.include ../subckts/stdcells.sp
.param VDD=1.8
.subckt tg in out ng pg vdd gnd
MN in ng out gnd CMOSN W=0.72u L=0.18u
MP in pg out vdd CMOSP W=0.72u L=0.18u
.ends
.subckt dff d clk q vdd gnd
Xclkb clk clkb vdd gnd inv
Xtgm d mi clkb clk vdd gnd tg
Xim1 mi mo vdd gnd inv
Xim2 mo mfb vdd gnd inv
Xtgmf mfb mi clk clkb vdd gnd tg
Xtgs mo si clk clkb vdd gnd tg
Xisq si q vdd gnd inv
Xisfb q sfb vdd gnd inv
Xtgsf sfb si clkb clk vdd gnd tg
.ends
Vdd vdd 0 DC {VDD}
Vclk clk 0 PWL(0 0 1.95n 0 2.0n {VDD} 5n {VDD})
Vd d 0 PWL(0 {VDD} __TDATA__ {VDD} '__TDATA__+0.05n' 0 5n 0)
Xdff d clk q vdd 0 dff
Xld q qb vdd 0 invout
Cl qb 0 5f
.control
tran 1p 4n
meas tran qfin FIND v(q) AT=3.5n
.endc
.end
