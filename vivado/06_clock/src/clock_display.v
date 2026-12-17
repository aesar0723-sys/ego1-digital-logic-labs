`timescale 1ns / 1ps

module clock_display (
    input  wire       clk,
    input  wire       next_digit,
    input  wire [7:0] hours,
    input  wire [7:0] minutes,
    input  wire [7:0] seconds,
    output wire [6:0] seg0,
    output wire [6:0] seg1,
    output reg  [3:0] digit0,
    output reg  [3:0] digit1,
    output wire       dp0,
    output wire       dp1
);
    reg [2:0] position = 3'd0;
    reg [3:0] numeral;
    wire [6:0] segments;

    always @(posedge clk) begin
        if (next_digit)
            position <= position + 3'd1;
    end

    always @* begin
        numeral = 4'd0;
        digit0 = 4'b0000;
        digit1 = 4'b0000;
        if (!next_digit) begin
            case (position)
                3'd0: begin numeral = hours[7:4];   digit0[0] = 1'b1; end
                3'd1: begin numeral = hours[3:0];   digit0[1] = 1'b1; end
                3'd2: begin numeral = minutes[7:4]; digit0[2] = 1'b1; end
                3'd3: begin numeral = minutes[3:0]; digit0[3] = 1'b1; end
                3'd4: begin numeral = seconds[7:4]; digit1[0] = 1'b1; end
                3'd5: begin numeral = seconds[3:0]; digit1[1] = 1'b1; end
                default: begin end
            endcase
        end
    end

    hex7seg decode (.value(numeral), .segments(segments));
    assign seg0 = |digit0 ? segments : 7'd0;
    assign seg1 = |digit1 ? segments : 7'd0;
    assign dp0 = digit0[1] | digit0[3];
    assign dp1 = 1'b0;
endmodule
