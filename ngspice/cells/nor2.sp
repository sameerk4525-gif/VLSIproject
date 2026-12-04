* nor2, NMOS 10L, series PMOS 40L

.subckt nor2 a b out vdd gnd
Mp1 n1  a vdd vdd CMOSP W=3.6u L=0.18u AD={3.6u*0.45u} AS={3.6u*0.45u} PD={2*(3.6u+0.45u)} PS={2*(3.6u+0.45u)}
Mp2 out b n1  vdd CMOSP W=3.6u L=0.18u AD={3.6u*0.45u} AS={3.6u*0.45u} PD={2*(3.6u+0.45u)} PS={2*(3.6u+0.45u)}
Mn1 out a gnd gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mn2 out b gnd gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
.ends nor2
