`timescale 1ns / 1ps

module timekeeper (
    input  wire       clk,
    input  wire       reset,
    input  wire       second_tick,
    input  wire       hour_step,
    input  wire       minute_step,
    output reg  [7:0] hours   = 8'h00,
    output reg  [7:0] minutes = 8'h00,
    output reg  [7:0] seconds = 8'h00
);
    // Packed BCD makes the tens and units digits directly available to the display.
    function [7:0] inc_60(input [7:0] value);
        begin
            if (value == 8'h59)
                inc_60 = 8'h00;
            else if (value[3:0] == 4'd9)
                inc_60 = {value[7:4] + 4'd1, 4'd0};
            else
                inc_60 = value + 8'd1;
        end
    endfunction

    function [7:0] inc_24(input [7:0] value);
        begin
            if (value == 8'h23)
                inc_24 = 8'h00;
            else if (value[3:0] == 4'd9)
                inc_24 = {value[7:4] + 4'd1, 4'd0};
            else
                inc_24 = value + 8'd1;
        end
    endfunction

    always @(posedge clk) begin
        if (reset) begin
            hours   <= 8'h00;
            minutes <= 8'h00;
            seconds <= 8'h00;
        end else if (hour_step || minute_step) begin
            if (hour_step)   hours   <= inc_24(hours);
            if (minute_step) minutes <= inc_60(minutes);
        end else if (second_tick) begin
            seconds <= inc_60(seconds);
            if (seconds == 8'h59) begin
                minutes <= inc_60(minutes);
                if (minutes == 8'h59)
                    hours <= inc_24(hours);
            end
        end
    end
endmodule
