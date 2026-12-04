* positive edge d flip-flop, transmission gate master-slave
* master is open while clk = 0, slave while clk = 1

.subckt dff d clk q qn vdd gnd
* clock inverter
Mpc clkb clk vdd vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mnc clkb clk gnd gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}

* master: TG1 (clk=0) d -> n1, INV1 n1 -> n2, INV2 + TG2 (clk=1) feedback
Mn1 d  clkb n1 gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mp1 d  clk  n1 vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp2 n2 n1 vdd vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mn2 n2 n1 gnd gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mp3 n2b n2 vdd vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mn3 n2b n2 gnd gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mn4 n2b clk  n1 gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mp4 n2b clkb n1 vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}

* slave: TG3 (clk=1) n2 -> n3, INV3 n3 -> q, INV4 q -> qn, TG4 (clk=0) qn -> n3
Mn5 n2 clk  n3 gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mp5 n2 clkb n3 vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mp6 q  n3 vdd vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mn6 q  n3 gnd gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mp7 qn q vdd vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
Mn7 qn q gnd gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mn8 qn clkb n3 gnd CMOSN W=0.9u L=0.18u AD={0.9u*0.45u} AS={0.9u*0.45u} PD={2*(0.9u+0.45u)} PS={2*(0.9u+0.45u)}
Mp8 qn clk  n3 vdd CMOSP W=1.8u L=0.18u AD={1.8u*0.45u} AS={1.8u*0.45u} PD={2*(1.8u+0.45u)} PS={2*(1.8u+0.45u)}
.ends dff
