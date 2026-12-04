* d flip-flop post-layout single timing point, d pulse set by the sweep script
* TDD = D-edge time relative to clk, PW = D pulse width. Defaults let this
* deck run standalone; a sweep overrides them (edit here or use .step).
.param TDD=0.9n
.param PW=1n

.include models/tsmc180_magic.lib
.include layout/inv.spice
.include layout/dff.spice

Vdd  vdd  0 1.8
Vclk clk0 0 PULSE(0 1.8 1n 20p 20p 1n 2n)
Vd   d0   0 PULSE(0 1.8 {TDD} 20p 20p {PW} 10n)

Xc1 clk0 clkx vdd 0 inv
Xc2 clkx clk  vdd 0 inv
Xd1 d0   dx   vdd 0 inv
Xd2 dx   d    vdd 0 inv

Xff d clk q qn vdd 0 dff
Xlq  q  ql  vdd 0 inv
Xlqn qn qnl vdd 0 inv

.control
tran 1p 4n
meas tran drise trig v(d)   val=0.9 rise=1 targ v(clk) val=0.9 rise=2
meas tran dfall trig v(clk) val=0.9 rise=2 targ v(d)   val=0.9 fall=1
meas tran tcq   trig v(clk) val=0.9 rise=2 targ v(q)   val=0.9 rise=1
meas tran qend  find v(q) at=3.9n
* auto plot window when run interactively (ignored in -b)
plot v(clk) v(d) v(q) v(qn)
.endc

.end
