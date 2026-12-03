`timescale 1ns/1ps
// push button -> on/off toggle (sampled every SAMPLE cycles for debounce)

module btn_toggle #(parameter SAMPLE = 1000000) (
    input      clk,
    input      btn,
    output reg state
);
    reg [31:0] cnt;
    reg        b_sync, b_now, b_last;

    initial begin
        cnt    = 0;
        b_sync = 1'b0;
        b_now  = 1'b0;
        b_last = 1'b0;
        state  = 1'b0;
    end

    always @(posedge clk) begin
        b_sync <= btn;
        if (cnt == SAMPLE - 1) begin
            cnt    <= 0;
            b_now  <= b_sync;
            b_last <= b_now;
            if (b_now && !b_last)
                state <= ~state;
        end else
            cnt <= cnt + 1;
    end
endmodule
