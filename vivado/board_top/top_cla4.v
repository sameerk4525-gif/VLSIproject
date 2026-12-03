`timescale 1ns/1ps
// Boolean Board top for cla4_reg

module top_cla4 #(
    parameter FAST_DIV = 50,
    parameter SLOW_DIV = 50000000
) (
    input         clk,
    input  [15:0] sw,
    output [15:0] led,
    output [7:0]  ja
);
    wire       fast_sq, slow_sq;
    wire       fast;
    wire [3:0] a, b;
    wire       cin;
    wire [3:0] sum;
    wire       cout;

    sq_div #(.N(FAST_DIV)) div_fast (.clk(clk), .q(fast_sq));
    sq_div #(.N(SLOW_DIV)) div_slow (.clk(clk), .q(slow_sq));

    // cin = 1 Hz square (SW14 down) or 1 MHz square (SW14 up)
    assign fast = sw[14];
    assign cin  = fast ? fast_sq : slow_sq;
    assign a    = sw[3:0];
    assign b    = sw[7:4];

    cla4_reg u_add (.clk(clk), .a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));

    assign led[3:0]   = sum;
    assign led[4]     = cout;
    assign led[7:5]   = 3'b000;
    assign led[8]     = cin;
    assign led[13:9]  = 5'b00000;
    assign led[14]    = fast;
    assign led[15]    = 1'b0;

    assign ja[0] = cin;
    assign ja[1] = sum[3];
    assign ja[2] = cout;
    assign ja[3] = fast_sq;
    assign ja[4] = sum[0];
    assign ja[5] = slow_sq;
    assign ja[6] = 1'b0;
    assign ja[7] = 1'b0;
endmodule
