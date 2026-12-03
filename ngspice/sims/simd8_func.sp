Sameer-2025102012-PartII-SIMD8-functional
*======================================================================
* SIMD 8-bit adder: verify both modes on A=0xFF, B=0x01.
*   mode=0 (8-bit) : 0xFF+0x01 = 0x100 -> sum=0x00, couthigh=1
*   mode=1 (dual)  : lower F+1=0 (coutlow=1, gated), upper F+0=F
*                    -> sum=0xF0, couthigh=0
* Also measures tpd from cin0 -> s7 (worst-case carry, 8-bit mode).
*======================================================================
.include ../models/TSMC_180nm.txt
.include ../subckts/stdcells.sp
.include ../subckts/cla4_core.sp
.include ../subckts/simd8_core.sp
.param VDD=1.8
Vdd vdd 0 DC {VDD}

* A = 0xFF  (all a bits = 1)
Va0 a0 0 DC {VDD}
Va1 a1 0 DC {VDD}
Va2 a2 0 DC {VDD}
Va3 a3 0 DC {VDD}
Va4 a4 0 DC {VDD}
Va5 a5 0 DC {VDD}
Va6 a6 0 DC {VDD}
Va7 a7 0 DC {VDD}
* B = 0x01  (b0 = 1, rest 0)
Vb0 b0 0 DC {VDD}
Vb1 b1 0 DC 0
Vb2 b2 0 DC 0
Vb3 b3 0 DC 0
Vb4 b4 0 DC 0
Vb5 b5 0 DC 0
Vb6 b6 0 DC 0
Vb7 b7 0 DC 0

Vcin cin0 0 DC 0
* mode : 0 for first half, 1 for second half
Vmode mode 0 PULSE(0 {VDD} 10n 50p 50p 10n 20n)

Xdut a0 a1 a2 a3 a4 a5 a6 a7 b0 b1 b2 b3 b4 b5 b6 b7
+ cin0 mode s0 s1 s2 s3 s4 s5 s6 s7 coutlow couthigh vdd 0 simd8

* S7 drives the required 20L/10L output inverter load
Xo7 s7 so7 vdd 0 invout
Xo4 s4 so4 vdd 0 invout

.control
tran 5p 20n
* --- mode 0 (8-bit) sampled at 9.5 ns ---
meas tran m0_s4 FIND v(s4) AT=9.5n
meas tran m0_s7 FIND v(s7) AT=9.5n
meas tran m0_chigh FIND v(couthigh) AT=9.5n
meas tran m0_clow  FIND v(coutlow)  AT=9.5n
* --- mode 1 (dual 4-bit) sampled at 19.5 ns ---
meas tran m1_s4 FIND v(s4) AT=19.5n
meas tran m1_s7 FIND v(s7) AT=19.5n
meas tran m1_chigh FIND v(couthigh) AT=19.5n
meas tran m1_clow  FIND v(coutlow)  AT=19.5n
plot v(mode) v(s7) v(couthigh)
set hcopydevtype=postscript
set hcopypscolor=1
hardcopy simd8_func.ps v(mode) v(s7) v(couthigh)
wrdata simd8_func.dat v(mode) v(s4) v(s7) v(couthigh) v(coutlow)
.endc
.end
