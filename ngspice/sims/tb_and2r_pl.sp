* tb_and2r_pl.sp : post-layout functional check of the routed AND2 (and2r).
* Magic extraction names devices pfet/nfet; map them to the TSMC CMOSP/CMOSN
* models with a sed copy, or include a CMOS-named extraction. y = a AND b.
.include ../models/TSMC_180nm.txt
.include ../../magic/and2r_pl.spice
Vdd vdd 0 1.8
Va a 0 PULSE(0 1.8 0 50p 50p 5n 10n)
Vb b 0 PULSE(0 1.8 0 50p 50p 10n 20n)
Xand a b y vdd 0 and2r
Cl y 0 5f
.control
tran 10p 20n
meas tran y_ab11 FIND v(y) AT=4n
meas tran y_ab01 FIND v(y) AT=9n
meas tran y_ab10 FIND v(y) AT=14n
meas tran y_ab00 FIND v(y) AT=19n
.endc
.end
