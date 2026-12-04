* c4 carry: flat single-gate vs two-level group look-ahead
* worst case p = 1111, g = 0000, c0 toggling

.include models/tsmc180.lib
.include cells/inv.sp
.include cells/nand2.sp
.include cells/aoi21.sp
.include cells/aoi_c4.sp
.include cells/oai_c4.sp

Vdd  vdd  0 1.8
Vone one  0 1.8
Vzer zero 0 0
Vc   c0i  0 PULSE(0 1.8 200p 20p 20p 1n 2n)
Vcb  c0ib 0 PULSE(1.8 0 200p 20p 20p 1n 2n)

* c0 and its complement, each one inverter from the source (like Q and Qb of a flip-flop)
Xdc  c0ib c0  vdd 0 inv
Xdcn c0i  c0n vdd 0 inv

* flat: one AOI gate then an inverter
Xf   zero one zero one zero one zero one c0 c4n_f vdd 0 aoi_c4
Xfi  c4n_f c4_f vdd 0 inv
Xfl  c4_f  lf   vdd 0 inv

* two-level: group signals then one OAI gate
Xg32 zero one zero g32n vdd 0 aoi21
Xp32 one  one  p32n     vdd 0 nand2
Xg10 zero one zero g10n vdd 0 aoi21
Xp10 one  one  p10n     vdd 0 nand2
Xt   g32n p32n g10n p10n c0n c4_t vdd 0 oai_c4
Xtl  c4_t  lt   vdd 0 inv

.control
  tran 1p 4n
  set curplottitle = "SameerKhan-2025102012-Q1.2-c4-flat-vs-two-level"

  meas tran f_hi find v(c4_f) at=1n
  meas tran f_lo find v(c4_f) at=2n
  meas tran t_hi find v(c4_t) at=1n
  meas tran t_lo find v(c4_t) at=2n
  if f_hi > 1.7 & f_lo < 0.1
    echo "PASS flat c4 follows c0"
  else
    echo "FAIL flat c4"
  end
  if t_hi > 1.7 & t_lo < 0.1
    echo "PASS two-level c4 follows c0"
  else
    echo "FAIL two-level c4"
  end

  meas tran flat_lh trig v(c0i) val=0.9 rise=1 targ v(c4_f) val=0.9 rise=1
  meas tran flat_hl trig v(c0i) val=0.9 fall=1 targ v(c4_f) val=0.9 fall=1
  meas tran two_lh  trig v(c0i) val=0.9 rise=1 targ v(c4_t) val=0.9 rise=1
  meas tran two_hl  trig v(c0i) val=0.9 fall=1 targ v(c4_t) val=0.9 fall=1
  wrdata out/c4_tran.txt v(c0i) v(c4_f) v(c4_t)
  * auto plot window when run interactively (ignored in -b)
  plot v(c0i) v(c4_f) v(c4_t)
.endc

.end
