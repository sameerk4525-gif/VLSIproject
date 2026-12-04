* footed domino c4 from group signals: c4 = G32 + P32(G10 + P10 c0)
* c4n from the same cell with group kills K32, K10 and c0n
* precharge while phi = 0, evaluate while phi = 1, weak keeper, high-skew output inverter

.subckt domino_c4g G32 P32 G10 P10 c0 phi out vdd gnd wc=3.6u wf=7.2u
Mpre x  phi vdd vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mkp  x  out vdd vdd CMOSP W=0.45u L=0.36u AD={0.45u*0.45u} AS={0.45u*0.45u} PD={2*(0.45u+0.45u)} PS={2*(0.45u+0.45u)}
Mft  f  phi gnd gnd CMOSN W={wf} L=0.18u AD={wf*0.45u} AS={wf*0.45u} PD={2*(wf+0.45u)} PS={2*(wf+0.45u)}

Mg32 x  G32 f  gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp32 x  P32 m  gnd CMOSN W={wc} L=0.18u AD={wc*0.45u} AS={wc*0.45u} PD={2*(wc+0.45u)} PS={2*(wc+0.45u)}
Mg10 m  G10 f  gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp10 m  P10 q  gnd CMOSN W={wc} L=0.18u AD={wc*0.45u} AS={wc*0.45u} PD={2*(wc+0.45u)} PS={2*(wc+0.45u)}
Mc0  q  c0  f  gnd CMOSN W={wc} L=0.18u AD={wc*0.45u} AS={wc*0.45u} PD={2*(wc+0.45u)} PS={2*(wc+0.45u)}

Xo   x out vdd gnd inv wn=0.9u wp=3.6u
.ends domino_c4g
