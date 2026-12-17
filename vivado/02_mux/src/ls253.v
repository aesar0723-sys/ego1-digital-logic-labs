`timescale 1ns / 1ps

// Two noninverting four-input selectors with shared address and separate enables.
module ls253 (
    input  wire [1:0] select_ab,
    input  wire [3:0] sum_inputs,
    input  wire [3:0] carry_inputs,
    input  wire       sum_enable_n,
    input  wire       carry_enable_n,
    output wire       sum_y,
    output wire       carry_y
);
    assign sum_y = sum_enable_n ? 1'bz : sum_inputs[select_ab];
    assign carry_y = carry_enable_n ? 1'bz : carry_inputs[select_ab];
endmodule

module adder_mux_inputs (
    input  wire       a,
    input  wire       b,
    input  wire       cin,
    output wire [1:0] select_ab,
    output wire [3:0] sum_inputs,
    output wire [3:0] carry_inputs
);
    assign select_ab = {a, b};
    // Vector indices 0 to 3 correspond to AB = 00, 01, 10, 11.
    assign sum_inputs = {cin, ~cin, ~cin, cin};
    assign carry_inputs = {1'b1, cin, cin, 1'b0};
endmodule
