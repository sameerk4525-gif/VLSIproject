* Transmission-gate schematic reference for LVS (tg / tgr share this topology)
.subckt tg in out ng pg vdd gnd
MN out ng in gnd CMOSN W=0.72u L=0.18u
MP out pg in vdd CMOSP W=0.72u L=0.18u
.ends
.subckt tgr in out ng pg vdd gnd
MN out ng in gnd CMOSN W=0.72u L=0.18u
MP out pg in vdd CMOSP W=0.72u L=0.18u
.ends
