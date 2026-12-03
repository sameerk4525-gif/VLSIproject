Sameer-2025102012-PartI-CLA4-criticalpath-own-vector
*======================================================================
* cla4_critpath.sp : TRUE input-to-output critical-path delay (Part-I.9)
*
* Own critical-path vector (NOT the problem-hint c0-toggle example).
* Rationale (derived from this implementation's gate netlist):
*   The longest sensitisable combinational path starts at the LSB
*   primary input a0, passes through the propagate XOR (p0 = a0 XOR b0),
*   fans into the WIDEST carry product terms, and ends at an output.
*   Holding B=0000, a1=a2=a3=1, cin=1 makes  p1=p2=p3=1, g0..g3=0, so
*   every carry is a pure function of p0:
*       cout = p3.p2.p1.p0.cin  (NAND5 -> NAND5)    <- widest gates
*       s3   = p3 XOR c3, c3 = p2.p1.p0.cin (NAND4->NAND4) -> XOR
*   Toggling a0 therefore exercises  a0 -> p0(XOR2) -> carry(NANDk) ->
*   output, i.e. the full P/G + carry + sum chain the c0-only vector
*   bypasses. This yields the real, larger t_pd,max.
*
*   a0=0 : A=1110,B=0,cin=1 -> 15 -> S=1111, cout=0
*   a0=1 : A=1111,B=0,cin=1 -> 16 -> S=0000, cout=1
*======================================================================
.include ../models/TSMC_180nm.txt
.include ../subckts/stdcells_pl.sp
.include ../subckts/cla4_core.sp

.param VDD=1.8
Vdd vdd 0 DC {VDD}

* ---- Sensitising context: B=0000, a3..a1=1, cin=1 ----
Vb0 b0 0 DC 0
Vb1 b1 0 DC 0
Vb2 b2 0 DC 0
Vb3 b3 0 DC 0
Va1 a1 0 DC {VDD}
Va2 a2 0 DC {VDD}
Va3 a3 0 DC {VDD}
Vcin cin 0 DC {VDD}

* ---- The ONE toggling primary input: a0 (the critical net) ----
Va0 a0 0 PULSE(0 {VDD} 4n 50p 50p 8n 16n)

* ---- DUT ----
Xcla a0 a1 a2 a3 b0 b1 b2 b3 cin s0 s1 s2 s3 cout vdd 0 cla4

* ---- Each sum bit drives the required 20L/10L output inverter + 5fF ----
Xo0 s0 so0 vdd 0 invout
Xo1 s1 so1 vdd 0 invout
Xo2 s2 so2 vdd 0 invout
Xo3 s3 so3 vdd 0 invout
Xoc cout soc vdd 0 invout
Co0 so0 0 5f
Co1 so1 0 5f
Co2 so2 0 5f
Co3 so3 0 5f
Coc soc 0 5f

.control
* Plot title (apply interactively; 'set curplottitle' crashes -b batch build,
* so it is burned onto the PNG at figure-generation time instead):
*   set curplottitle = Sameer-2025102012-PartI-Q9-CLA-critpath-both-edges-PL
tran 2p 20n
* ---- a0 RISING @4n : S0..S3 fall (tpHL), cout rises (tpLH) ----
meas tran tpHL_s0  TRIG v(a0) VAL=0.9 RISE=1 TARG v(s0)   VAL=0.9 FALL=1
meas tran tpHL_s1  TRIG v(a0) VAL=0.9 RISE=1 TARG v(s1)   VAL=0.9 FALL=1
meas tran tpHL_s2  TRIG v(a0) VAL=0.9 RISE=1 TARG v(s2)   VAL=0.9 FALL=1
meas tran tpHL_s3  TRIG v(a0) VAL=0.9 RISE=1 TARG v(s3)   VAL=0.9 FALL=1
meas tran tpLH_c4  TRIG v(a0) VAL=0.9 RISE=1 TARG v(cout) VAL=0.9 RISE=1
* ---- a0 FALLING @12n : S0..S3 rise (tpLH), cout falls (tpHL) ----
meas tran tpLH_s0  TRIG v(a0) VAL=0.9 FALL=1 TARG v(s0)   VAL=0.9 RISE=1
meas tran tpLH_s1  TRIG v(a0) VAL=0.9 FALL=1 TARG v(s1)   VAL=0.9 RISE=1
meas tran tpLH_s2  TRIG v(a0) VAL=0.9 FALL=1 TARG v(s2)   VAL=0.9 RISE=1
meas tran tpLH_s3  TRIG v(a0) VAL=0.9 FALL=1 TARG v(s3)   VAL=0.9 RISE=1
meas tran tpHL_c4  TRIG v(a0) VAL=0.9 FALL=1 TARG v(cout) VAL=0.9 FALL=1
* steady-state correctness check
meas tran s3_after  FIND v(s3)   AT=11.5n
meas tran c4_after  FIND v(cout) AT=11.5n
set hcopydevtype=postscript
set hcopypscolor=1
hardcopy cla4_critpath_pl.ps v(a0) v(s3) v(cout)
.endc
.end
