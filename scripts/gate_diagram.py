#!/usr/bin/env python3
"""
Gate-level diagram of the 4-bit Carry-Look-Ahead adder (Part-I.2).
Shows ALL 26 gates of the implementation (verilog/cla4_gate.v, spice/cla4_core.sp):
  P/G block : 4 XOR (p_i=a_i^b_i) + 4 AND (g_i=a_i.b_i)        =  8
  Carry gen : c1,c2,c3,cout as AND-OR : 10 AND + 4 OR          = 14
  Sum block : 4 XOR (s_i = p_i ^ c_{i-1})                      =  4
Carry/sum fan-in are shown as labelled net stubs (standard convention: the
p_i/g_i/c0 nets from the left feed the carry ANDs) so the 26-gate drawing
stays legible. c0 = cin.
"""
import os
import schemdraw
import schemdraw.logic as logic
from schemdraw import elements as elm

schemdraw.config(fontsize=11, lw=1.5, unit=0.9)
BASE = os.path.join(os.path.dirname(__file__), "..")
BLUE, RED, GREY = "#1d4ed8", "#b91c1c", "#777"
d = schemdraw.Drawing()


def gate(G, x, y, inputs=None, inlabels=None, out=None):
    el = G(inputs=inputs) if inputs else G()
    el = d.add(el.right().at((x, y)))
    anchs = [a for a in ("in1", "in2", "in3", "in4", "in5") if a in el.absanchors]
    if inlabels:
        for a, lab in zip(anchs, inlabels):
            p = getattr(el, a)
            d.add(elm.Line().at(p).left().length(0.3).color(GREY))
            d.add(elm.Label().at((p[0] - 0.42, p[1])).label(
                lab, halign="right", fontsize=8.5, color=BLUE))
    if out:
        d.add(elm.Label().at((el.out[0] + 0.3, el.out[1])).label(
            out, halign="left", fontsize=9, color=RED))
    return el


def term_h(n):
    """vertical slot height for an n-literal product term (or lone g if n==1)."""
    return 0.8 if n == 1 else max(1.0, (n - 1) * 0.5 + 0.7)


def carry_cluster(cx, ytop, cname, terms):
    """Draw one carry = OR(product ANDs). Returns bottom y used."""
    slots, y = [], ytop
    for t in terms:
        h = term_h(len(t))
        yc = y - h / 2.0
        if len(t) == 1:                       # lone generate g_i -> OR input
            slots.append(("stub", yc, t[0]))
        else:
            g = gate(logic.And, cx, yc, inputs=len(t), inlabels=t)
            slots.append(("and", yc, g))
        y -= (h + 0.35)
    ory = (ytop + (y + 0.35)) / 2.0
    orn = gate(logic.Or, cx + 3.3, ory, inputs=len(terms), out=cname)
    oranch = [a for a in ("in1", "in2", "in3", "in4", "in5") if a in orn.absanchors]
    for (kind, yc, obj), ia in zip(slots, oranch):
        pin = getattr(orn, ia)
        if kind == "stub":
            d.add(elm.Line().at((cx + 0.2, yc)).to(pin).color(GREY))
            d.add(elm.Label().at((cx + 0.05, yc)).label(
                obj, halign="right", fontsize=8.5, color=BLUE))
        else:
            d.add(elm.Line().at(obj.out).to(pin).color("#555"))
    return y


# ===================== P / G BLOCK =====================
d.add(elm.Label().at((1.4, 10.8)).label("P / G generation (8 gates)", fontsize=12))
rows = [9.2, 7.7, 6.2, 4.7]
for i, y in enumerate(rows):                               # 4 XOR -> p_i
    gate(logic.Xor, 0.6, y, inlabels=[f"a{i}", f"b{i}"], out=f"p{i}")
for i, y in enumerate([2.9, 1.4, -0.1, -1.6]):             # 4 AND -> g_i
    gate(logic.And, 0.6, y, inputs=2, inlabels=[f"a{i}", f"b{i}"], out=f"g{i}")

# ===================== CARRY GENERATOR (2x2) =====================
d.add(elm.Label().at((9.0, 10.8)).label(
    "Carry-look-ahead generator  (10 AND + 4 OR)", fontsize=12))
CX1, CX2 = 6.4, 12.6
# top row: c1 (left), c2 (right)
carry_cluster(CX1, 10.0, "c1",
              [["g0"], ["p0", "c0"]])
carry_cluster(CX2, 10.0, "c2",
              [["g1"], ["p1", "g0"], ["p1", "p0", "c0"]])
# bottom row: c3 (left), cout (right)
carry_cluster(CX1, 3.4, "c3",
              [["g2"], ["p2", "g1"], ["p2", "p1", "g0"], ["p2", "p1", "p0", "c0"]])
carry_cluster(CX2, 5.2, "cout",
              [["g3"], ["p3", "g2"], ["p3", "p2", "g1"],
               ["p3", "p2", "p1", "g0"], ["p3", "p2", "p1", "p0", "c0"]])

# ===================== SUM BLOCK =====================
d.add(elm.Label().at((21.0, 10.8)).label("Sum (4 gates)", fontsize=12))
cin_for = ["c0", "c1", "c2", "c3"]
for i, y in enumerate([9.2, 7.7, 6.2, 4.7]):
    gate(logic.Xor, 20.6, y, inlabels=[f"p{i}", cin_for[i]], out=f"s{i}")

# footer
d.add(elm.Label().at((9.0, -4.6)).label(
    "4-bit CLA, static CMOS - 26 gates total  "
    "(c0 = cin; p/g/c0 nets feed the carry ANDs).   "
    "Sameer Khan - VLSI Part I", fontsize=10, color="#444"))

out = os.path.join(BASE, "docs/figs/cla4_gate_diagram.png")
d.save(out, dpi=150)
print("wrote", out)
