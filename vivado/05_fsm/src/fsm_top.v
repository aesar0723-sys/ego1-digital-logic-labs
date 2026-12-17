`timescale 1ns / 1ps

module fsm_top #(
    parameter integer DEBOUNCE_CYCLES = 2_000_000
) (
    input  wire       clk,
    input  wire       zero_btn,
    input  wire       one_btn,
    input  wire       reset_btn,
    output wire       hit,
    output wire [1:0] state
);
    (* ASYNC_REG = "TRUE" *) reg [1:0] reset_sync = 2'b0;
    wire sample_zero, sample_one;

    always @(posedge clk)
        reset_sync <= {reset_sync[0], reset_btn};

    button_press #(.STABLE_CYCLES(DEBOUNCE_CYCLES)) key_zero (
        .clk(clk), .raw_button(zero_btn), .pressed(sample_zero)
    );
    button_press #(.STABLE_CYCLES(DEBOUNCE_CYCLES)) key_one (
        .clk(clk), .raw_button(one_btn), .pressed(sample_one)
    );
    seqdet_1101 detector (
        .clk(clk), .reset(reset_sync[1]), .sample(sample_zero ^ sample_one),
        .serial_in(sample_one), .hit(hit), .state(state)
    );
endmodule
