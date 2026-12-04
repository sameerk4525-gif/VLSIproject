* transmission gate xor: out = a ? bn : b (both polarities of a and b supplied)

.subckt tgxor a an b bn out vdd gnd
Mn1 out an b  gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp1 out a  b  vdd CMOSP W=3.6u L=0.18u AD={3.6u*0.45u} AS={3.6u*0.45u} PD={2*(3.6u+0.45u)} PS={2*(3.6u+0.45u)}
Mn2 out a  bn gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp2 out an bn vdd CMOSP W=3.6u L=0.18u AD={3.6u*0.45u} AS={3.6u*0.45u} PD={2*(3.6u+0.45u)} PS={2*(3.6u+0.45u)}
.ends tgxor
