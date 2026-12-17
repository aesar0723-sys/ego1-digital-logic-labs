`timescale 1ns / 1ps

module tb_clock;
    reg clk = 1'b0;
    always #5 clk = ~clk;

    reg reset = 1'b0, tick = 1'b0, add_hour = 1'b0, add_minute = 1'b0;
    wire [7:0] hours, minutes, seconds;
    reg scan_next = 1'b0;
    wire [6:0] seg0, seg1;
    wire [3:0] digit0, digit1;
    wire dp0, dp1;
    reg board_hour = 1'b0, board_minute = 1'b0, board_reset = 1'b1;
    integer second_of_day, slot, seen_slots;
    reg [7:0] expected_digit;
    reg [6:0] expected_segments;

    timekeeper counter (.clk(clk), .reset(reset), .second_tick(tick),
                        .hour_step(add_hour), .minute_step(add_minute),
                        .hours(hours), .minutes(minutes), .seconds(seconds));
    clock_display scan (.clk(clk), .next_digit(scan_next),
                        .hours(8'h12), .minutes(8'h34), .seconds(8'h56),
                        .seg0(seg0), .seg1(seg1), .digit0(digit0), .digit1(digit1),
                        .dp0(dp0), .dp1(dp1));
    clock_top #(.SECOND_CYCLES(100), .SCAN_CYCLES(4), .DEBOUNCE_CYCLES(4)) board (
        .clk(clk), .hour_btn(board_hour), .minute_btn(board_minute), .reset_btn(board_reset),
        .seg0(), .seg1(), .digit0(), .digit1(), .dp0(), .dp1()
    );

    function automatic [7:0] bcd(input integer value);
        bcd = ((value / 10) << 4) | (value % 10);
    endfunction

    initial begin
        @(negedge clk);
        for (slot = 0; slot < 8; slot = slot + 1) begin
            expected_digit = slot < 6 ? (8'b1 << slot) : 8'd0;
            case (slot)
                0: expected_segments = 7'h06;
                1: expected_segments = 7'h5b;
                2: expected_segments = 7'h4f;
                3: expected_segments = 7'h66;
                4: expected_segments = 7'h6d;
                5: expected_segments = 7'h7d;
                default: expected_segments = 7'h00;
            endcase
            if ({digit1, digit0} !== expected_digit ||
                seg0 !== (slot < 4 ? expected_segments : 7'd0) ||
                seg1 !== (slot >= 4 ? expected_segments : 7'd0) ||
                dp0 !== (slot == 1 || slot == 3) || dp1 !== 1'b0)
                $fatal(1, "Wrong board output for display slot %0d", slot);
            scan_next = 1'b1;
            #1;
            if ({digit1, digit0} !== 8'd0) $fatal(1, "No blanking between positions");
            @(negedge clk);
            scan_next = 1'b0;
            #1;
        end
        @(negedge clk);
        if ({digit1, digit0} !== 8'b1) $fatal(1, "Display scan did not wrap");
        seen_slots = 0;
        repeat (32) begin
            @(negedge clk);
            seen_slots = seen_slots | {board.digit1, board.digit0};
        end
        if (seen_slots != 63) $fatal(1, "Board scanner did not select exactly six digits");
        board_reset = 1'b0;
        repeat (5) @(negedge clk);
        board_hour = 1'b1;
        repeat (25) @(negedge clk);
        board_hour = 1'b0;
        repeat (8) @(negedge clk);
        board_minute = 1'b1;
        repeat (25) @(negedge clk);
        board_minute = 1'b0;
        repeat (8) @(negedge clk);
        if ({board.hours, board.minutes, board.seconds} !== 24'h010100)
            $fatal(1, "Board hour/minute buttons did not advance exactly once");
        repeat (100) @(negedge clk);
        if ({board.hours, board.minutes, board.seconds} !== 24'h010101)
            $fatal(1, "Board second timebase failed");
        board_reset = 1'b1;
        repeat (5) @(negedge clk);
        if ({board.hours, board.minutes, board.seconds} !== 24'd0)
            $fatal(1, "Board reset failed");

        for (second_of_day = 0; second_of_day < 86400; second_of_day = second_of_day + 1) begin
            if (hours   !== bcd(second_of_day / 3600) ||
                minutes !== bcd((second_of_day / 60) % 60) ||
                seconds !== bcd(second_of_day % 60))
                $fatal(1, "Clock disagrees at second %0d", second_of_day);
            tick = 1'b1;
            @(negedge clk);
        end
        if ({hours, minutes, seconds} !== 24'd0) $fatal(1, "Midnight wrap failed");
        add_hour = 1'b1;
        add_minute = 1'b1;
        @(negedge clk);
        if ({hours, minutes, seconds} !== 24'h010100) $fatal(1, "Adjustment must take priority over tick");
        reset = 1'b1;
        @(negedge clk);
        if ({hours, minutes, seconds} !== 24'd0) $fatal(1, "Reset must take priority over adjustment");
        tick = 1'b0;
        reset = 1'b0;
        repeat (24) @(negedge clk);
        if ({hours, minutes, seconds} !== 24'h002400) $fatal(1, "Manual hour wrap failed");
        add_hour = 1'b0;
        repeat (36) @(negedge clk);
        if ({hours, minutes, seconds} !== 24'd0) $fatal(1, "Manual minute wrap failed");
        $display("PASS: entire 24-hour cycle, midnight, eight scan positions, buttons and manual adjustment");
        $finish;
    end
endmodule
