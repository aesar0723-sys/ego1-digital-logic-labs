`timescale 1ns / 1ps

// Synchronize a mechanical button and emit one pulse per stable press.
module button_press #(
    parameter integer STABLE_CYCLES = 2_000_000
) (
    input  wire clk,
    input  wire raw_button,
    output reg  pressed = 1'b0
);
    localparam integer WIDTH = STABLE_CYCLES <= 1 ? 1 : $clog2(STABLE_CYCLES);
    localparam [WIDTH-1:0] LAST = STABLE_CYCLES - 1;
    (* ASYNC_REG = "TRUE" *) reg [1:0] button_sync = 2'b0;
    reg level = 1'b0;
    reg [WIDTH-1:0] stable_count = 0;

    always @(posedge clk) begin
        button_sync <= {button_sync[0], raw_button};
        pressed <= 1'b0;
        if (button_sync[1] == level) begin
            stable_count <= 0;
        end else if (stable_count == LAST) begin
            level <= button_sync[1];
            stable_count <= 0;
            pressed <= button_sync[1];
        end else begin
            stable_count <= stable_count + 1'b1;
        end
    end
endmodule
