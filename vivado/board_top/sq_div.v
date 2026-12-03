`timescale 1ns/1ps
// square wave from clk, toggles every N clock cycles

module sq_div #(parameter N = 50) (
    input      clk,
    output reg q
);
    reg [31:0] cnt;

    initial begin
        cnt = 0;
        q   = 1'b0;
    end

    always @(posedge clk) begin
        if (cnt == N - 1) begin
            cnt <= 0;
            q   <= ~q;
        end else
            cnt <= cnt + 1;
    end
endmodule
