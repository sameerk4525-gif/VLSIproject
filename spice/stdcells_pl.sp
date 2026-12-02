*======================================================================
* stdcells_pl.sp : POST-LAYOUT standard-cell library
* Subckts are MAGIC-extracted (devices + intra-cell parasitic caps,
* cthresh=0) from the DRC-clean layouts in magic/. N-well tied to VDD.
* xor2/and2 are composed from the extracted nand2/inv primitives.
* Pin order matches schematic stdcells.sp so cla4_core structure is reused.
*======================================================================

* ---- extracted inv ----
.subckt inv a y vdd gnd
M1000 y a vdd vdd CMOSP w=0.72u l=0.18u
+  ad=0.5184p pd=2.88u as=0.648p ps=3.24u
M1001 y a gnd Gnd CMOSN w=0.72u l=0.18u
+  ad=0.5184p pd=2.88u as=0.648p ps=3.24u
C0 vdd a 0.09fF
C1 a gnd 0.10fF
C2 vdd y 0.06fF
C3 gnd Gnd 0.12fF
C4 y Gnd 0.02fF
C5 a Gnd 0.17fF
C6 vdd Gnd 0.03fF
.ends

* ---- extracted nand2 ----
.subckt nand2 a b y vdd gnd
M1000 y a vdd vdd CMOSP w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=1.296p ps=6.48u
M1001 a_12_6# a gnd Gnd CMOSN w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=0.648p ps=3.24u
M1002 vdd b y vdd CMOSP w=0.72u l=0.18u
+  ad=0p pd=0u as=0p ps=0u
M1003 y b a_12_6# Gnd CMOSN w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=0p ps=0u
C0 a b 0.02fF
C1 b vdd 0.02fF
C2 a gnd 0.10fF
C3 b y 0.08fF
C4 a vdd 0.06fF
C5 vdd vdd 0.10fF
C6 vdd y 0.02fF
C7 a vdd 0.02fF
C8 y vdd 0.04fF
C9 gnd b 0.05fF
C10 y a_12_6# 0.01fF
C11 b vdd 0.06fF
C12 vdd Gnd 0.92fF
C13 gnd Gnd 0.16fF
C14 y Gnd 0.05fF
C15 vdd Gnd 0.05fF
C16 b Gnd 0.17fF
C17 a Gnd 0.17fF
.ends

* ---- extracted nand3 ----
.subckt nand3 a b c y vdd gnd
M1000 y a vdd vdd CMOSP w=0.72u l=0.18u
+  ad=1.296p pd=6.48u as=1.296p ps=6.48u
M1001 a_12_6# a gnd Gnd CMOSN w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=0.648p ps=3.24u
M1002 vdd b y vdd CMOSP w=0.72u l=0.18u
+  ad=0p pd=0u as=0p ps=0u
M1003 a_24_6# b a_12_6# Gnd CMOSN w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=0p ps=0u
M1004 y c vdd vdd CMOSP w=0.72u l=0.18u
+  ad=0p pd=0u as=0p ps=0u
M1005 y c a_24_6# Gnd CMOSN w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=0p ps=0u
C0 y vdd 0.04fF
C1 b y 0.08fF
C2 a gnd 0.10fF
C3 y a_12_6# 0.01fF
C4 vdd y 0.08fF
C5 b vdd 0.06fF
C6 vdd vdd 0.12fF
C7 c y 0.08fF
C8 b vdd 0.02fF
C9 a_24_6# y 0.01fF
C10 c vdd 0.06fF
C11 b gnd 0.05fF
C12 b c 0.02fF
C13 vdd c 0.02fF
C14 c gnd 0.05fF
C15 a vdd 0.06fF
C16 a b 0.02fF
C17 a vdd 0.02fF
C18 vdd Gnd 1.17fF
C19 gnd Gnd 0.19fF
C20 y Gnd 0.07fF
C21 vdd Gnd 0.05fF
C22 c Gnd 0.17fF
C23 b Gnd 0.17fF
C24 a Gnd 0.17fF
.ends

* ---- extracted nand4 ----
.subckt nand4 a b c d y vdd gnd
M1000 vdd d y vdd CMOSP w=0.72u l=0.18u
+  ad=1.944p pd=9.72u as=1.296p ps=6.48u
M1001 y d a_36_6# Gnd CMOSN w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=0.648p ps=3.24u
M1002 y a vdd vdd CMOSP w=0.72u l=0.18u
+  ad=0p pd=0u as=0p ps=0u
M1003 a_12_6# a gnd Gnd CMOSN w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=0.648p ps=3.24u
M1004 vdd b y vdd CMOSP w=0.72u l=0.18u
+  ad=0p pd=0u as=0p ps=0u
M1005 a_24_6# b a_12_6# Gnd CMOSN w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=0p ps=0u
M1006 y c vdd vdd CMOSP w=0.72u l=0.18u
+  ad=0p pd=0u as=0p ps=0u
M1007 a_36_6# c a_24_6# Gnd CMOSN w=0.72u l=0.18u
+  ad=0p pd=0u as=0p ps=0u
C0 a_36_6# y 0.01fF
C1 b vdd 0.06fF
C2 c vdd 0.06fF
C3 a gnd 0.10fF
C4 y vdd 0.04fF
C5 a_24_6# y 0.01fF
C6 a_12_6# y 0.01fF
C7 d c 0.02fF
C8 d y 0.08fF
C9 a b 0.02fF
C10 b vdd 0.02fF
C11 vdd c 0.02fF
C12 d vdd 0.06fF
C13 vdd y 0.08fF
C14 a vdd 0.06fF
C15 b gnd 0.05fF
C16 c gnd 0.05fF
C17 vdd vdd 0.15fF
C18 d vdd 0.02fF
C19 b c 0.02fF
C20 b y 0.08fF
C21 c y 0.08fF
C22 a vdd 0.02fF
C23 d gnd 0.05fF
C24 vdd Gnd 1.41fF
C25 gnd Gnd 0.23fF
C26 y Gnd 0.09fF
C27 vdd Gnd 0.07fF
C28 d Gnd 0.17fF
C29 c Gnd 0.17fF
C30 b Gnd 0.17fF
C31 a Gnd 0.17fF
.ends

* ---- extracted nand5 ----
.subckt nand5 a b c d e y vdd gnd
M1000 vdd d y vdd CMOSP w=0.72u l=0.18u
+  ad=1.944p pd=9.72u as=1.944p ps=9.72u
M1001 a_48_6# d a_36_6# Gnd CMOSN w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=0.648p ps=3.24u
M1002 y e vdd vdd CMOSP w=0.72u l=0.18u
+  ad=0p pd=0u as=0p ps=0u
M1003 y e a_48_6# Gnd CMOSN w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=0p ps=0u
M1004 y a vdd vdd CMOSP w=0.72u l=0.18u
+  ad=0p pd=0u as=0p ps=0u
M1005 a_12_6# a gnd Gnd CMOSN w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=0.648p ps=3.24u
M1006 vdd b y vdd CMOSP w=0.72u l=0.18u
+  ad=0p pd=0u as=0p ps=0u
M1007 a_24_6# b a_12_6# Gnd CMOSN w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=0p ps=0u
M1008 y c vdd vdd CMOSP w=0.72u l=0.18u
+  ad=0p pd=0u as=0p ps=0u
M1009 a_36_6# c a_24_6# Gnd CMOSN w=0.72u l=0.18u
+  ad=0p pd=0u as=0p ps=0u
C0 c vdd 0.02fF
C1 vdd b 0.06fF
C2 a_48_6# y 0.01fF
C3 a b 0.02fF
C4 vdd e 0.06fF
C5 vdd c 0.06fF
C6 vdd vdd 0.17fF
C7 e d 0.02fF
C8 b y 0.08fF
C9 a vdd 0.02fF
C10 c d 0.02fF
C11 gnd b 0.05fF
C12 vdd d 0.02fF
C13 e y 0.08fF
C14 e gnd 0.05fF
C15 c y 0.08fF
C16 vdd y 0.12fF
C17 a vdd 0.06fF
C18 c gnd 0.05fF
C19 y a_24_6# 0.01fF
C20 vdd d 0.06fF
C21 a_36_6# y 0.01fF
C22 vdd y 0.06fF
C23 d y 0.08fF
C24 a gnd 0.10fF
C25 d gnd 0.05fF
C26 c b 0.02fF
C27 a_12_6# y 0.01fF
C28 vdd b 0.02fF
C29 e vdd 0.02fF
C30 vdd Gnd 1.65fF
C31 gnd Gnd 0.26fF
C32 y Gnd 0.12fF
C33 vdd Gnd 0.07fF
C34 e Gnd 0.17fF
C35 d Gnd 0.17fF
C36 c Gnd 0.17fF
C37 b Gnd 0.17fF
C38 a Gnd 0.17fF
.ends

* ---- extracted invout ----
.subckt invout a y vdd gnd
M1000 y a vdd vdd CMOSP w=1.8u l=0.18u
+  ad=2.754p pd=6.66u as=1.134p ps=4.86u
M1001 y a gnd Gnd CMOSN w=0.9u l=0.18u
+  ad=0.567p pd=3.06u as=0.567p ps=3.06u
C0 y vdd 0.02fF
C1 a gnd 0.03fF
C2 a vdd 0.11fF
C3 y vdd 0.05fF
C4 y gnd 0.09fF
C5 vdd vdd 0.11fF
C6 a vdd 0.04fF
C7 vdd Gnd 1.35fF
C8 gnd Gnd 0.12fF
C9 y Gnd 0.06fF
C10 vdd Gnd 0.03fF
C11 a Gnd 0.15fF
.ends

* ---- 2-input AND = NAND2 + INV (extracted primitives) ----
* ---- extracted and2 (carry-gating primitive, full-custom flat layout) ----
.subckt and2 a b y vdd gnd
M1000 y a_12_26# gnd gnd CMOSN w=0.72u l=0.18u
+  ad=0.5184p pd=2.88u as=1.296p ps=6.48u
M1001 a_12_26# a vdd vdd CMOSP w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=1.944p ps=9.72u
M1002 a_12_6# a gnd gnd CMOSN w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=0p ps=0u
M1003 y a_12_26# vdd vdd CMOSP w=0.72u l=0.18u
+  ad=0.5184p pd=2.88u as=0p ps=0u
M1004 vdd b a_12_26# vdd CMOSP w=0.72u l=0.18u
+  ad=0p pd=0u as=0p ps=0u
M1005 a_12_26# b a_12_6# gnd CMOSN w=0.72u l=0.18u
+  ad=0.648p pd=3.24u as=0p ps=0u
C1 a_12_26# y 0.03fF
C2 vdd y 0.06fF
C5 vdd a_12_26# 0.29fF
C9 a_12_26# b 0.13fF
C11 a_12_26# gnd 0.22fF
C14 b gnd 0.17fF
C15 a gnd 0.17fF
.ends

* ---- extracted tg (transmission gate, DFF pass element) ----
.subckt tg in out ng pg vdd gnd
M1000 out pg in vdd CMOSP w=0.72u l=0.18u
+  ad=0.5184p pd=2.88u as=0.648p ps=3.24u
M1001 out ng in gnd CMOSN w=0.72u l=0.18u
+  ad=0.5184p pd=2.88u as=0.648p ps=3.24u
C1 vdd in 0.02fF
C2 vdd pg 0.15fF
C3 vdd out 0.02fF
C5 ng gnd 0.15fF
C6 out gnd 0.03fF
C7 in gnd 0.03fF
.ends

* ---- 2-input XOR (4-NAND, extracted primitives) ----
.subckt xor2 a b y vdd gnd
Xn1 a b   n1 vdd gnd nand2
Xn2 a n1  n2 vdd gnd nand2
Xn3 b n1  n3 vdd gnd nand2
Xn4 n2 n3 y  vdd gnd nand2
.ends
