`timescale 1ns / 1ps

module tb_fsm;
    reg clk = 1'b0;
    always #5 clk = ~clk;

    reg zero_btn = 1'b0, one_btn = 1'b0, reset_btn = 1'b0;
    wire hit;
    wire [1:0] state;
    localparam [6:0] STREAM = 7'b1101101;
    localparam [6:0] HITS = 7'b0001001;

    reg core_reset = 1'b0, core_sample = 1'b0, core_x = 1'b0;
    wire core_hit;
    wire [1:0] core_state;
    reg [3:0] history;
    integer stream_value, i;

    fsm_top #(.DEBOUNCE_CYCLES(4)) dut (
        .clk(clk), .zero_btn(zero_btn), .one_btn(one_btn), .reset_btn(reset_btn),
        .hit(hit), .state(state)
    );
    seqdet_1101 core (.clk(clk), .reset(core_reset), .sample(core_sample),
                      .serial_in(core_x), .hit(core_hit), .state(core_state));

    initial begin
        @(negedge clk);
        one_btn = 1'b1;
        @(negedge clk);
        one_btn = 1'b0;
        repeat (10) @(negedge clk);
        if (state !== 2'd0 || hit !== 1'b0) $fatal(1, "Button bounce caused a sample");
        zero_btn = 1'b1;
        one_btn = 1'b1;
        repeat (13) @(negedge clk);
        if (state !== 2'd0 || hit !== 1'b0) $fatal(1, "Simultaneous pulses caused a sample");
        zero_btn = 1'b0;
        one_btn = 1'b0;
        repeat (9) @(negedge clk);
        for (i = 6; i >= 0; i = i - 1) begin
            zero_btn = !STREAM[i];
            one_btn = STREAM[i];
            repeat (13) @(negedge clk);
            if (hit !== HITS[i]) $fatal(1, "Board detector error at sample %0d", 7-i);
            zero_btn = 1'b0;
            one_btn = 1'b0;
            repeat (9) @(negedge clk);
            if (hit !== HITS[i]) $fatal(1, "Release must not change the detection result");
        end
        reset_btn = 1'b1;
        repeat (4) @(negedge clk);
        if (state !== 2'd0 || hit !== 1'b0) $fatal(1, "Board reset failed");

        for (stream_value = 0; stream_value < 256; stream_value = stream_value + 1) begin
            core_reset = 1'b1;
            core_sample = 1'b0;
            history = 0;
            @(negedge clk);
            core_reset = 1'b0;
            core_sample = 1'b1;
            for (i = 7; i >= 0; i = i - 1) begin
                core_x = stream_value[i];
                history = {history[2:0], core_x};
                @(negedge clk);
                if (core_hit !== (history == 4'b1101))
                    $fatal(1, "Mismatch at stream %08b, index %0d", stream_value[7:0], i);
            end
        end
        $display("PASS: 1101 overlap, all 256 eight-bit streams, debounce and reset");
        $finish;
    end
endmodule
