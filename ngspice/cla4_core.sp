*======================================================================
* cla4_core.sp : Transistor-level 4-bit CLA core (static CMOS)
* Built from stdcells.sp. Carries use systematic NAND-NAND (AND-OR):
*   Y = OR(products) = NAND( NAND(lits_1), NAND(lits_2), ... )
* Terminals: a0..a3 b0..b3 cin  s0..s3 cout  vdd gnd
*======================================================================
.subckt cla4 a0 a1 a2 a3 b0 b1 b2 b3 cin s0 s1 s2 s3 cout vdd gnd

* ---- P/G block ----
Xp0 a0 b0 p0 vdd gnd xor2
Xp1 a1 b1 p1 vdd gnd xor2
Xp2 a2 b2 p2 vdd gnd xor2
Xp3 a3 b3 p3 vdd gnd xor2
Xg0 a0 b0 g0 vdd gnd and2
Xg1 a1 b1 g1 vdd gnd and2
Xg2 a2 b2 g2 vdd gnd and2
Xg3 a3 b3 g3 vdd gnd and2

* ---- c1 = g0 + p0.cin ----
Xc1a g0 nt11 vdd gnd inv
Xc1b p0 cin nt12 vdd gnd nand2
Xc1y nt11 nt12 c1 vdd gnd nand2

* ---- c2 = g1 + p1.g0 + p1.p0.cin ----
Xc2a g1 nt21 vdd gnd inv
Xc2b p1 g0 nt22 vdd gnd nand2
Xc2c p1 p0 cin nt23 vdd gnd nand3
Xc2y nt21 nt22 nt23 c2 vdd gnd nand3

* ---- c3 = g2 + p2.g1 + p2.p1.g0 + p2.p1.p0.cin ----
Xc3a g2 nt31 vdd gnd inv
Xc3b p2 g1 nt32 vdd gnd nand2
Xc3c p2 p1 g0 nt33 vdd gnd nand3
Xc3d p2 p1 p0 cin nt34 vdd gnd nand4
Xc3y nt31 nt32 nt33 nt34 c3 vdd gnd nand4

* ---- c4 = g3 + p3.g2 + p3.p2.g1 + p3.p2.p1.g0 + p3.p2.p1.p0.cin ----
Xc4a g3 nt41 vdd gnd inv
Xc4b p3 g2 nt42 vdd gnd nand2
Xc4c p3 p2 g1 nt43 vdd gnd nand3
Xc4d p3 p2 p1 g0 nt44 vdd gnd nand4
Xc4e p3 p2 p1 p0 cin nt45 vdd gnd nand5
Xc4y nt41 nt42 nt43 nt44 nt45 cout vdd gnd nand5

* ---- Sum block : S_i = p_i XOR c_i (c0 = cin) ----
Xs0 p0 cin s0 vdd gnd xor2
Xs1 p1 c1  s1 vdd gnd xor2
Xs2 p2 c2  s2 vdd gnd xor2
Xs3 p3 c3  s3 vdd gnd xor2

.ends cla4
