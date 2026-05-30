`timescale 1ns / 1ps

module tb_random_num_gen;

    reg clock;
    reg [4:0] val_limit;
    wire [4:0] rnd;

    // Instantiate the module with default START_VAL
    random_num_gen uut (
        .clock(clock),
        .val_limit(val_limit),
        .rnd(rnd)
    );

    // Clock generation: toggles every 5 ns => 10 ns clock period
    initial begin
        clock = 0;
        forever #5 clock = ~clock;
    end

    // Test procedure
    initial begin

        val_limit = 10; // Set limit to 6 (so it should count 1 to 5 then wrap)
        #100;          // Run long enough to see wrapping behavior

        $finish;
    end

endmodule