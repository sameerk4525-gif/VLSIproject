//======================================================================
// cla4_gate.v : Gate-level (structural) 4-bit CLA
// Hand-mapped to Verilog primitive gates -> represents the post-synthesis
// netlist. Used for (a) gate-level functional verification and
// (b) gate/area counting for the post-synthesis report.
//
// Gate tally (per 4-bit CLA):
//   P/G block : 4 XOR (p_i) + 4 AND (g_i)                        =  8
//   Carry gen : c1: 1 AND,1 OR
//               c2: AND2,AND3 + OR3                 (2 AND,1 OR of fan-in3)
//               c3: AND2,AND3,AND4 + OR4
//               c4: AND2,AND3,AND4,AND5 + OR5
//   Sum block : 4 XOR (S_i = p_i XOR c_i)                        =  4
// (fan-in counted as multi-input primitives; a real cell library
//  decomposes >2 input gates, see report.)
//======================================================================
`timescale 1ns/1ps

module cla4_gate (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,
    output wire [3:0] sum,
    output wire       cout
);
    wire [3:0] p, g;
    wire c1, c2, c3;

    // --- P/G block ---
    xor (p[0], a[0], b[0]);
    xor (p[1], a[1], b[1]);
    xor (p[2], a[2], b[2]);
    xor (p[3], a[3], b[3]);
    and (g[0], a[0], b[0]);
    and (g[1], a[1], b[1]);
    and (g[2], a[2], b[2]);
    and (g[3], a[3], b[3]);

    // --- Carry-look-ahead generator ---
    // c1 = g0 + p0.cin
    wire t_p0c;
    and (t_p0c, p[0], cin);
    or  (c1, g[0], t_p0c);

    // c2 = g1 + p1.g0 + p1.p0.cin
    wire t_p1g0, t_p1p0c;
    and (t_p1g0, p[1], g[0]);
    and (t_p1p0c, p[1], p[0], cin);
    or  (c2, g[1], t_p1g0, t_p1p0c);

    // c3 = g2 + p2.g1 + p2.p1.g0 + p2.p1.p0.cin
    wire t_p2g1, t_p2p1g0, t_p2p1p0c;
    and (t_p2g1, p[2], g[1]);
    and (t_p2p1g0, p[2], p[1], g[0]);
    and (t_p2p1p0c, p[2], p[1], p[0], cin);
    or  (c3, g[2], t_p2g1, t_p2p1g0, t_p2p1p0c);

    // c4 = g3 + p3.g2 + p3.p2.g1 + p3.p2.p1.g0 + p3.p2.p1.p0.cin
    wire t_p3g2, t_p3p2g1, t_p3p2p1g0, t_p3p2p1p0c;
    and (t_p3g2, p[3], g[2]);
    and (t_p3p2g1, p[3], p[2], g[1]);
    and (t_p3p2p1g0, p[3], p[2], p[1], g[0]);
    and (t_p3p2p1p0c, p[3], p[2], p[1], p[0], cin);
    or  (cout, g[3], t_p3g2, t_p3p2g1, t_p3p2p1g0, t_p3p2p1p0c);

    // --- Sum block ---
    xor (sum[0], p[0], cin);
    xor (sum[1], p[1], c1);
    xor (sum[2], p[2], c2);
    xor (sum[3], p[3], c3);

endmodule
