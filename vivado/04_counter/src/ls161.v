`timescale 1ns / 1ps

module ls161 (
    input  wire       clk,
    input  wire       clear_n,
    input  wire       load_n,
    input  wire       enp,
    input  wire       ent,
    input  wire [3:0] data,
    output reg  [3:0] q = 4'd0,
    output wire       rco
);
    assign rco = ent && (q == 4'hf);

    always @(posedge clk or negedge clear_n) begin
        if (!clear_n)
            q <= 4'd0;
        else if (!load_n)
            q <= data;
        else if (enp && ent)
            q <= q + 1'b1;
    end
endmodule
