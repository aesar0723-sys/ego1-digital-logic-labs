`timescale 1ns / 1ps

module tb_decoder;
    reg a, b, cin;
    wire s, cout;
    reg [2:0] address, enables;
    wire [7:0] y_n;
    reg [1:0] expected_sum;
    integer i, j;

    decoder_adder_wrapper dut (.a(a), .b(b), .cin(cin), .s(s), .cout(cout));
    ls138 chip (.a2(address[2]), .a1(address[1]), .a0(address[0]),
                .g1(enables[2]), .g2a_n(enables[1]), .g2b_n(enables[0]), .y_n(y_n));

    initial begin
        for (i = 0; i < 8; i = i + 1) begin
            {a, b, cin} = i[2:0];
            expected_sum = {1'b0, a} + {1'b0, b} + {1'b0, cin};
            #20;
            if ({cout, s} !== expected_sum)
                $fatal(1, "decoder adder: incorrect output at input %03b", i[2:0]);
            address = i[2:0];
            for (j = 0; j < 8; j = j + 1) begin
                enables = j[2:0];
                #20;
                if (y_n !== ((j == 4) ? ~(8'b1 << i) : 8'hff))
                    $fatal(1, "74LS138: address %0d, enables %03b", i, enables);
            end
        end
        $display("PASS: decoder adder, addresses and all 74LS138 enables");
        $finish;
    end
endmodule
