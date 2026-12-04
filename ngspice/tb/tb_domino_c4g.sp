* two-level domino c4 (dual rail): group signals static, c0 edge through one domino gate
* worst case P32 = P10 = 1, G = K = 0, c0 = 1 (cycle 1) then c0 = 0 (cycle 2)
* domino clock phi = not clk: precharge while clk is high, evaluate while clk is low

.include models/tsmc180.lib
.include cells/inv.sp
.include cells/domino_c4g.sp

Vdd  vdd  0 1.8
Vone one  0 1.8
Vzer zero 0 0
Vclk clk0 0 PULSE(0 1.8 0 20p 20p 1n 2n)
Vc   c0i  0 PULSE(0 1.8 0.3n 20p 20p 2n 4n)
Vcb  c0ib 0 PULSE(1.8 0 0.3n 20p 20p 2n 4n)

Xk1 clk0 clkx vdd 0 inv
Xk2 clkx clky vdd 0 inv
Xk3 clky phi  vdd 0 inv wn=1.8u wp=3.6u
Xd1 c0ib c0  vdd 0 inv
Xd2 c0i  c0n vdd 0 inv

* c4 rail: G = 0, c0 ; c4n rail: K = 0, c0n
Xc  zero one zero one c0  phi c4  vdd 0 domino_c4g
Xcn zero one zero one c0n phi c4n vdd 0 domino_c4g
Xl1 c4  l1 vdd 0 inv
Xl2 c4n l2 vdd 0 inv

.control
  tran 1p 4n
  set curplottitle = "SameerKhan-2025102012-Q1.2-domino-c4-two-level"

  * cycle 1: evaluate 1n..2n with c0 = 1  -> c4 = 1, c4n stays 0
  meas tran c4_e1  find v(c4)  at=1.9n
  meas tran c4n_e1 find v(c4n) at=1.9n
  * precharge 2n..3n -> both outputs back to 0
  meas tran c4_p   find v(c4)  at=2.9n
  meas tran c4n_p  find v(c4n) at=2.9n
  * cycle 2: evaluate 3n..4n with c0 = 0 -> c4 stays 0, c4n = 1
  meas tran c4_e2  find v(c4)  at=3.9n
  meas tran c4n_e2 find v(c4n) at=3.9n

  if c4_e1 > 1.7 & c4n_e1 < 0.1 & c4_p < 0.1 & c4n_p < 0.1 & c4_e2 < 0.1 & c4n_e2 > 1.7
    echo "PASS two-level dual-rail domino c4: evaluates, precharges, no false discharge"
  else
    echo "FAIL two-level dual-rail domino c4"
  end

  meas tran dom_c4  trig v(phi) val=0.9 rise=1 targ v(c4)  val=0.9 rise=1
  meas tran dom_c4n trig v(phi) val=0.9 rise=2 targ v(c4n) val=0.9 rise=1
  meas tran pre_c4  trig v(phi) val=0.9 fall=1 td=1.5n targ v(c4)  val=0.9 fall=1 td=1.5n
  wrdata out/domino_c4g_tran.txt v(phi) v(c0) v(c4) v(c4n)
  * auto plot window when run interactively (ignored in -b)
  plot v(phi) v(c0) v(c4) v(c4n)
.endc

.end
