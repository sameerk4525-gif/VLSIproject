* inverter post-layout (magic extraction): VTC and propagation delay

.include models/tsmc180_magic.lib
.include layout/inv.spice

Vdd  vdd 0 1.8
Vin  in  0 PULSE(0 1.8 100p 20p 20p 1n 2n)

* X0 shapes the input edge, X2 is the 20L/10L load
X0  in   a    vdd 0 inv
X1  a    out  vdd 0 inv
X2  out  load vdd 0 inv

.control
  dc Vin 0 1.8 0.001
  set curplottitle = "SameerKhan-2025102012-Q1.5-inverter-postlayout-VTC"
  meas dc vm  when v(a) = v(out)
  meas dc voh find v(out) at=1.79
  meas dc vol find v(out) at=0
  wrdata out/inv_post_vtc.txt v(a) v(out)
  * auto plot window when run interactively (ignored in -b)
  plot v(a) v(out)

  if vm > 0.6 & vm < 1.2
    echo "PASS VM"
  else
    echo "FAIL VM"
  end
  if voh > 1.75 & vol < 0.05
    echo "PASS swing"
  else
    echo "FAIL swing"
  end

  tran 1p 4n
  set curplottitle = "SameerKhan-2025102012-Q1.5-inverter-postlayout-transient"
  meas tran tphl  trig v(a) val=0.9 rise=1 targ v(out) val=0.9 fall=1
  meas tran tplh  trig v(a) val=0.9 fall=1 targ v(out) val=0.9 rise=1
  meas tran tfall trig v(out) val=1.62 fall=1 targ v(out) val=0.18 fall=1
  meas tran trise trig v(out) val=0.18 rise=1 targ v(out) val=1.62 rise=1
  let tp = (tphl + tplh) / 2
  print tp
  wrdata out/inv_post_tran.txt v(a) v(out)
  * auto plot window when run interactively (ignored in -b)
  plot v(a) v(out)

  if tphl > 0 & tphl < 100e-12 & tplh > 0 & tplh < 100e-12
    echo "PASS delay"
  else
    echo "FAIL delay"
  end
.endc

.end
