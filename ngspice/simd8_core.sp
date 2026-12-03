*======================================================================
* simd8_core.sp : Transistor-level SIMD-reconfigurable 8-bit adder
* Two 4-bit CLA cores + a carry-gating cell on the inter-block carry.
*   mode=0 (8-bit)      : cin1 = cout0
*   mode=1 (dual 4-bit) : cin1 = 0
* carry-gating cell: cin1 = cout0 AND (NOT mode)
* Requires: stdcells.sp, cla4_core.sp
* Terminals: a0..a7 b0..b7 cin0 mode  s0..s7 coutlow couthigh  vdd gnd
*======================================================================

* ---- carry-gating cell ----
.subckt carrygate cout0 mode cin1 vdd gnd
Xinv  mode  nmode vdd gnd inv
Xand  cout0 nmode cin1 vdd gnd and2
.ends

.subckt simd8 a0 a1 a2 a3 a4 a5 a6 a7 b0 b1 b2 b3 b4 b5 b6 b7
+ cin0 mode s0 s1 s2 s3 s4 s5 s6 s7 coutlow couthigh vdd gnd

* lower nibble
Xcla0 a0 a1 a2 a3 b0 b1 b2 b3 cin0 s0 s1 s2 s3 coutlow vdd gnd cla4
* carry-gating cell
Xg    coutlow mode cin1 vdd gnd carrygate
* upper nibble
Xcla1 a4 a5 a6 a7 b4 b5 b6 b7 cin1 s4 s5 s6 s7 couthigh vdd gnd cla4

.ends simd8
