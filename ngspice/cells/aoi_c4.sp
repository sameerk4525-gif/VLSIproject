* flat c4: out = ~(g3 + p3.g2 + p3.p2.g1 + p3.p2.p1.g0 + p3.p2.p1.p0.c0)
* stack sizing: NMOS n x 10L, PMOS 5 x 20L; latest input (c0) nearest the output

.subckt aoi_c4 g3 p3 g2 p2 g1 p1 g0 p0 c0 out vdd gnd
Mn1  out g3 gnd gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mn2  out g2 a1  gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mn3  a1  p3 gnd gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mn4  out g1 b1  gnd CMOSN W=2.7u L=0.18u AD={2.7u*0.45u} AS={2.7u*0.45u} PD={2*(2.7u+0.45u)} PS={2*(2.7u+0.45u)}
Mn5  b1  p2 b2  gnd CMOSN W=2.7u L=0.18u AD={2.7u*0.45u} AS={2.7u*0.45u} PD={2*(2.7u+0.45u)} PS={2*(2.7u+0.45u)}
Mn6  b2  p3 gnd gnd CMOSN W=2.7u L=0.18u AD={2.7u*0.45u} AS={2.7u*0.45u} PD={2*(2.7u+0.45u)} PS={2*(2.7u+0.45u)}
Mn7  out g0 c1  gnd CMOSN W=3.6u L=0.18u AD={3.6u*0.45u} AS={3.6u*0.45u} PD={2*(3.6u+0.45u)} PS={2*(3.6u+0.45u)}
Mn8  c1  p1 c2  gnd CMOSN W=3.6u L=0.18u AD={3.6u*0.45u} AS={3.6u*0.45u} PD={2*(3.6u+0.45u)} PS={2*(3.6u+0.45u)}
Mn9  c2  p2 c3  gnd CMOSN W=3.6u L=0.18u AD={3.6u*0.45u} AS={3.6u*0.45u} PD={2*(3.6u+0.45u)} PS={2*(3.6u+0.45u)}
Mn10 c3  p3 gnd gnd CMOSN W=3.6u L=0.18u AD={3.6u*0.45u} AS={3.6u*0.45u} PD={2*(3.6u+0.45u)} PS={2*(3.6u+0.45u)}
Mn11 out c0 d1  gnd CMOSN W=4.5u L=0.18u AD={4.5u*0.45u} AS={4.5u*0.45u} PD={2*(4.5u+0.45u)} PS={2*(4.5u+0.45u)}
Mn12 d1  p0 d2  gnd CMOSN W=4.5u L=0.18u AD={4.5u*0.45u} AS={4.5u*0.45u} PD={2*(4.5u+0.45u)} PS={2*(4.5u+0.45u)}
Mn13 d2  p1 d3  gnd CMOSN W=4.5u L=0.18u AD={4.5u*0.45u} AS={4.5u*0.45u} PD={2*(4.5u+0.45u)} PS={2*(4.5u+0.45u)}
Mn14 d3  p2 d4  gnd CMOSN W=4.5u L=0.18u AD={4.5u*0.45u} AS={4.5u*0.45u} PD={2*(4.5u+0.45u)} PS={2*(4.5u+0.45u)}
Mn15 d4  p3 gnd gnd CMOSN W=4.5u L=0.18u AD={4.5u*0.45u} AS={4.5u*0.45u} PD={2*(4.5u+0.45u)} PS={2*(4.5u+0.45u)}

Mp1  m1  g3 vdd vdd CMOSP W=9u L=0.18u AD={9u*0.45u} AS={9u*0.45u} PD={2*(9u+0.45u)} PS={2*(9u+0.45u)}
Mp2  m2  p3 m1  vdd CMOSP W=9u L=0.18u AD={9u*0.45u} AS={9u*0.45u} PD={2*(9u+0.45u)} PS={2*(9u+0.45u)}
Mp3  m2  g2 m1  vdd CMOSP W=9u L=0.18u AD={9u*0.45u} AS={9u*0.45u} PD={2*(9u+0.45u)} PS={2*(9u+0.45u)}
Mp4  m3  p3 m2  vdd CMOSP W=9u L=0.18u AD={9u*0.45u} AS={9u*0.45u} PD={2*(9u+0.45u)} PS={2*(9u+0.45u)}
Mp5  m3  p2 m2  vdd CMOSP W=9u L=0.18u AD={9u*0.45u} AS={9u*0.45u} PD={2*(9u+0.45u)} PS={2*(9u+0.45u)}
Mp6  m3  g1 m2  vdd CMOSP W=9u L=0.18u AD={9u*0.45u} AS={9u*0.45u} PD={2*(9u+0.45u)} PS={2*(9u+0.45u)}
Mp7  m4  p3 m3  vdd CMOSP W=9u L=0.18u AD={9u*0.45u} AS={9u*0.45u} PD={2*(9u+0.45u)} PS={2*(9u+0.45u)}
Mp8  m4  p2 m3  vdd CMOSP W=9u L=0.18u AD={9u*0.45u} AS={9u*0.45u} PD={2*(9u+0.45u)} PS={2*(9u+0.45u)}
Mp9  m4  p1 m3  vdd CMOSP W=9u L=0.18u AD={9u*0.45u} AS={9u*0.45u} PD={2*(9u+0.45u)} PS={2*(9u+0.45u)}
Mp10 m4  g0 m3  vdd CMOSP W=9u L=0.18u AD={9u*0.45u} AS={9u*0.45u} PD={2*(9u+0.45u)} PS={2*(9u+0.45u)}
Mp11 out p3 m4  vdd CMOSP W=9u L=0.18u AD={9u*0.45u} AS={9u*0.45u} PD={2*(9u+0.45u)} PS={2*(9u+0.45u)}
Mp12 out p2 m4  vdd CMOSP W=9u L=0.18u AD={9u*0.45u} AS={9u*0.45u} PD={2*(9u+0.45u)} PS={2*(9u+0.45u)}
Mp13 out p1 m4  vdd CMOSP W=9u L=0.18u AD={9u*0.45u} AS={9u*0.45u} PD={2*(9u+0.45u)} PS={2*(9u+0.45u)}
Mp14 out p0 m4  vdd CMOSP W=9u L=0.18u AD={9u*0.45u} AS={9u*0.45u} PD={2*(9u+0.45u)} PS={2*(9u+0.45u)}
Mp15 out c0 m4  vdd CMOSP W=9u L=0.18u AD={9u*0.45u} AS={9u*0.45u} PD={2*(9u+0.45u)} PS={2*(9u+0.45u)}
.ends aoi_c4
