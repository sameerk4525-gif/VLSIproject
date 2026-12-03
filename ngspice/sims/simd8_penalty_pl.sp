Sameer-2025102012-PartII-SIMD8-penalty
*======================================================================
* simd8_penalty.sp : Reconfigurability overhead of the carry-gating cell
*   Compares a BASELINE direct 8-bit CLA (cout0 -> cin1 hard-wired, no
*   gating) against the SIMD-reconfigurable 8-bit CLA, under the
*   worst-case carry-propagation vector:  A = 0xFF, B = 0x00, Cin0 : 0->1.
*
*   With A=FF, B=00  ->  p_i = 1, g_i = 0  for every bit, so Cin0 ripples
*   through all 8 carries to S7  (sum: FF <-> 00).  This is the longest
*   path Cin0 -> S7 and the fairest delay/power comparison.
*
*   Three DUTs on three independent 1.8 V supplies (separable currents):
*     Xbase  : baseline direct 8-bit            supply vddb
*     Xsimd0 : SIMD, SIMD_MODE = 0 (8-bit)      supply vdds0
*     Xsimd1 : SIMD, SIMD_MODE = 1 (dual 4-bit) supply vdds1
*   Each S7 drives the required Wp/Wn = 20L/10L output inverter.
*   Requires: TSMC_180nm.txt, stdcells_pl.sp, cla4_core.sp, simd8_core.sp
*======================================================================
.include ../models/TSMC_180nm.txt
.include ../subckts/stdcells_pl.sp
.include ../subckts/cla4_core.sp
.include ../subckts/simd8_core.sp
.param VDD=1.8

* ---- Baseline direct 8-bit CLA : cout0 wired straight into cin1 ----
.subckt base8 a0 a1 a2 a3 a4 a5 a6 a7 b0 b1 b2 b3 b4 b5 b6 b7
+ cin0 s0 s1 s2 s3 s4 s5 s6 s7 coutlow couthigh vdd gnd
Xcla0 a0 a1 a2 a3 b0 b1 b2 b3 cin0    s0 s1 s2 s3 coutlow  vdd gnd cla4
Xcla1 a4 a5 a6 a7 b4 b5 b6 b7 coutlow s4 s5 s6 s7 couthigh vdd gnd cla4
.ends base8

* ---- three independent supplies ----
Vddb  vddb  0 DC {VDD}
Vdds0 vdds0 0 DC {VDD}
Vdds1 vdds1 0 DC {VDD}

* ---- shared operands : A = 0xFF, B = 0x00 ----
Va0 a0 0 DC {VDD}
Va1 a1 0 DC {VDD}
Va2 a2 0 DC {VDD}
Va3 a3 0 DC {VDD}
Va4 a4 0 DC {VDD}
Va5 a5 0 DC {VDD}
Va6 a6 0 DC {VDD}
Va7 a7 0 DC {VDD}
Vb0 b0 0 DC 0
Vb1 b1 0 DC 0
Vb2 b2 0 DC 0
Vb3 b3 0 DC 0
Vb4 b4 0 DC 0
Vb5 b5 0 DC 0
Vb6 b6 0 DC 0
Vb7 b7 0 DC 0

* ---- Cin0 : switching train, one add per clock cycle (period 2 ns) ----
*   10 clock cycles are averaged for dynamic power (II.4b), identical activity
*   on all three DUTs (they share cin0).
Vcin cin0 0 PULSE(0 {VDD} 2n 50p 50p 0.95n 2n)

* ---- mode selects for the two SIMD instances (static) ----
Vmode0 mode0 0 DC 0
Vmode1 mode1 0 DC {VDD}

* ---- DUTs (each on its own supply) ----
Xbase  a0 a1 a2 a3 a4 a5 a6 a7 b0 b1 b2 b3 b4 b5 b6 b7
+ cin0 bs0 bs1 bs2 bs3 bs4 bs5 bs6 bs7 bcl bch vddb 0 base8

Xsimd0 a0 a1 a2 a3 a4 a5 a6 a7 b0 b1 b2 b3 b4 b5 b6 b7
+ cin0 mode0 n0s0 n0s1 n0s2 n0s3 n0s4 n0s5 n0s6 n0s7 n0cl n0ch vdds0 0 simd8

Xsimd1 a0 a1 a2 a3 a4 a5 a6 a7 b0 b1 b2 b3 b4 b5 b6 b7
+ cin0 mode1 n1s0 n1s1 n1s2 n1s3 n1s4 n1s5 n1s6 n1s7 n1cl n1ch vdds1 0 simd8

* ---- required 20L/10L output inverter on each S7 ----
Xob bs7   obb  vddb  0 invout
Xo0 n0s7  ob0  vdds0 0 invout
Xo1 n1s7  ob1  vdds1 0 invout

.control
* 11 cin0 cycles (22 ns); skip cycle 1, average power over 10 cycles (2-22 ns).
tran 2p 22n
* ---------- worst-case delay Cin0 -> S7 : BOTH edges (II.4a) ----------
* A=FF,B=00: Cin0 rise makes S7 fall (tpHL); Cin0 fall makes S7 rise (tpLH).
meas tran tpdHL_base TRIG v(cin0) VAL='0.9' RISE=1 TARG v(bs7)  VAL='0.9' FALL=1
meas tran tpdLH_base TRIG v(cin0) VAL='0.9' FALL=1 TARG v(bs7)  VAL='0.9' RISE=1
meas tran tpdHL_s0   TRIG v(cin0) VAL='0.9' RISE=1 TARG v(n0s7) VAL='0.9' FALL=1
meas tran tpdLH_s0   TRIG v(cin0) VAL='0.9' FALL=1 TARG v(n0s7) VAL='0.9' RISE=1
* ---------- average dynamic power over 10 clock cycles (2-22 ns) ----------
meas tran ib_avg AVG i(Vddb)  from=2n to=22n
meas tran i0_avg AVG i(Vdds0) from=2n to=22n
meas tran i1_avg AVG i(Vdds1) from=2n to=22n
let p_base = 1.8*abs(ib_avg)
let p_s0   = 1.8*abs(i0_avg)
let p_s1   = 1.8*abs(i1_avg)
print p_base p_s0 p_s1
* ---------- Energy-Delay Product  EDP = Pavg * tpd^2  (II.4c) ----------
let edp_base = p_base * tpdHL_base*tpdHL_base
let edp_s0   = p_s0   * tpdHL_s0*tpdHL_s0
print edp_base edp_s0
set hcopydevtype=postscript
set hcopypscolor=1
hardcopy simd8_penalty_pl.ps v(cin0) v(bs7) v(n0s7)
wrdata simd8_penalty_pl.dat v(cin0) v(bs7) v(n0s7) v(n1s7)
.endc
.end
