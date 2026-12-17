`timescale 1ns / 1ps

module tb_counter;
    reg clk = 1'b0;
    always #5 clk = ~clk;

    reg run = 1'b0, reset_btn = 1'b0;
    wire [3:0] leds, digit0, digit1;
    wire [6:0] seg0;
    wire dp0;
    reg clear_n = 1'b1, load_n = 1'b1, enp = 1'b0, ent = 1'b0;
    reg [3:0] data = 4'd0;
    wire [3:0] q;
    wire rco;
    integer i, cycle;

    counter_top #(.COUNT_CYCLES(4)) dut (
        .clk(clk), .run(run), .reset_btn(reset_btn), .leds(leds), .seg0(seg0),
        .digit0(digit0), .digit1(digit1), .dp0(dp0)
    );
    ls161 chip (.clk(clk), .clear_n(clear_n), .load_n(load_n), .enp(enp),
                .ent(ent), .data(data), .q(q), .rco(rco));

    task check_display(input integer expected);
        reg [6:0] pattern;
        begin
            case (expected)
                0: pattern = 7'h3f;
                1: pattern = 7'h06;
                2: pattern = 7'h5b;
                3: pattern = 7'h4f;
                4: pattern = 7'h66;
                5: pattern = 7'h6d;
                default: $fatal(1, "Bad expected display");
            endcase
            if (leds !== expected[3:0] || seg0 !== pattern ||
                {digit1, digit0, dp0} !== {8'b0000_0001, 1'b0})
                $fatal(1, "Expected display %0d, got leds=%0d seg=%h", expected, leds, seg0);
        end
    endtask

    initial begin
        @(negedge clk);
        data = 4'hf;
        load_n = 1'b0;
        #1;
        if (q !== 4'd0) $fatal(1, "Load must wait for a clock edge");
        @(negedge clk);
        if (q !== 4'hf || rco !== 1'b0) $fatal(1, "Load or ENT=0 failed");
        load_n = 1'b1;
        ent = 1'b1;
        @(negedge clk);
        if (q !== 4'hf || rco !== 1'b1) $fatal(1, "Hold or terminal carry failed");
        enp = 1'b1;
        @(negedge clk);
        if (q !== 4'd0 || rco !== 1'b0) $fatal(1, "Binary wrap failed");
        @(negedge clk);
        if (q !== 4'd1) $fatal(1, "Count failed");
        clear_n = 1'b0;
        #1;
        if (q !== 4'd0) $fatal(1, "Clear must work before next clock edge");

        @(negedge clk);
        check_display(0);
        run = 1'b1;
        repeat (2) @(negedge clk);
        for (i = 1; i <= 15; i = i + 1) begin
            for (cycle = 0; cycle < 3; cycle = cycle + 1) begin
                @(negedge clk);
                check_display((i-1) % 6);
            end
            @(negedge clk);
            check_display(i % 6);
        end
        run = 1'b0;
        repeat (12) @(negedge clk);
        check_display(3);
        reset_btn = 1'b1;
        repeat (4) @(negedge clk);
        check_display(0);
        $display("PASS: 74LS161 clear/load/count/hold/carry; modulo 6, pause and display");
        $finish;
    end
endmodule
