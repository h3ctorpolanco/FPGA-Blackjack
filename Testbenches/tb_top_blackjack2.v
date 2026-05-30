`timescale 1ns / 1ps

module tb_top_blackjack;

    // Inputs
    reg Clk;
    reg Rst;
    reg Hit;
    reg Stand;

    // Outputs
    wire Win;
    wire Lose;
    wire Draw;
    wire [1:0] State_LED;
    wire [3:0] Anode_Activate;
    wire [6:0] LED_out;
    wire [4:0] user_score;
    wire [4:0] dealer_score;

    // Instantiate the Unit Under Test (UUT)
    top_blackjack uut (
        .Clk(Clk),
        .Rst(Rst),
        .Hit(Hit),
        .Stand(Stand),
        .Win(Win),
        .Lose(Lose),
        .Draw(Draw),
        .State_LED(State_LED),
        .Anode_Activate(Anode_Activate),
        .LED_out(LED_out),
        .user_score(user_score),
        .dealer_score(dealer_score)
    );

    // Clock generation
    initial Clk = 0;
    always #5 Clk = ~Clk;  // 100 MHz clock (10ns period)

    // Stimulus
    initial begin
        // Initialize inputs
        Rst = 1;
        Hit = 0;
        Stand = 0;
        
        #20;
        Rst = 0;

        // Simulate a Hit
        #50;
        Hit = 1;
        #10;
        Hit = 0;

        // Wait and then Stand
        #100;
        Stand = 1;
        #10;
        Stand = 0;

        // Wait for results
        #200;
        
        $finish;
    end

endmodule
