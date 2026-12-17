`timescale 1ns / 1ps

module tb_mux;
    reg a, b, cin;
    wire s, cout;
    reg [1:0] select_ab, disabled;
    localparam [3:0] SUM_DATA = 4'b1010, CARRY_DATA = 4'b1100;
    wire sum_y, carry_y;
    reg [1:0] expected_sum;
    integer i, j;

    mux_adder_wrapper dut (.a(a), .b(b), .cin(cin), .s(s), .cout(cout));
    ls253 chip (.select_ab(select_ab), .sum_inputs(SUM_DATA), .carry_inputs(CARRY_DATA),
                .sum_enable_n(disabled[0]), .carry_enable_n(disabled[1]),
                .sum_y(sum_y), .carry_y(carry_y));

    initial begin
        for (i = 0; i < 8; i = i + 1) begin
            {a, b, cin} = i[2:0];
            expected_sum = {1'b0, a} + {1'b0, b} + {1'b0, cin};
            #20;
            if ({cout, s} !== expected_sum)
                $fatal(1, "mux adder: incorrect output at input %03b", i[2:0]);
        end
        for (i = 0; i < 4; i = i + 1) begin
            select_ab = i[1:0];
            for (j = 0; j < 4; j = j + 1) begin
                disabled = j[1:0];
                #20;
                if (sum_y !== (disabled[0] ? 1'bz : SUM_DATA[i]) ||
                    carry_y !== (disabled[1] ? 1'bz : CARRY_DATA[i]))
                    $fatal(1, "74LS253: address %0d, disables %02b", i, disabled);
            end
        end
        $display("PASS: mux adder, addresses and independent 74LS253 enables");
        $finish;
    end
endmodule
