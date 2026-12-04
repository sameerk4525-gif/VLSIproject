* footed domino c4 = g3 + p3(g2 + p2(g1 + p1(g0 + p0 c0)))
* the same cell gives c4n when fed k instead of g and c0n instead of c0
* precharge while phi = 0, evaluate while phi = 1, weak keeper, high-skew output inverter

.subckt domino_c4 g3 p3 g2 p2 g1 p1 g0 p0 c0 phi out vdd gnd wc=2.7u wf=3.6u
Mpre x  phi vdd vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mkp  x  out vdd vdd CMOSP W=0.45u L=0.36u AD={0.45u*0.45u} AS={0.45u*0.45u} PD={2*(0.45u+0.45u)} PS={2*(0.45u+0.45u)}
Mft  f  phi gnd gnd CMOSN W={wf} L=0.18u AD={wf*0.45u} AS={wf*0.45u} PD={2*(wf+0.45u)} PS={2*(wf+0.45u)}

Mg3  x  g3 f  gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp3  x  p3 n3 gnd CMOSN W={wc} L=0.18u AD={wc*0.45u} AS={wc*0.45u} PD={2*(wc+0.45u)} PS={2*(wc+0.45u)}
Mg2  n3 g2 f  gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp2  n3 p2 n2 gnd CMOSN W={wc} L=0.18u AD={wc*0.45u} AS={wc*0.45u} PD={2*(wc+0.45u)} PS={2*(wc+0.45u)}
Mg1  n2 g1 f  gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp1  n2 p1 n1 gnd CMOSN W={wc} L=0.18u AD={wc*0.45u} AS={wc*0.45u} PD={2*(wc+0.45u)} PS={2*(wc+0.45u)}
Mg0  n1 g0 f  gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp0  n1 p0 n0 gnd CMOSN W={wc} L=0.18u AD={wc*0.45u} AS={wc*0.45u} PD={2*(wc+0.45u)} PS={2*(wc+0.45u)}
Mc0  n0 c0 f  gnd CMOSN W={wc} L=0.18u AD={wc*0.45u} AS={wc*0.45u} PD={2*(wc+0.45u)} PS={2*(wc+0.45u)}

Xo   x out vdd gnd inv wn=0.9u wp=3.6u
.ends domino_c4
