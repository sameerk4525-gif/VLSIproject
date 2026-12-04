* d flip-flop: clk-to-q, setup and hold
* first clock edge (1n) captures d = 0, measurements use the edge at 3n

.include models/tsmc180.lib
.include cells/inv.sp
.include cells/dff.sp

Vdd  vdd  0 1.8
Vclk clk0 0 PULSE(0 1.8 1n 20p 20p 1n 2n)
Vd   d0   0 PULSE(0 1.8 1.3n 20p 20p 2.2n 10n)

Xc1 clk0 clkx vdd 0 inv
Xc2 clkx clk  vdd 0 inv
Xd1 d0   dx   vdd 0 inv
Xd2 dx   d    vdd 0 inv

Xff d clk q qn vdd 0 dff
Xlq  q  ql  vdd 0 inv
Xlqn qn qnl vdd 0 inv

.control
  * nominal: d stable long before the edges at 3n (captures 1) and 5n (captures 0)
  tran 1p 6n
  set curplottitle = "SameerKhan-2025102012-Q1.4-dff"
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
  wrdata out/dff_tran.txt v(clk) v(d) v(q) v(qn)
  * auto plot window when run interactively (ignored in -b)
  plot v(clk) v(d) v(q) v(qn)

  * setup sweep: d rises closer and closer to the 3n edge
  echo "off dclk tcq qend" > out/dff_setup.txt
  let const.off = 300p
  while const.off > -60p
    let const.tdd = 3n - const.off
    alter @vd[pulse] = [ 0 1.8 $&const.tdd 20p 20p 3n 10n ]
    tran 1p 4n
    let dclk = -1
    let tcq = -1
    let qend = -1
    meas tran dclk trig v(d)   val=0.9 rise=1 targ v(clk) val=0.9 rise=2
    meas tran tcq  trig v(clk) val=0.9 rise=2 targ v(q)   val=0.9 rise=1
    meas tran qend find v(q) at=3.9n
    echo $&const.off $&dclk $&tcq $&qend >> out/dff_setup.txt
    let const.off = const.off - 10p
  end

  * hold sweep: d high before the 3n edge, falls closer and closer after it
  echo "hoff clkd tcq qend" > out/dff_hold.txt
  let const.hoff = 200p
  while const.hoff > -100p
    let const.pw = 1n + const.hoff
    alter @vd[pulse] = [ 0 1.8 2n 20p 20p $&const.pw 10n ]
    tran 1p 4n
    let clkd = -1
    let tcq = -1
    let qend = -1
    meas tran clkd trig v(clk) val=0.9 rise=2 targ v(d) val=0.9 fall=1
    meas tran tcq  trig v(clk) val=0.9 rise=2 targ v(q) val=0.9 rise=1
    meas tran qend find v(q) at=3.9n
    echo $&const.hoff $&clkd $&tcq $&qend >> out/dff_hold.txt
    let const.hoff = const.hoff - 10p
  end
.endc

.end
