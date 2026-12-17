`timescale 1ns / 1ps

// Registered Mealy detector. A completed match can start the next one.
module seqdet_1101 (
    input  wire       clk,
    input  wire       reset,
    input  wire       sample,
    input  wire       serial_in,
    output reg        hit = 1'b0,
    output reg  [1:0] state = 2'd0
);
    localparam [1:0] EMPTY = 2'd0, HAVE_1 = 2'd1, HAVE_11 = 2'd2, HAVE_110 = 2'd3;

    always @(posedge clk) begin
        if (reset) begin
            state <= EMPTY;
            hit <= 1'b0;
        end else if (sample) begin
            hit <= (state == HAVE_110) && serial_in;
            case (state)
                EMPTY:    state <= serial_in ? HAVE_1  : EMPTY;
                HAVE_1:   state <= serial_in ? HAVE_11 : EMPTY;
                HAVE_11:  state <= serial_in ? HAVE_11 : HAVE_110;
                HAVE_110: state <= serial_in ? HAVE_1  : EMPTY;
                default:  state <= EMPTY;
            endcase
        end
    end
endmodule
