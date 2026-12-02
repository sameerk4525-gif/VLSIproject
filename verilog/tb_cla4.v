//======================================================================
// tb_cla4.v : EXHAUSTIVE testbench for the 4-bit CLA
// Drives all 2^9 = 512 input combinations (a,b in 0..15, cin in 0..1)
// and checks BOTH the behavioural (cla4) and gate-level (cla4_gate)
// DUTs against the golden reference  {cout,sum} = a + b + cin.
//======================================================================
`timescale 1ns/1ps
module tb_cla4;
    reg  [3:0] a, b;
    reg        cin;

    wire [3:0] sum_b, sum_g;
    wire       cout_b, cout_g;
    wire [3:0] p_b, g_b;

    integer errors = 0;
    integer i;
    reg [4:0] golden;

    cla4      DUT_B (.a(a),.b(b),.cin(cin),.sum(sum_b),.cout(cout_b),
                     .p_out(p_b),.g_out(g_b));
    cla4_gate DUT_G (.a(a),.b(b),.cin(cin),.sum(sum_g),.cout(cout_g));

    initial begin
        $dumpfile("cla4.vcd");
        $dumpvars(0, tb_cla4);
        for (i = 0; i < 512; i = i + 1) begin
            {a, b, cin} = i[8:0];
            #5;
            golden = a + b + cin;         // 5-bit reference
            if ({cout_b, sum_b} !== golden) begin
                errors = errors + 1;
                $display("BEHAV MISMATCH a=%0d b=%0d cin=%0d : got {%b,%b} exp %b",
                          a,b,cin,cout_b,sum_b,golden);
            end
            if ({cout_g, sum_g} !== golden) begin
                errors = errors + 1;
                $display("GATE  MISMATCH a=%0d b=%0d cin=%0d : got {%b,%b} exp %b",
                          a,b,cin,cout_g,sum_g,golden);
            end
            #5;
        end
        if (errors == 0)
            $display("PASS: cla4 (behav + gate) verified over all 512 vectors.");
        else
            $display("FAIL: %0d mismatches.", errors);
        $finish;
    end
endmodule
