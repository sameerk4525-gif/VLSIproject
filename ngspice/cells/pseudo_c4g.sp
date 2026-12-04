* pseudo-nmos c4 from group signals: x = not(G32 + P32(G10 + P10 c0)), always-on pmos load
* output inverter gives c4

.subckt pseudo_c4g G32 P32 G10 P10 c0 out vdd gnd wl=0.9u wc=3.6u
Mld  x  gnd vdd vdd CMOSP W={wl} L=0.18u AD={wl*0.45u} AS={wl*0.45u} PD={2*(wl+0.45u)} PS={2*(wl+0.45u)}
Mg32 x  G32 gnd gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp32 x  P32 m   gnd CMOSN W={wc} L=0.18u AD={wc*0.45u} AS={wc*0.45u} PD={2*(wc+0.45u)} PS={2*(wc+0.45u)}
Mg10 m  G10 gnd gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp10 m  P10 q   gnd CMOSN W={wc} L=0.18u AD={wc*0.45u} AS={wc*0.45u} PD={2*(wc+0.45u)} PS={2*(wc+0.45u)}
Mc0  q  c0  gnd gnd CMOSN W={wc} L=0.18u AD={wc*0.45u} AS={wc*0.45u} PD={2*(wc+0.45u)} PS={2*(wc+0.45u)}
Xo   x out vdd gnd inv
.ends pseudo_c4g
