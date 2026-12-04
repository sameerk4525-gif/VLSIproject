* tg xor post-layout (magic extraction): same stimulus and load as tb_tgxor.sp

.include models/tsmc180_magic.lib
.include layout/inv.spice
.include layout/tgxor.spice

Vdd vdd 0 1.8
* ab = 00 01 11 10 00 10 11 01 00, one state per ns
Va  a0  0 PWL(0n 0 2n 0 2.02n 1.8 4n 1.8 4.02n 0 5n 0 5.02n 1.8 7n 1.8 7.02n 0)
Vb  b0  0 PWL(0n 0 1n 0 1.02n 1.8 3n 1.8 3.02n 0 6n 0 6.02n 1.8 8n 1.8 8.02n 0)

* complements one inverter after the true inputs
Xa1 a0 ax vdd 0 inv
Xa2 ax a  vdd 0 inv
Xa3 a  an vdd 0 inv
Xb1 b0 bx vdd 0 inv
Xb2 bx b  vdd 0 inv
Xb3 b  bn vdd 0 inv

* extracted pin order is a an out b bn
Xs  a an s b bn vdd 0 tgxor
Xl  s sl vdd 0 inv

.control
  tran 1p 9n
  set curplottitle = "SameerKhan-2025102012-Q1.5-tgxor-post"

  meas tran s00 find v(s) at=0.9n
  meas tran s01 find v(s) at=1.9n
  meas tran s11 find v(s) at=2.9n
  meas tran s10 find v(s) at=3.9n
  if s00 < 0.1 & s01 > 1.7 & s11 < 0.1 & s10 > 1.7
    echo "PASS tgxor truth table, full swing"
  else
    echo "FAIL tgxor truth table"
  end

  meas tran lh_b1 trig v(b) val=0.9 cross=1 td=1n targ v(s) val=0.9 cross=1 td=1n
  meas tran hl_a1 trig v(a) val=0.9 cross=1 td=2n targ v(s) val=0.9 cross=1 td=2n
  meas tran lh_b2 trig v(b) val=0.9 cross=1 td=3n targ v(s) val=0.9 cross=1 td=3n
  meas tran hl_a2 trig v(a) val=0.9 cross=1 td=4n targ v(s) val=0.9 cross=1 td=4n
  meas tran lh_a1 trig v(a) val=0.9 cross=1 td=5n targ v(s) val=0.9 cross=1 td=5n
  meas tran hl_b1 trig v(b) val=0.9 cross=1 td=6n targ v(s) val=0.9 cross=1 td=6n
  meas tran lh_a2 trig v(a) val=0.9 cross=1 td=7n targ v(s) val=0.9 cross=1 td=7n
  meas tran hl_b2 trig v(b) val=0.9 cross=1 td=8n targ v(s) val=0.9 cross=1 td=8n
  compose lh values $&lh_a1 $&lh_a2 $&lh_b1 $&lh_b2
  compose hl values $&hl_a1 $&hl_a2 $&hl_b1 $&hl_b2
  let tplh = vecmax(lh)
  let tphl = vecmax(hl)
  print tplh tphl
  wrdata out/tgxor_post_tran.txt v(a) v(b) v(s)
  * auto plot window when run interactively (ignored in -b)
  plot v(a) v(b) v(s)
.endc

.end
