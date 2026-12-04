## Cell characterisation: schematic vs post-layout

All numbers are from NGSPICE with the TSMC 0.18 µm BSIM3 models (`tsmc180.lib` for schematics, the identical `tsmc180_magic.lib` with `nfet`/`pfet` names for Magic extractions), VDD = 1.8 V, 50 % to 50 % delays. Each schematic testbench and its `_post` twin use identical stimulus and load. The only difference is that the post-layout bench uses the extracted `inv.spice` for its drivers and load. Delays are measured from the cell's own input pin, so a different driver slope does not count as cell delay. Every bench passes its exhaustive truth-table / function check in both views.

Table: Schematic vs post-layout delay of each laid-out cell.

| cell | metric | schematic (ps) | post-layout (ps) | change |
|---|---|---:|---:|---:|
| inv | tpHL | 36.8 | 39.9 | +8.6 % |
| inv | tpLH | 38.0 | 41.4 | +8.9 % |
| xor2 | tpHL (a) | 122.2 | 123.0 | +0.7 % |
| xor2 | tpLH (a) | 97.8 | 88.7 | -9.3 % |
| nor2 | tpHL worst | 75.1 | 78.0 | +3.9 % |
| nor2 | tpLH worst | 67.8 | 70.7 | +4.4 % |
| tgxor | tpHL worst | 120.0 | 141.3 | +17.8 % |
| tgxor | tpLH worst | 119.7 | 141.0 | +17.8 % |
| aoi21 | tpHL worst | 107.5 | 122.6 | +14.0 % |
| aoi21 | tpLH worst | 103.0 | 114.5 | +11.2 % |
| oai21 | tpHL worst | 74.8 | 77.7 | +3.9 % |
| oai21 | tpLH worst | 85.1 | 88.2 | +3.7 % |
| domino_c4g | phi to c4 (evaluate) | 114.1 | 108.2 | -5.1 % |
| domino_c4g | phi to c4 (precharge) | 281.1 | 266.8 | -5.1 % |
| dff | clk-to-q LH | 128.8 | 164.2 | +27.5 % |
| dff | clk-to-q HL | 164.5 | 226.8 | +37.9 % |
| dff | setup time | 122.5 | 140.5 | +14.7 % |
| dff | hold time | -5.7 | 0.9 | +6.6 ps |
| dffx (x = 2) | clk-to-q LH | 107.9 | 137.5 | +27.5 % |
| dffx (x = 2) | clk-to-q HL | 149.5 | 203.5 | +36.1 % |

Table: Layout size, device and parasitic counts (λ = 0.09 µm; the box covers every drawn layer including the wells).

| cell | function check (sch / post) | W x H (λ) | W x H (µm) | area (µm²) | devices (sch / layout) | parasitic C | total extracted C (fF) |
|---|---|---:|---:|---:|---:|---:|---:|
| inv | PASS / PASS | 34 x 66 | 3.06 x 5.94 | 18.2 | 2 / 2 | 9 | 1.80 |
| xor2 | PASS / PASS | 64 x 109 | 5.76 x 9.81 | 56.5 | 8 / 8 | 23 | 4.03 |
| nor2 | PASS / PASS | 53 x 89 | 4.77 x 8.01 | 38.2 | 4 / 4 | 14 | 4.17 |
| tgxor | PASS / PASS | 56 x 106 | 5.04 x 9.54 | 48.1 | 4 / 4 | 26 | 3.77 |
| aoi21 | PASS / PASS | 78 x 104 | 7.02 x 9.36 | 65.7 | 6 / 6 | 36 | 7.69 |
| oai21 | PASS / PASS | 60 x 104 | 5.40 x 9.36 | 50.5 | 6 / 6 | 36 | 5.79 |
| domino_c4g | PASS / PASS | 108 x 168 | 9.72 x 15.12 | 147.0 | 10 / 11 | 36 | 7.36 |
| dff | PASS / PASS | 256 x 128 | 23.04 x 11.52 | 265.4 | 18 / 18 | 48 | 26.91 |
| dffx | PASS / PASS | 308 x 158 | 27.72 x 14.22 | 394.2 | 22 / 22 | 54 | 30.42 |

Table: Source/drain junction area on the switching (non-rail) nodes: schematic AD/AS (W × 0.45 µm per terminal) vs extracted ad/as.

| cell | schematic (µm²) | layout (µm²) | change |
|---|---:|---:|---:|
| inv | 1.21 | 1.46 | +21 % |
| xor2 | 14.58 | 12.96 | -11 % |
| nor2 | 5.67 | 7.45 | +31 % |
| tgxor | 9.72 | 15.55 | +60 % |
| aoi21 | 10.94 | 17.17 | +57 % |
| oai21 | 9.72 | 12.96 | +33 % |
| domino_c4g | 19.24 | 17.09 | -11 % |
| dff | 15.79 | 18.95 | +20 % |
| dffx | 24.30 | 29.16 | +20 % |

### Why each cell moves

- **inv (+9 %).** In the layout, each drain extends 6λ to fit the contact, against the schematic's assumed 5λ (0.45 µm). On top of that, the output metal adds about 0.4 fF of wiring to the rails. With no sharing possible in a 2-transistor cell, both effects simply add load.
- **xor2 (LH -9 %, HL +1 %).** The four output drains are drawn as two shared diffusions, so the output junction is smaller than the schematic's four separate W × 0.45 µm drains (-11 % switching-node area). That makes the pull-up (LH) faster. The pull-down is limited by the internal series nodes, which are about the same in both views, so HL barely moves.
- **nor2 (+4 %).** The two NMOS drains share one diffusion on `out`, but the 40λ series PMOS has wide contacted drains, and `out` and `b` carry about 0.5 fF of wiring. The net output load rises slightly.
- **tgxor (+18 %).** The selects cross, so the layout uses inverter-like column pairs and every pass device keeps its own contacted drain on `out` with no sharing. Output junction area grows by 60 %. `b`/`bn` (about 1.2 fF each) and `out` (1.2 fF) also carry the routing, because b/bn are separated by layer. The worst arc is b → s with a = 1: it goes through the bn inverter and then the TG, so both of these extra loads sit on the critical path.
- **aoi21 (+11 to +14 %).** The single PMOS strip makes the shared pull-up node `m` and `out` wide contacted diffusions (960 and 840 λ²). The m2 jump of the internal node over `out` adds about 1 fF of output wiring. The worst arcs are both from `a`, whose pull-up has to charge `m` as well as `out`.
- **oai21 (+4 %).** Mp1 (`a`) is drawn at 40λ instead of 20λ, which makes the a → y LH arc much faster in the layout (85 → 59 ps). The extra drain area costs the b-input arcs only about 3 ps, so the worst case moves from `a` to `b2` and grows only 3.7 %.
- **domino_c4g (-5 %).** The P32–P10–c0 evaluate stack is one contactless diffusion strip, which shrinks the internal stack nodes (node `q` drops from 3.24 to 1.30 µm²). The 80λ foot is split into two shared-source 40λ fingers. The total switching-node junction falls 11 %, which outweighs the 1.7 fF of extra wiring on the dynamic node and the output, so both evaluate and precharge get faster.
- **dff (+28 to +38 %, setup +15 %).** This cell is dominated by wiring, not junctions. `clk` and the internally generated `clkb` each run the full 23 µm width to reach all four transmission gates, at about 9 fF each. In the schematic, the unit clock inverter drives only gate capacitance. In the layout, `clkb` arrives late and slowly, so each TG switches later. clkb also couples about 1 fF onto the slave node `n3` and `qn`. The extra 9 fF on the `clk` pin also slows the testbench's clock edge itself.
- **dffx (+28 to +36 %).** It has the same clock wiring as dff (`clk` 9.0 fF, `clkb` 8.9 fF), and the slave node now drives the 2x q buffer through a long wire (6.5 fF). The buffered outputs keep it about 25 ps faster than dff in both views, but the relative post-layout penalty is the same.

**Layout defect found in aoi21 and oai21: no well/substrate contacts.** `aoi21.mag` and `oai21.mag` have no `nsubstratencontact`/`psubstratepcontact`, so the extractor gives the PMOS bulks a floating node `w_n8_45#` and the NMOS bulks a floating `w_n8_n4#`. Simulated as extracted, the n-well sags to 1.10 V and the p-well swings from -0.64 V to +0.68 V. The resulting forward body bias makes the gates look faster than the schematic: aoi21 92.9/85.8 ps and oai21 71.8/72.3 ps (HL/LH), which is not physical. `tb_aoi21_post.sp` and `tb_oai21_post.sp` therefore tie the two well nodes to vdd/gnd, as a tap would, and the table above uses those numbers. The layouts should get one n-tap and one p-tap each, like the other cells.

## Logic-style comparison (schematic)

Table: XOR styles. Delay is the a → output arc on the same a/b stimulus with a one-inverter load. Complements come from one inverter after the true input.

| style | cell | transistors | outputs | tpLH (ps) | tpHL (ps) | swing | source |
|---|---|---:|---|---:|---:|---|---|
| static CMOS (AOI22) | xor2 | 8 | p | 97.8 | 122.2 | full | tb_xor2 |
| transmission gate | tgxor | 4 | p | 92.8 | 135.8 | full | tb_mix_xor |
| CPL + restorers + output inverters | cplxor | 10 | p and pn | 205.2 | 317.8 | full | tb_mix_xor |

The TG XOR is the smallest and matches the static gate's speed. Its worst arc, though, is b → bn → TG (119.7/120.0 ps over all arcs, tb_tgxor), because the data input passes through a non-restoring switch. CPL is about twice as slow here: its output goes through a weak pass level and then a restoring inverter. Its advantage is that it delivers both polarities, which saves an inverter downstream. In the full adder, the TG sum gave the best Tmin (1034 ps vs 1097 ps with a static sum, both with domino carry).

Table: c4 carry styles. Worst case is P = 1111, G = 0 with c0 switching; each output drives one inverter.

| style | cell | tpLH (ps) | tpHL (ps) | static power | notes | source |
|---|---|---:|---:|---|---|---|
| static, flat (one AOI) | aoi_c4 + inv | 326.7 | 254.8 | leakage only | 5-high stacks | tb_c4 |
| static, two-level (group AOI/NAND + OAI) | oai_c4 | 150.3 | 154.4 | leakage only | c0 to c4 | tb_c4 |
| domino, flat | domino_c4 | 195.1 (evaluate) | 269.4 (precharge) | leakage only | phi to c4 | tb_domino_c4 |
| domino, two-level | domino_c4g | 114.1 (evaluate) | 281.1 (precharge) | leakage only | phi to c4 | tb_domino_c4g |
| pseudo-NMOS, two-level | pseudo_c4g | 109.4 | 251.4 | 434 µW with x low (c4 = 1), 1.9 µW with x high | VOL(x) = 0.150 V | tb_pseudo_c4g |

The static and pseudo-NMOS delays are measured from the c0 edge. The domino delays are measured from the evaluate edge of phi, with c0 already valid, so domino's precharge time is hidden in the clock low phase and is not on the data path. The two-level group form helps every style, roughly halving the flat delay. Domino is the fastest evaluate path and draws no DC current, but it pays in dynamic power, because the precharge node toggles every cycle. Pseudo-NMOS is as fast on LH but slow on HL, since the weak 10λ load must pull x up, and it burns 434 µW whenever the carry is 1.

Table: Adder-level effect of the carry/sum style (registered 4-bit CLA, static propagate; from `out/dse_results.txt`).

| carry | sum | Tmin (ps) | fmax (GHz) | logic power (µW) | transistors |
|---|---|---:|---:|---:|---:|
| static two-level | static | 1169 | 0.856 | 1044 | 464 |
| static two-level | TG | 1188 | 0.842 | 859 | 448 |
| pseudo-NMOS two-level | TG | 1112 | 0.899 | 1577 | 434 |
| domino two-level | static | 1097 | 0.911 | 1980 | 528 |
| domino two-level | TG | **1034** | **0.968** | 1724 | 512 |
