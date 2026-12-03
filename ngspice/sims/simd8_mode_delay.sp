Sameer-2025102012-PartII-SIMD8-mode-delays
*======================================================================
* simd8_mode_delay.sp : worst-case t_pd in BOTH SIMD modes (Part-II.3).
* Own critical-path context on the LOW nibble: b[3:0]=0, a3a2a1=111,
* cin0=1, toggle a0 (sensitises the full P/G+carry+sum chain). Upper
* nibble set to propagate (a[7:4]=1111,b[7:4]=0 -> p=1).
*   mode 0 (8-bit): a0 -> cout0 -> cin1 -> ripples through upper -> S7
*                   => worst path is a0 -> S7 (whole 8-bit datapath).
*   mode 1 (dual) : cin1 gated to 0, upper nibble static; a0 drives only
*                   the low nibble => worst path is a0 -> S3 (4-bit).
* Each measured output drives the 20L/10L inverter + 5fF.
* default = schematic stdcells.sp; use stdcells_pl.sp for the post-layout sweep.
*======================================================================
.include ../models/TSMC_180nm.txt
.include ../subckts/stdcells.sp   ;; schematic; swap to stdcells_pl.sp for post-layout
.include ../subckts/cla4_core.sp
.include ../subckts/simd8_core.sp
.param VDD=1.8
Vdd vdd 0 DC {VDD}
Vm0 mode0 0 DC 0
Vm1 mode1 0 DC {VDD}

* low nibble own-vector context
Va1 a1 0 {VDD}
Va2 a2 0 {VDD}
Va3 a3 0 {VDD}
Vb0 b0 0 0
Vb1 b1 0 0
Vb2 b2 0 0
Vb3 b3 0 0
Vci cin0 0 {VDD}
* upper nibble: propagate (a=1111,b=0)
Va4 a4 0 {VDD}
Va5 a5 0 {VDD}
Va6 a6 0 {VDD}
Va7 a7 0 {VDD}
Vb4 b4 0 0
Vb5 b5 0 0
Vb6 b6 0 0
Vb7 b7 0 0
* the toggling input a0
Va0 a0 0 PULSE(0 {VDD} 4n 50p 50p 8n 16n)

Xm0 a0 a1 a2 a3 a4 a5 a6 a7 b0 b1 b2 b3 b4 b5 b6 b7 cin0 mode0
+   m0s0 m0s1 m0s2 m0s3 m0s4 m0s5 m0s6 m0s7 m0cl m0ch vdd 0 simd8
Xm1 a0 a1 a2 a3 a4 a5 a6 a7 b0 b1 b2 b3 b4 b5 b6 b7 cin0 mode1
+   m1s0 m1s1 m1s2 m1s3 m1s4 m1s5 m1s6 m1s7 m1cl m1ch vdd 0 simd8

Xo0 m0s7 o0 vdd 0 invout
Xo1 m1s3 o1 vdd 0 invout
Co0 o0 0 5f
Co1 o1 0 5f

.control
tran 2p 20n
* mode 0 : a0 -> S7 (8-bit), both edges
meas tran m0_tpHL TRIG v(a0) VAL=0.9 RISE=1 TARG v(m0s7) VAL=0.9 FALL=1
meas tran m0_tpLH TRIG v(a0) VAL=0.9 FALL=1 TARG v(m0s7) VAL=0.9 RISE=1
* mode 1 : a0 -> S3 (low nibble, 4-bit), both edges
meas tran m1_tpHL TRIG v(a0) VAL=0.9 RISE=1 TARG v(m1s3) VAL=0.9 FALL=1
meas tran m1_tpLH TRIG v(a0) VAL=0.9 FALL=1 TARG v(m1s3) VAL=0.9 RISE=1
.endc
.end
