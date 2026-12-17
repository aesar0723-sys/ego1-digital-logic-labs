`timescale 1ns / 1ps

// One enable per PERIOD cycles of clk. Restart begins a full period again.
module periodic_tick #(
    parameter integer PERIOD = 100_000_000
) (
    input  wire clk,
    input  wire restart,
    output wire tick
);
    localparam integer WIDTH = PERIOD <= 1 ? 1 : $clog2(PERIOD);
    localparam [WIDTH-1:0] LAST = PERIOD - 1;
    reg [WIDTH-1:0] divider = 0;

    assign tick = !restart && (divider == LAST);

    always @(posedge clk) begin
        if (restart || tick)
            divider <= 0;
        else
            divider <= divider + 1'b1;
    end
endmodule
