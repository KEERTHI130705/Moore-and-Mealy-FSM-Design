// Mealy FSM: detects the sequence 1011 (overlapping allowed)
// Mealy = output depends on the present state AND the input.

module mealy_seq_detector (
    input  clk,
    input  rst,        // active-high reset
    input  din,        // serial input bit
    output detected    // 1 when 1011 is found
);

    // States
    parameter S0 = 2'd0;   // nothing matched
    parameter S1 = 2'd1;   // got 1
    parameter S2 = 2'd2;   // got 10
    parameter S3 = 2'd3;   // got 101

    reg [1:0] state, next_state;

    // Present state (sequential block)
    always @(posedge clk) begin
        if (rst)
            state <= S0;
        else
            state <= next_state;
    end

    // Next state (combinational block)
    always @(*) begin
        case (state)
            S0: if (din) next_state = S1; else next_state = S0;
            S1: if (din) next_state = S1; else next_state = S2;
            S2: if (din) next_state = S3; else next_state = S0;
            S3: if (din) next_state = S1; else next_state = S2;
            default: next_state = S0;
        endcase
    end

    // Output depends on state AND input
    assign detected = (state == S3) && din;

endmodule
