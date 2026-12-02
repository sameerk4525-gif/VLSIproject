*======================================================================
* stdcells.sp : Static-CMOS standard-cell subckt library (180 nm)
* Technology: TSMC_180nm.txt  (models CMOSN / CMOSP)
* lambda = 0.09um.  Unit inverter: Wn=Wp=0.72u(8L) L=0.18u(2L), row-pitch-matched
* Nodes order: terminals ... vdd gnd
*======================================================================

* ---- Unit inverter ----
.subckt inv a y vdd gnd
MP y a vdd vdd CMOSP W=0.72u L=0.18u
MN y a gnd gnd CMOSN W=0.72u L=0.18u
.ends

* ---- Required OUTPUT inverter : Wp/Wn = 20L/10L = 1.8u/0.9u, L=2L ----
.subckt invout a y vdd gnd
MP y a vdd vdd CMOSP W=1.8u L=0.18u
MN y a gnd gnd CMOSN W=0.9u L=0.18u
.ends

* ---- 2-input NAND ----
.subckt nand2 a b y vdd gnd
MP1 y a vdd vdd CMOSP W=0.72u L=0.18u
MP2 y b vdd vdd CMOSP W=0.72u L=0.18u
MN1 y a n1  gnd CMOSN W=0.72u L=0.18u
MN2 n1 b gnd gnd CMOSN W=0.72u L=0.18u
.ends

* ---- 3-input NAND ----
.subckt nand3 a b c y vdd gnd
MP1 y a vdd vdd CMOSP W=0.72u L=0.18u
MP2 y b vdd vdd CMOSP W=0.72u L=0.18u
MP3 y c vdd vdd CMOSP W=0.72u L=0.18u
MN1 y a n1  gnd CMOSN W=0.72u L=0.18u
MN2 n1 b n2 gnd CMOSN W=0.72u L=0.18u
MN3 n2 c gnd gnd CMOSN W=0.72u L=0.18u
.ends

* ---- 4-input NAND ----
.subckt nand4 a b c d y vdd gnd
MP1 y a vdd vdd CMOSP W=0.72u L=0.18u
MP2 y b vdd vdd CMOSP W=0.72u L=0.18u
MP3 y c vdd vdd CMOSP W=0.72u L=0.18u
MP4 y d vdd vdd CMOSP W=0.72u L=0.18u
MN1 y a n1  gnd CMOSN W=0.72u L=0.18u
MN2 n1 b n2 gnd CMOSN W=0.72u L=0.18u
MN3 n2 c n3 gnd CMOSN W=0.72u L=0.18u
MN4 n3 d gnd gnd CMOSN W=0.72u L=0.18u
.ends

* ---- 5-input NAND ----
.subckt nand5 a b c d e y vdd gnd
MP1 y a vdd vdd CMOSP W=0.72u L=0.18u
MP2 y b vdd vdd CMOSP W=0.72u L=0.18u
MP3 y c vdd vdd CMOSP W=0.72u L=0.18u
MP4 y d vdd vdd CMOSP W=0.72u L=0.18u
MP5 y e vdd vdd CMOSP W=0.72u L=0.18u
MN1 y a n1  gnd CMOSN W=0.72u L=0.18u
MN2 n1 b n2 gnd CMOSN W=0.72u L=0.18u
MN3 n2 c n3 gnd CMOSN W=0.72u L=0.18u
MN4 n3 d n4 gnd CMOSN W=0.72u L=0.18u
MN5 n4 e gnd gnd CMOSN W=0.72u L=0.18u
.ends

* ---- 2-input AND = NAND2 + INV ----
.subckt and2 a b y vdd gnd
Xn a b yb vdd gnd nand2
Xi yb y vdd gnd inv
.ends

* ---- 2-input XOR (4-NAND static, fully complementary) ----
*  y = a XOR b
.subckt xor2 a b y vdd gnd
Xn1 a b   n1 vdd gnd nand2
Xn2 a n1  n2 vdd gnd nand2
Xn3 b n1  n3 vdd gnd nand2
Xn4 n2 n3 y  vdd gnd nand2
.ends
