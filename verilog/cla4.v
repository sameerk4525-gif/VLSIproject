//======================================================================
// cla4.v : 4-bit Carry-Look-Ahead Adder (behavioural / dataflow)
// VLSI Design Course Project - Monsoon 2026, IIIT Hyderabad
//
// Definitions (from problem statement):
//   p_i = a_i XOR b_i          (propagate)
//   g_i = a_i AND b_i          (generate)
//   c_{i+1} = g_i + p_i.c_i    (carry)
//   S_i = p_i XOR c_i          (sum)
//
// The carries are produced by a true carry-look-ahead generator
// (flattened, NOT a ripple chain) so that all carries are available
// after a constant 2-3 gate delay independent of bit position.
//======================================================================
`timescale 1ns/1ps

module cla4 (
    input  wire [3:0] a,
    input  wire [3:0] b,
    input  wire       cin,     // c0
    output wire [3:0] sum,     // S3..S0
    output wire       cout,    // c4
    output wire [3:0] p_out,   // propagate (exported for P/G block view)
    output wire [3:0] g_out    // generate
);

    // ---- Propagate / Generate block ----
    wire [3:0] p = a ^ b;      // p_i = a_i XOR b_i
    wire [3:0] g = a & b;      // g_i = a_i AND b_i

    // ---- Carry-Look-Ahead generator (flattened expansion) ----
    wire c0 = cin;
    wire c1 = g[0] | (p[0] & c0);
    wire c2 = g[1] | (p[1] & g[0]) | (p[1] & p[0] & c0);
    wire c3 = g[2] | (p[2] & g[1]) | (p[2] & p[1] & g[0])
                   | (p[2] & p[1] & p[0] & c0);
    wire c4 = g[3] | (p[3] & g[2]) | (p[3] & p[2] & g[1])
                   | (p[3] & p[2] & p[1] & g[0])
                   | (p[3] & p[2] & p[1] & p[0] & c0);

    // ---- Sum block ----
    assign sum[0] = p[0] ^ c0;
    assign sum[1] = p[1] ^ c1;
    assign sum[2] = p[2] ^ c2;
    assign sum[3] = p[3] ^ c3;
    assign cout   = c4;

    assign p_out  = p;
    assign g_out  = g;

endmodule
