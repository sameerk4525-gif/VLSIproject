* pseudo-nmos two-level c4: delay, output low level and static power
* worst case P32 = P10 = 1, G = 0, c0 toggling

.include models/tsmc180.lib
.include cells/inv.sp
.include cells/pseudo_c4g.sp

Vdd  vdd  0 1.8
Vdc  vddc 0 1.8
Vone one  0 1.8
Vzer zero 0 0
Vc   c0i  0 PULSE(0 1.8 0.2n 20p 20p 2n 4n)

Xd1 c0i c0x vdd 0 inv
Xd2 c0x c0  vdd 0 inv

Xc  zero one zero one c0 c4 vddc 0 pseudo_c4g
Xl  c4 l vdd 0 inv

.control
  tran 1p 4n
  set curplottitle = "SameerKhan-2025102012-Q1.2-pseudo-nmos-c4"
  meas tran c4_hi find v(c4)    at=2n
  meas tran c4_lo find v(c4)    at=4n
  meas tran vol   find v(xc.x)  at=2n
  if c4_hi > 1.7 & c4_lo < 0.1
    echo "PASS pseudo-nmos c4 follows c0"
  else
    echo "FAIL pseudo-nmos c4"
  end
  meas tran ps_lh trig v(c0) val=0.9 rise=1 targ v(c4) val=0.9 rise=1
  meas tran ps_hl trig v(c0) val=0.9 fall=1 targ v(c4) val=0.9 fall=1
  meas tran i_on  avg i(Vdc) from=1.2n to=2.1n
  meas tran i_off avg i(Vdc) from=3.2n to=4.0n
  let p_on  = -1.8 * i_on
  let p_off = -1.8 * i_off
  print p_on p_off
  * auto plot window when run interactively (ignored in -b)
  plot v(c0) v(c4)
.endc

.end
