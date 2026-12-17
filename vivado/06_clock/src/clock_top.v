`timescale 1ns / 1ps

module clock_top #(
    parameter integer SECOND_CYCLES = 100_000_000,
    parameter integer SCAN_CYCLES = 25_000,
    parameter integer DEBOUNCE_CYCLES = 2_000_000
) (
    input  wire       clk,
    input  wire       hour_btn,
    input  wire       minute_btn,
    input  wire       reset_btn,
    output wire [6:0] seg0,
    output wire [6:0] seg1,
    output wire [3:0] digit0,
    output wire [3:0] digit1,
    output wire       dp0,
    output wire       dp1
);
    (* ASYNC_REG = "TRUE" *) reg [1:0] reset_sync = 2'b0;
    wire hour_step, minute_step, second_tick, next_digit;
    wire [7:0] hours, minutes, seconds;

    always @(posedge clk)
        reset_sync <= {reset_sync[0], reset_btn};

    button_press #(.STABLE_CYCLES(DEBOUNCE_CYCLES)) hour_key (
        .clk(clk), .raw_button(hour_btn), .pressed(hour_step)
    );
    button_press #(.STABLE_CYCLES(DEBOUNCE_CYCLES)) minute_key (
        .clk(clk), .raw_button(minute_btn), .pressed(minute_step)
    );
    periodic_tick #(.PERIOD(SECOND_CYCLES)) seconds_base (
        .clk(clk), .restart(reset_sync[1] || hour_step || minute_step), .tick(second_tick)
    );
    periodic_tick #(.PERIOD(SCAN_CYCLES)) scan_base (
        .clk(clk), .restart(1'b0), .tick(next_digit)
    );
    timekeeper time_bcd (
        .clk(clk), .reset(reset_sync[1]), .second_tick(second_tick),
        .hour_step(hour_step), .minute_step(minute_step),
        .hours(hours), .minutes(minutes), .seconds(seconds)
    );
    clock_display display_time (
        .clk(clk), .next_digit(next_digit), .hours(hours), .minutes(minutes), .seconds(seconds),
        .seg0(seg0), .seg1(seg1), .digit0(digit0), .digit1(digit1), .dp0(dp0), .dp1(dp1)
    );
endmodule
