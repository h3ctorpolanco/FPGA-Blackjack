`timescale 1ns / 1ps

module tb_top_blackjack;

    // Inputs
    reg Clk = 0;
    reg reset = 0;
    reg btn_hit = 0;
    reg btn_stand = 0;
    reg [3:0] Bet_Switches = 4'b0010; // Default bet

    // Outputs
    wire win_led, lose_led, draw_led;
    wire hit_led, reset_led, stand_led;
    wire [2:0] state_led;
    wire [3:0] anode;
    wire [6:0] cathode;

    // Instantiate the DUT
    top_blackjack uut (
        .Clk(Clk),
        .reset(reset),
        .btn_hit(btn_hit),
        .btn_stand(btn_stand),
        .Bet_Switches(Bet_Switches),
        .win_led(win_led),
        .lose_led(lose_led),
        .draw_led(draw_led),
        .hit_led(hit_led),
        .reset_led(reset_led),
        .stand_led(stand_led),
        .state_led(state_led),
        .anode(anode),
        .cathode(cathode)
    );

    // Clock generation: 100 MHz
    always #5 Clk = ~Clk;

    initial begin
       
        // Initial state
        #20;
        reset = 1; #20; reset = 0; // Apply reset

        // Simulate betting phase
        #50;

        // Hit once
        btn_hit = 1; #10; btn_hit = 0; #100;

        // Hit again
        btn_hit = 1; #10; btn_hit = 0; #100;

        // Stand
        btn_stand = 1; #10; btn_stand = 0; #200;

        // Wait and finish
        #200;
        $finish;
    end

endmodule
