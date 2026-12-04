* aoi21: out = ~(a + b1.b2)

.subckt aoi21 a b1 b2 out vdd gnd
Mn1 out a  gnd gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mn2 out b1 x   gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mn3 x   b2 gnd gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp1 m   a  vdd vdd CMOSP W=3.6u L=0.18u AD={3.6u*0.45u} AS={3.6u*0.45u} PD={2*(3.6u+0.45u)} PS={2*(3.6u+0.45u)}
Mp2 out b1 m   vdd CMOSP W=3.6u L=0.18u AD={3.6u*0.45u} AS={3.6u*0.45u} PD={2*(3.6u+0.45u)} PS={2*(3.6u+0.45u)}
Mp3 out b2 m   vdd CMOSP W=3.6u L=0.18u AD={3.6u*0.45u} AS={3.6u*0.45u} PD={2*(3.6u+0.45u)} PS={2*(3.6u+0.45u)}
.ends aoi21
