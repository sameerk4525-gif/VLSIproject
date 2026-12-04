* two-level c4 from group signals (all inputs are complements):
* out = c4 = ~( g32n . (p32n + g10n) . (p32n + p10n + c0n) )

.subckt oai_c4 g32n p32n g10n p10n c0n out vdd gnd
Mn1 out c0n  x1  gnd CMOSN W=2.7u L=0.18u AD={2.7u*0.45u} AS={2.7u*0.45u} PD={2*(2.7u+0.45u)} PS={2*(2.7u+0.45u)}
Mn2 out p10n x1  gnd CMOSN W=2.7u L=0.18u AD={2.7u*0.45u} AS={2.7u*0.45u} PD={2*(2.7u+0.45u)} PS={2*(2.7u+0.45u)}
Mn3 out p32n x1  gnd CMOSN W=2.7u L=0.18u AD={2.7u*0.45u} AS={2.7u*0.45u} PD={2*(2.7u+0.45u)} PS={2*(2.7u+0.45u)}
Mn4 x1  p32n x2  gnd CMOSN W=2.7u L=0.18u AD={2.7u*0.45u} AS={2.7u*0.45u} PD={2*(2.7u+0.45u)} PS={2*(2.7u+0.45u)}
Mn5 x1  g10n x2  gnd CMOSN W=2.7u L=0.18u AD={2.7u*0.45u} AS={2.7u*0.45u} PD={2*(2.7u+0.45u)} PS={2*(2.7u+0.45u)}
Mn6 x2  g32n gnd gnd CMOSN W=2.7u L=0.18u AD={2.7u*0.45u} AS={2.7u*0.45u} PD={2*(2.7u+0.45u)} PS={2*(2.7u+0.45u)}

Mp1 out g32n vdd vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp2 out p32n y1  vdd CMOSP W=3.6u L=0.18u AD={3.6u*0.45u} AS={3.6u*0.45u} PD={2*(3.6u+0.45u)} PS={2*(3.6u+0.45u)}
Mp3 y1  g10n vdd vdd CMOSP W=3.6u L=0.18u AD={3.6u*0.45u} AS={3.6u*0.45u} PD={2*(3.6u+0.45u)} PS={2*(3.6u+0.45u)}
Mp4 out c0n  y2  vdd CMOSP W=5.4u L=0.18u AD={5.4u*0.45u} AS={5.4u*0.45u} PD={2*(5.4u+0.45u)} PS={2*(5.4u+0.45u)}
Mp5 y2  p10n y3  vdd CMOSP W=5.4u L=0.18u AD={5.4u*0.45u} AS={5.4u*0.45u} PD={2*(5.4u+0.45u)} PS={2*(5.4u+0.45u)}
Mp6 y3  p32n vdd vdd CMOSP W=5.4u L=0.18u AD={5.4u*0.45u} AS={5.4u*0.45u} PD={2*(5.4u+0.45u)} PS={2*(5.4u+0.45u)}
.ends oai_c4
