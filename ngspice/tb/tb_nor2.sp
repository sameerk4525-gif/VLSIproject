* nor2: exhaustive truth table and delay of every single-input arc (same stimulus as tb_nor2_post.sp)

.include models/tsmc180.lib
.include cells/inv.sp
.include cells/nor2.sp

Vdd vdd 0 1.8
* ab = 00 01 11 10 00 10 11 01 00, one state per ns
Va  a0  0 PWL(0n 0 2n 0 2.02n 1.8 4n 1.8 4.02n 0 5n 0 5.02n 1.8 7n 1.8 7.02n 0)
Vb  b0  0 PWL(0n 0 1n 0 1.02n 1.8 3n 1.8 3.02n 0 6n 0 6.02n 1.8 8n 1.8 8.02n 0)

Xa1 a0 ax vdd 0 inv
Xa2 ax a  vdd 0 inv
Xb1 b0 bx vdd 0 inv
Xb2 bx b  vdd 0 inv

Xg  a b g vdd 0 nor2
Xl  g gl vdd 0 inv

.control
  tran 1p 9n
  set curplottitle = "SameerKhan-2025102012-Q1.3-nor2"

  meas tran s00 find v(g) at=0.9n
  meas tran s01 find v(g) at=1.9n
  meas tran s11 find v(g) at=2.9n
  meas tran s10 find v(g) at=3.9n
  if s00 > 1.7 & s01 < 0.1 & s11 < 0.1 & s10 < 0.1
    echo "PASS nor2 truth table"
  else
    echo "FAIL nor2 truth table"
  end

  meas tran hl_b trig v(b) val=0.9 cross=1 td=1n targ v(g) val=0.9 cross=1 td=1n
  meas tran lh_a trig v(a) val=0.9 cross=1 td=4n targ v(g) val=0.9 cross=1 td=4n
  meas tran hl_a trig v(a) val=0.9 cross=1 td=5n targ v(g) val=0.9 cross=1 td=5n
  meas tran lh_b trig v(b) val=0.9 cross=1 td=8n targ v(g) val=0.9 cross=1 td=8n
  compose lh values $&lh_a $&lh_b
  compose hl values $&hl_a $&hl_b
  let tplh = vecmax(lh)
  let tphl = vecmax(hl)
  print tplh tphl
  wrdata out/nor2_tran.txt v(a) v(b) v(g)
  * auto plot window when run interactively (ignored in -b)
  plot v(a) v(b) v(g)
.endc

.end
