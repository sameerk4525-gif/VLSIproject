DFF hold-time characterization (D falls after CLK; CLK rising edge fixed at 2.0n)
* Self-contained native sweep: the D falling edge (tdd) is swept across the
* clock edge inside the .control block (alter on the PWL source), replacing the
* old external substitution driver. The hold time is the smallest (tdd - 2.0n)
* at which the captured 1 is still held (qfin high); -> ../plots/dff_hold.dat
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
* D high through the edge, falls 1->0 at t = tdd (swept in .control)
Vd   d   0 PWL(0 {VDD}  2.3n {VDD}  2.35n 0  5n 0)
Xdff d clk q vdd 0 dff
Xld  q qb vdd 0 invout
Cl qb 0 5f

.control
* sweep the D falling edge from 300 ps after the clock edge back to 60 ps before
echo "# hold_margin(ps)  tdd(ns)  qfin(V)" > ../plots/dff_hold.dat
let off = 300p
while off > -61p
  let tdd  = 2.0n + off
  let tdd2 = tdd + 0.05n
  alter @Vd[pwl] = [ 0 $&vddc  $&tdd $&vddc  $&tdd2 0  5n 0 ]
  tran 1p 4n
  meas tran qfin FIND v(q) AT=3.5n
  let offp = off*1e12
  echo "$&offp  $&tdd  $&qfin" >> ../plots/dff_hold.dat
  destroy all
  let off = off - 20p
end
echo "--- hold sweep done: ../plots/dff_hold.dat (hold time = smallest margin with qfin ~ VDD) ---"
.endc
.end
