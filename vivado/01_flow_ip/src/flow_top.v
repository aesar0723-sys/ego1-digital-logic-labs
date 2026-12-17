`timescale 1ns / 1ps

module flow_top (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire s,
    output wire cout,
    output wire [4:0] gates
);
    nand_adder_wrapper adder (.a(a), .b(b), .cin(cin), .s(s), .cout(cout));

    assign gates[0] = a & b;
    assign gates[1] = a | b;
    assign gates[2] = ~a;
    assign gates[3] = a ^ b;
    assign gates[4] = ~(a ^ b);
endmodule
