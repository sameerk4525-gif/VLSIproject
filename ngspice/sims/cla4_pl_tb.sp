Sameer-2025102012-PartI-CLA4-criticalpath
*======================================================================
.include ../models/TSMC_180nm.txt
.include ../subckts/stdcells_pl.sp
.include ../subckts/cla4_core.sp

.param VDD=1.8
Vdd vdd 0 DC {VDD}

* ---- Inputs : A = 1111, B = 0000 (worst-case carry-ripple vector) ----
Va0 a0 0 DC {VDD}
Va1 a1 0 DC {VDD}
Va2 a2 0 DC {VDD}
Va3 a3 0 DC {VDD}
Vb0 b0 0 DC 0
Vb1 b1 0 DC 0
Vb2 b2 0 DC 0
Vb3 b3 0 DC 0

* C0 toggles 0->1 at 4ns and 1->0 at 12ns
Vcin cin 0 PULSE(0 {VDD} 4n 50p 50p 8n 16n)

* ---- DUT ----
Xcla a0 a1 a2 a3 b0 b1 b2 b3 cin s0 s1 s2 s3 cout vdd 0 cla4

* ---- Each sum bit drives the required 20L/10L output inverter ----
Xo0 s0 so0 vdd 0 invout
Xo1 s1 so1 vdd 0 invout
Xo2 s2 so2 vdd 0 invout
Xo3 s3 so3 vdd 0 invout
* small wire/fanout cap on inverter outputs
Co0 so0 0 5f
Co1 so1 0 5f
Co2 so2 0 5f
Co3 so3 0 5f

.control
* NOTE: 'set curplottitle=...' crashes this ngspice build in -b batch mode.
* When plotting interactively (ngspice cla4_tb.sp, then run), issue:
*   set curplottitle = Sameer-2025102012-PartI-CLA4-criticalpath
* before the plot command so the title prints on top of the figure.
tran 2p 20n
* --- propagation delays from C0 rising to each output (1111 -> 0000) ---
* cin RISING @4n : S fall (tpHL), cout rise (tpLH)
meas tran tpHL_s0  TRIG v(cin) VAL=0.9 RISE=1 TARG v(s0)   VAL=0.9 FALL=1
meas tran tpHL_s1  TRIG v(cin) VAL=0.9 RISE=1 TARG v(s1)   VAL=0.9 FALL=1
meas tran tpHL_s2  TRIG v(cin) VAL=0.9 RISE=1 TARG v(s2)   VAL=0.9 FALL=1
meas tran tpHL_s3  TRIG v(cin) VAL=0.9 RISE=1 TARG v(s3)   VAL=0.9 FALL=1
meas tran tpLH_c4  TRIG v(cin) VAL=0.9 RISE=1 TARG v(cout) VAL=0.9 RISE=1
* cin FALLING @12n : S rise (tpLH), cout fall (tpHL)
meas tran tpLH_s0  TRIG v(cin) VAL=0.9 FALL=1 TARG v(s0)   VAL=0.9 RISE=1
meas tran tpLH_s1  TRIG v(cin) VAL=0.9 FALL=1 TARG v(s1)   VAL=0.9 RISE=1
meas tran tpLH_s2  TRIG v(cin) VAL=0.9 FALL=1 TARG v(s2)   VAL=0.9 RISE=1
meas tran tpLH_s3  TRIG v(cin) VAL=0.9 FALL=1 TARG v(s3)   VAL=0.9 RISE=1
meas tran tpHL_c4  TRIG v(cin) VAL=0.9 FALL=1 TARG v(cout) VAL=0.9 FALL=1
* --- check steady-state logic levels before and after the toggle ---
meas tran s3_before FIND v(s3)   AT=3.5n
meas tran c4_before FIND v(cout) AT=3.5n
meas tran s3_after  FIND v(s3)   AT=11.5n
meas tran c4_after  FIND v(cout) AT=11.5n
plot v(cin) v(s3) v(cout)
set hcopydevtype=postscript
set hcopypscolor=1
hardcopy cla4_criticalpath_pl.ps v(cin) v(s3) v(cout)
wrdata cla4_tb.dat v(cin) v(s0) v(s1) v(s2) v(s3) v(cout)
.endc
.end
