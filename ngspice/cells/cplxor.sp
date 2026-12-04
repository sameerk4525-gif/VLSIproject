* cpl xor/xnor: nmos pass network, weak pmos restorer, output inverters
* n1 = a xor b (weak 1) -> pn ; n2 = a xnor b (weak 1) -> p

.subckt cplxor a an b bn p pn vdd gnd
Mn1 n1 a  bn gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mn2 n1 an b  gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mn3 n2 a  b  gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mn4 n2 an bn gnd CMOSN W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mr1 n1 pn vdd vdd CMOSP W=0.54u L=0.18u AD={0.54u*0.45u} AS={0.54u*0.45u} PD={2*(0.54u+0.45u)} PS={2*(0.54u+0.45u)}
Mr2 n2 p  vdd vdd CMOSP W=0.54u L=0.18u AD={0.54u*0.45u} AS={0.54u*0.45u} PD={2*(0.54u+0.45u)} PS={2*(0.54u+0.45u)}
Xi1 n1 pn vdd gnd inv
Xi2 n2 p  vdd gnd inv
.ends cplxor
