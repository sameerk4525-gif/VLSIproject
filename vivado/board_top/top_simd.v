`timescale 1ns/1ps
// Boolean Board top for simd_adder8_reg

module top_simd #(
    parameter FAST_DIV = 50,
    parameter SLOW_DIV = 50000000,
    parameter BTN_SAMPLE = 1000000
) (
    input         clk,
    input  [15:0] sw,
    input  [3:0]  btn,
    output [15:0] led,
    output [7:0]  ja
);
    wire       fast_sq, slow_sq;
    wire       mode, fast;
    wire [7:0] a, b;
    wire       cin;
    wire [7:0] sum;
    wire       cout, cout_lo;

    sq_div #(.N(FAST_DIV)) div_fast (.clk(clk), .q(fast_sq));
    sq_div #(.N(SLOW_DIV)) div_slow (.clk(clk), .q(slow_sq));

    btn_toggle #(.SAMPLE(BTN_SAMPLE)) t_mode (.clk(clk), .btn(btn[1]), .state(mode));
    btn_toggle #(.SAMPLE(BTN_SAMPLE)) t_fast (.clk(clk), .btn(btn[3]), .state(fast));

    // cin = 1 Hz square, BTN3 toggles to 1 MHz
    assign cin = fast ? fast_sq : slow_sq;
    assign a   = sw[7:0];
    assign b   = sw[15:8];

    simd_adder8_reg u_add (
        .clk(clk), .a(a), .b(b), .cin(cin), .simd_mode(mode),
        .sum(sum), .cout(cout), .cout_lo(cout_lo)
    );

    assign led[7:0]   = sum;
    assign led[8]     = cout;
    assign led[9]     = cout_lo;
    assign led[10]    = cin;
    assign led[12:11] = 2'b00;
    assign led[13]    = fast;
    assign led[14]    = 1'b0;
    assign led[15]    = mode;

    assign ja[0] = cin;
    assign ja[1] = sum[7];
    assign ja[2] = cout;
    assign ja[3] = fast_sq;
    assign ja[4] = sum[3];
    assign ja[5] = cout_lo;
    assign ja[6] = mode;
    assign ja[7] = slow_sq;
endmodule
