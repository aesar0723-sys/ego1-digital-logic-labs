`timescale 1ns / 1ps

module tb_flow;
    reg a, b, cin;
    wire s, cout;
    wire [4:0] gates;
    reg [1:0] expected_sum;
    integer i;

    flow_top dut (.a(a), .b(b), .cin(cin), .s(s), .cout(cout), .gates(gates));

    initial begin
        for (i = 0; i < 8; i = i + 1) begin
            {a, b, cin} = i[2:0];
            expected_sum = {1'b0, a} + {1'b0, b} + {1'b0, cin};
            #20;
            if ({cout, s} !== expected_sum ||
                gates !== {~(a ^ b), a ^ b, ~a, a | b, a & b})
                $fatal(1, "flow: incorrect adder or gates at input %03b", i[2:0]);
        end
        $display("PASS: flow and packaged NAND adder, all eight vectors");
        $finish;
    end
endmodule
