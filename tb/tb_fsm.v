`timescale 1ns/1ps
// Simple testbench for the Moore and Mealy 1011 detectors.

module tb_fsm;

    reg  clk, rst, din;
    wire moore_out, mealy_out;

    // Connect both FSMs to the same input
    moore_seq_detector moore (.clk(clk), .rst(rst), .din(din), .detected(moore_out));
    mealy_seq_detector mealy (.clk(clk), .rst(rst), .din(din), .detected(mealy_out));

    // Clock: period = 10 ns
    initial clk = 0;
    always #5 clk = ~clk;

    // Input stream (sent from left to right): 1011011001011
    reg [12:0] data = 13'b1011011001011;
    integer i;

    initial begin
        $dumpfile("fsm.vcd");
        $dumpvars(0, tb_fsm);

        // Apply reset
        rst = 1; din = 0;
        #20 rst = 0;

        // Send the bits one by one
        for (i = 12; i >= 0; i = i - 1) begin
            @(negedge clk);
            din = data[i];
            #1 $display("din = %b   mealy = %b   moore = %b", din, mealy_out, moore_out);
        end

        // One extra clock so the last Moore output can be seen
        @(negedge clk);
        din = 0;
        #1 $display("din = %b   mealy = %b   moore = %b", din, mealy_out, moore_out);

        $finish;
    end

endmodule
