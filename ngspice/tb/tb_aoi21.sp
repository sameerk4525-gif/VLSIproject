* aoi21: exhaustive truth table and delay of every output-changing single-input arc (same stimulus as tb_aoi21_post.sp)

.include models/tsmc180.lib
.include cells/inv.sp
.include cells/aoi21.sp

Vdd vdd 0 1.8
* (a b1 b2) gray code up, gray code down, then 100 110 100; one state per ns
Va  a0  0 PWL(0n 0 4n 0 4.02n 1.8 8n 1.8 8.02n 0 9n 0 9.02n 1.8 13n 1.8 13.02n 0 17n 0 17.02n 1.8)
Vb1 b10 0 PWL(0n 0 2n 0 2.02n 1.8 6n 1.8 6.02n 0 11n 0 11.02n 1.8 15n 1.8 15.02n 0 18n 0 18.02n 1.8 19n 1.8 19.02n 0)
Vb2 b20 0 PWL(0n 0 1n 0 1.02n 1.8 3n 1.8 3.02n 0 5n 0 5.02n 1.8 7n 1.8 7.02n 0 10n 0 10.02n 1.8 12n 1.8 12.02n 0 14n 0 14.02n 1.8 16n 1.8 16.02n 0)

Xa1 a0  ax  vdd 0 inv
Xa2 ax  a   vdd 0 inv
Xc1 b10 b1x vdd 0 inv
Xc2 b1x b1  vdd 0 inv
Xd1 b20 b2x vdd 0 inv
Xd2 b2x b2  vdd 0 inv

Xg  a b1 b2 y vdd 0 aoi21
Xl  y yl vdd 0 inv

.control
  tran 1p 20n
  set curplottitle = "SameerKhan-2025102012-Q1.3-aoi21"

  meas tran s000 find v(y) at=0.9n
  meas tran s001 find v(y) at=1.9n
  meas tran s011 find v(y) at=2.9n
  meas tran s010 find v(y) at=3.9n
  meas tran s110 find v(y) at=4.9n
  meas tran s111 find v(y) at=5.9n
  meas tran s101 find v(y) at=6.9n
  meas tran s100 find v(y) at=7.9n
  if s000 > 1.7 & s001 > 1.7 & s011 < 0.1 & s010 > 1.7 & s110 < 0.1 & s111 < 0.1 & s101 < 0.1 & s100 < 0.1
    echo "PASS aoi21 truth table"
  else
    echo "FAIL aoi21 truth table"
  end

  meas tran hl_b1 trig v(b1) val=0.9 cross=1 td=2n  targ v(y) val=0.9 cross=1 td=2n
  meas tran lh_b2 trig v(b2) val=0.9 cross=1 td=3n  targ v(y) val=0.9 cross=1 td=3n
  meas tran hl_a1 trig v(a)  val=0.9 cross=1 td=4n  targ v(y) val=0.9 cross=1 td=4n
  meas tran lh_a1 trig v(a)  val=0.9 cross=1 td=8n  targ v(y) val=0.9 cross=1 td=8n
  meas tran hl_a2 trig v(a)  val=0.9 cross=1 td=9n  targ v(y) val=0.9 cross=1 td=9n
  meas tran lh_a2 trig v(a)  val=0.9 cross=1 td=13n targ v(y) val=0.9 cross=1 td=13n
  meas tran hl_b2 trig v(b2) val=0.9 cross=1 td=14n targ v(y) val=0.9 cross=1 td=14n
  meas tran lh_b1 trig v(b1) val=0.9 cross=1 td=15n targ v(y) val=0.9 cross=1 td=15n
  compose lh values $&lh_a1 $&lh_a2 $&lh_b1 $&lh_b2
  compose hl values $&hl_a1 $&hl_a2 $&hl_b1 $&hl_b2
  let tplh = vecmax(lh)
  let tphl = vecmax(hl)
  print tplh tphl
  wrdata out/aoi21_tran.txt v(a) v(b1) v(b2) v(y)
  * auto plot window when run interactively (ignored in -b)
  plot v(a) v(b1) v(b2) v(y)
.endc

.end
