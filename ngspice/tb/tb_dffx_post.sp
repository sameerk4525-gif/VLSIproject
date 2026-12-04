* buffered d flip-flop (dffx, x = 2) post-layout (magic extraction): clk-to-q

.include models/tsmc180_magic.lib
.include layout/inv.spice
.include layout/dffx.spice

Vdd  vdd  0 1.8
Vclk clk0 0 PULSE(0 1.8 1n 20p 20p 1n 2n)
Vd   d0   0 PULSE(0 1.8 1.3n 20p 20p 2.2n 10n)

Xc1 clk0 clkx vdd 0 inv
Xc2 clkx clk  vdd 0 inv
Xd1 d0   dx   vdd 0 inv
Xd2 dx   d    vdd 0 inv

Xff d clk q qn vdd 0 dffx
Xlq  q  ql  vdd 0 inv
Xlqn qn qnl vdd 0 inv

.control
  tran 1p 6n
  set curplottitle = "SameerKhan-2025102012-Q1.5-dffx-post"
  meas tran q0 find v(q) at=2.9n
  meas tran q1 find v(q) at=4n
  meas tran q2 find v(q) at=5.9n
  meas tran tcq_lh  trig v(clk) val=0.9 rise=1 td=2n targ v(q)  val=0.9 rise=1 td=2n
  meas tran tcqn_hl trig v(clk) val=0.9 rise=1 td=2n targ v(qn) val=0.9 fall=1 td=2n
  meas tran tcq_hl  trig v(clk) val=0.9 rise=1 td=4n targ v(q)  val=0.9 fall=1 td=4n
  meas tran tcqn_lh trig v(clk) val=0.9 rise=1 td=4n targ v(qn) val=0.9 rise=1 td=4n
  if q0 < 0.1 & q1 > 1.7 & q2 < 0.1
    echo "PASS q follows d at the rising edge"
  else
    echo "FAIL q"
  end
  wrdata out/dffx_post_tran.txt v(clk) v(d) v(q) v(qn)
  * auto plot window when run interactively (ignored in -b)
  plot v(clk) v(d) v(q) v(qn)
.endc

.end
