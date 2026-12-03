DFF setup-time characterization (D rises; CLK rising edge fixed at 2.0n)
* Self-contained native sweep: D-rise time (tdd) is swept toward the clock
* edge inside the .control block (alter on the PWL source), replacing the old
* external substitution driver. The setup time is the smallest CLK-D spacing
* at which q still captures a 1 (qfin high); results -> ../plots/dff_setup.dat
.include ../models/TSMC_180nm.txt
.include ../subckts/stdcells.sp
.param VDD=1.8
.csparam vddc={VDD}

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
* D rises 0->1 at t = tdd (swept in .control)
Vd   d   0 PWL(0 0  1.0n 0  1.05n {VDD}  5n {VDD})
Xdff d clk q vdd 0 dff
Xld  q qb vdd 0 invout
Cl qb 0 5f

.control
* sweep the D rising edge from 300 ps before the clock edge up to 60 ps after
echo "# setup_margin(ps)  tdd(ns)  qfin(V)" > ../plots/dff_setup.dat
let off = 300p
while off > -61p
  let tdd  = 2.0n - off
  let tdd2 = tdd + 0.05n
  alter @Vd[pwl] = [ 0 0  $&tdd 0  $&tdd2 $&vddc  5n $&vddc ]
  tran 1p 4n
  meas tran qfin FIND v(q) AT=3.5n
  let offp = off*1e12
  echo "$&offp  $&tdd  $&qfin" >> ../plots/dff_setup.dat
  destroy all
  let off = off - 20p
end
echo "--- setup sweep done: ../plots/dff_setup.dat (setup time = smallest margin with qfin ~ VDD) ---"
.endc
.end
