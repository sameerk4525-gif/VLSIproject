* two-level domino c4 post-layout (magic extraction): same stimulus as tb_domino_c4g.sp

.include models/tsmc180_magic.lib
.include layout/inv.spice
.include layout/domino_c4g.spice

Vdd  vdd  0 1.8
Vone one  0 1.8
Vzer zero 0 0
Vclk clk0 0 PULSE(0 1.8 0 20p 20p 1n 2n)
Vc   c0i  0 PULSE(0 1.8 0.3n 20p 20p 2n 4n)
Vcb  c0ib 0 PULSE(1.8 0 0.3n 20p 20p 2n 4n)

* phi driver is 2x, drawn as two unit inverters in parallel
Xk1  clk0 clkx vdd 0 inv
Xk2  clkx clky vdd 0 inv
Xk3a clky phi  vdd 0 inv
Xk3b clky phi  vdd 0 inv
Xd1 c0ib c0  vdd 0 inv
Xd2 c0i  c0n vdd 0 inv

Xc  zero one zero one c0  phi c4  vdd 0 domino_c4g
Xcn zero one zero one c0n phi c4n vdd 0 domino_c4g
Xl1 c4  l1 vdd 0 inv
Xl2 c4n l2 vdd 0 inv

.control
  tran 1p 4n
  set curplottitle = "SameerKhan-2025102012-Q1.5-domino-post"

  meas tran c4_e1  find v(c4)  at=1.9n
  meas tran c4n_e1 find v(c4n) at=1.9n
  meas tran c4_p   find v(c4)  at=2.9n
  meas tran c4n_p  find v(c4n) at=2.9n
  meas tran c4_e2  find v(c4)  at=3.9n
  meas tran c4n_e2 find v(c4n) at=3.9n

  if c4_e1 > 1.7 & c4n_e1 < 0.1 & c4_p < 0.1 & c4n_p < 0.1 & c4_e2 < 0.1 & c4n_e2 > 1.7
    echo "PASS domino c4 post-layout"
  else
    echo "FAIL domino c4 post-layout"
  end

  meas tran dom_c4  trig v(phi) val=0.9 rise=1 targ v(c4)  val=0.9 rise=1
  meas tran dom_c4n trig v(phi) val=0.9 rise=2 targ v(c4n) val=0.9 rise=1
  meas tran pre_c4  trig v(phi) val=0.9 fall=1 td=1.5n targ v(c4)  val=0.9 fall=1 td=1.5n
  wrdata out/domino_c4g_post_tran.txt v(phi) v(c0) v(c4) v(c4n)
  * auto plot window when run interactively (ignored in -b)
  plot v(phi) v(c0) v(c4) v(c4n)
.endc

.end
