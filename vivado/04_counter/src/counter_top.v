`timescale 1ns / 1ps

module counter_top #(
    parameter integer COUNT_CYCLES = 100_000_000
) (
    input  wire clk,
    input  wire run,
    input  wire reset_btn,
    output wire [3:0] leds,
    output wire [6:0] seg0,
    output wire [3:0] digit0,
    output wire [3:0] digit1,
    output wire dp0
);
    (* ASYNC_REG = "TRUE" *) reg [1:0] run_sync = 2'b0;
    (* ASYNC_REG = "TRUE" *) reg [1:0] reset_sync = 2'b0;
    wire tick;
    wire [3:0] count;

    always @(posedge clk) begin
        run_sync <= {run_sync[0], run};
        reset_sync <= {reset_sync[0], reset_btn};
    end

    periodic_tick #(.PERIOD(COUNT_CYCLES)) timebase (
        .clk(clk), .restart(!run_sync[1] || reset_sync[1]), .tick(tick)
    );

    // On the sixth count edge, load 0 into the 74LS161 synchronously.
    wire load_n = !(tick && (count == 4'd5));
    ls161 counter (
        .clk(clk), .clear_n(!reset_sync[1]), .load_n(load_n),
        .enp(tick), .ent(1'b1), .data(4'd0), .q(count), .rco()
    );

    hex7seg display_digit (.value(count), .segments(seg0));
    assign leds = count;
    assign digit0 = 4'b0001;
    assign digit1 = 4'b0000;
    assign dp0 = 1'b0;
endmodule
