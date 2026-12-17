`timescale 1ns / 1ps

module ls138 (
    input  wire       a2, a1, a0,
    input  wire       g1, g2a_n, g2b_n,
    output wire [7:0] y_n
);
    wire [2:0] address = {a2, a1, a0};
    assign y_n = (g1 && !g2a_n && !g2b_n) ? ~(8'b1 << address) : 8'hff;
endmodule

// Each output is the NAND of four active-low minterms, like the two 74LS20 gates.
module adder_minterms (
    input  wire [7:0] y_n,
    output wire       s,
    output wire       cout
);
    assign s = ~(y_n[1] & y_n[2] & y_n[4] & y_n[7]);
    assign cout = ~(y_n[3] & y_n[5] & y_n[6] & y_n[7]);
endmodule
