* mixed logic: cpl xor/xnor (p, pn) and tg xor (sum), truth tables and delay

.include models/tsmc180.lib
.include cells/inv.sp
.include cells/cplxor.sp
.include cells/tgxor.sp

Vdd vdd 0 1.8
Va  a0  0 PULSE(0 1.8 0 20p 20p 2n 4n)
Vb  b0  0 PULSE(0 1.8 0 20p 20p 4n 8n)

* complements one inverter after the true inputs, like q and qn of the flip-flop
Xa1 a0 ax vdd 0 inv
Xa2 ax a  vdd 0 inv
Xa3 a  an vdd 0 inv
Xb1 b0 bx vdd 0 inv
Xb2 bx b  vdd 0 inv
Xb3 b  bn vdd 0 inv

Xp  a an b bn p pn vdd 0 cplxor
Xs  a an b bn s    vdd 0 tgxor
Xlp p  pl  vdd 0 inv
Xln pn pnl vdd 0 inv
Xls s  sl  vdd 0 inv

.control
  tran 1p 9n
  set curplottitle = "SameerKhan-2025102012-Q1.3-cpl-tg-xor"

  meas tran p11 find v(p)  at=1n
  meas tran p01 find v(p)  at=3n
  meas tran p10 find v(p)  at=5n
  meas tran p00 find v(p)  at=7n
  meas tran n11 find v(pn) at=1n
  meas tran n01 find v(pn) at=3n
  meas tran n10 find v(pn) at=5n
  meas tran n00 find v(pn) at=7n
  meas tran s11 find v(s)  at=1n
  meas tran s01 find v(s)  at=3n
  meas tran s10 find v(s)  at=5n
  meas tran s00 find v(s)  at=7n

  if p11 < 0.1 & p01 > 1.7 & p10 > 1.7 & p00 < 0.1 & n11 > 1.7 & n01 < 0.1 & n10 < 0.1 & n00 > 1.7
    echo "PASS cpl xor/xnor truth table, full swing"
  else
    echo "FAIL cpl xor/xnor"
  end
  if s11 < 0.1 & s01 > 1.7 & s10 > 1.7 & s00 < 0.1
    echo "PASS tg xor truth table, full swing"
  else
    echo "FAIL tg xor"
  end

  meas tran cpl_lh trig v(a) val=0.9 fall=1 td=1n targ v(p) val=0.9 rise=1 td=1n
  meas tran cpl_hl trig v(a) val=0.9 fall=2 td=1n targ v(p) val=0.9 fall=1 td=1n
  meas tran tg_lh  trig v(a) val=0.9 fall=1 td=1n targ v(s) val=0.9 rise=1 td=1n
  meas tran tg_hl  trig v(a) val=0.9 fall=2 td=1n targ v(s) val=0.9 fall=1 td=1n
  wrdata out/mix_xor_tran.txt v(a) v(b) v(p) v(pn) v(s)
  * auto plot window when run interactively (ignored in -b)
  plot v(a) v(b) v(p) v(pn) v(s)
.endc

.end
