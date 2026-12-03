Sameer-2025102012-PartI-CLA4-functional
*======================================================================
* Multi-vector functional verification of the transistor-level 4-bit CLA.
* Four vectors are applied (PWL, 10 ns each) and every sum bit + cout is
* measured at mid-window. Expected:
*   V1: 5+3+0 = 8   -> sum=1000 c=0
*   V2: 15+0+1= 16  -> sum=0000 c=1
*   V3: 9+7+0 = 16  -> sum=0000 c=1
*   V4: 10+5+0= 15  -> sum=1111 c=0
*======================================================================
.include ../models/TSMC_180nm.txt
.include ../subckts/stdcells.sp
.include ../subckts/cla4_core.sp
.param VDD=1.8

Vdd vdd 0 DC {VDD}
* --- input PWL sources (constant within each 10 ns window) ---
Va0 a0 0 PWL(0 1.8  9.9n 1.8 10n 1.8 19.9n 1.8 20n 1.8 29.9n 1.8 30n 0   40n 0)
Va1 a1 0 PWL(0 0    9.9n 0   10n 1.8 19.9n 1.8 20n 0   29.9n 0   30n 1.8 40n 1.8)
Va2 a2 0 PWL(0 1.8  9.9n 1.8 10n 1.8 19.9n 1.8 20n 0   29.9n 0   30n 0   40n 0)
Va3 a3 0 PWL(0 0    9.9n 0   10n 1.8 19.9n 1.8 20n 1.8 29.9n 1.8 30n 1.8 40n 1.8)
Vb0 b0 0 PWL(0 1.8  9.9n 1.8 10n 0   19.9n 0   20n 1.8 29.9n 1.8 30n 1.8 40n 1.8)
Vb1 b1 0 PWL(0 1.8  9.9n 1.8 10n 0   19.9n 0   20n 1.8 29.9n 1.8 30n 0   40n 0)
Vb2 b2 0 PWL(0 0    9.9n 0   10n 0   19.9n 0   20n 1.8 29.9n 1.8 30n 1.8 40n 1.8)
Vb3 b3 0 PWL(0 0    9.9n 0   10n 0   19.9n 0   20n 0   29.9n 0   30n 0   40n 0)
Vcin cin 0 PWL(0 0  9.9n 0   10n 1.8 19.9n 1.8 20n 0   29.9n 0   30n 0   40n 0)

Xcla a0 a1 a2 a3 b0 b1 b2 b3 cin s0 s1 s2 s3 cout vdd 0 cla4
* each sum bit drives the required 20L/10L output inverter
Xo0 s0 so0 vdd 0 invout
Xo1 s1 so1 vdd 0 invout
Xo2 s2 so2 vdd 0 invout
Xo3 s3 so3 vdd 0 invout

.control
tran 5p 40n
* sample each vector at mid-window (settled)
meas tran v1_s0 FIND v(s0) AT=9.5n
meas tran v1_s1 FIND v(s1) AT=9.5n
meas tran v1_s2 FIND v(s2) AT=9.5n
meas tran v1_s3 FIND v(s3) AT=9.5n
meas tran v1_c  FIND v(cout) AT=9.5n
meas tran v2_s3 FIND v(s3) AT=19.5n
meas tran v2_c  FIND v(cout) AT=19.5n
meas tran v3_s3 FIND v(s3) AT=29.5n
meas tran v3_c  FIND v(cout) AT=29.5n
meas tran v4_s0 FIND v(s0) AT=39.5n
meas tran v4_s1 FIND v(s1) AT=39.5n
meas tran v4_s2 FIND v(s2) AT=39.5n
meas tran v4_s3 FIND v(s3) AT=39.5n
meas tran v4_c  FIND v(cout) AT=39.5n
plot v(cin) v(s0) v(s1) v(s2) v(s3) v(cout)
wrdata cla4_func.dat v(cin) v(s0) v(s1) v(s2) v(s3) v(cout)
.endc
.end
