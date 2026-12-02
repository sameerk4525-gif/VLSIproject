# Netgen LVS setup: equate MAGIC extracted device classes (nfet/pfet)
# with the schematic SPICE model names (CMOSN/CMOSP); ignore parasitic caps.
equate classes {-circuit1 nfet} {-circuit2 CMOSN}
equate classes {-circuit1 pfet} {-circuit2 CMOSP}
equate classes {-circuit1 CMOSN} {-circuit2 nfet}
equate classes {-circuit1 CMOSP} {-circuit2 pfet}
permute default
property default
ignore class {-circuit1 c}
ignore class {-circuit2 c}
