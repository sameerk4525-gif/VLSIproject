* xor2 (p = a xor b) and nor2 (g = a and b from the complements): truth table and delay

.include models/tsmc180.lib
.include cells/inv.sp
.include cells/xor2.sp
.include cells/nor2.sp

Vdd vdd 0 1.8
Va  a0  0 PULSE(0 1.8 0 20p 20p 2n 4n)
Vb  b0  0 PULSE(0 1.8 0 20p 20p 4n 8n)

* complements are one inverter after the true inputs, like q and qn of the flip-flop
Xa1 a0 ax vdd 0 inv
Xa2 ax a  vdd 0 inv
Xa3 a  an vdd 0 inv
Xb1 b0 bx vdd 0 inv
Xb2 bx b  vdd 0 inv
Xb3 b  bn vdd 0 inv

Xp  a an b bn p vdd 0 xor2
Xg  an bn g     vdd 0 nor2
Xlp p pl vdd 0 inv
Xlg g gl vdd 0 inv

.control
  tran 1p 9n
  set curplottitle = "SameerKhan-2025102012-Q1.3-xor-nor"

  meas tran p11 find v(p) at=1n
  meas tran p01 find v(p) at=3n
  meas tran p10 find v(p) at=5n
  meas tran p00 find v(p) at=7n
  meas tran g11 find v(g) at=1n
  meas tran g01 find v(g) at=3n
  meas tran g10 find v(g) at=5n
  meas tran g00 find v(g) at=7n

  if p11 < 0.1 & p01 > 1.7 & p10 > 1.7 & p00 < 0.1
    echo "PASS xor2 truth table"
  else
    echo "FAIL xor2 truth table"
  end
  if g11 > 1.7 & g01 < 0.1 & g10 < 0.1 & g00 < 0.1
    echo "PASS nor2 truth table"
  else
    echo "FAIL nor2 truth table"
  end

  meas tran tplh_p trig v(a) val=0.9 fall=1 td=1n targ v(p) val=0.9 rise=1 td=1n
  meas tran tphl_p trig v(a) val=0.9 fall=2 td=1n targ v(p) val=0.9 fall=1 td=1n
  meas tran tphl_g trig v(an) val=0.9 rise=1 td=1n targ v(g) val=0.9 fall=1 td=1n
  meas tran tplh_g trig v(bn) val=0.9 fall=1 td=1n targ v(g) val=0.9 rise=1 td=1n
  wrdata out/gates_tran.txt v(a) v(b) v(p) v(g)
  * auto plot window when run interactively (ignored in -b)
  plot v(a) v(b) v(p) v(g)
.endc

.end
