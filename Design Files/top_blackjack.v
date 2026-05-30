`timescale 1ns / 1ps

module top_blackjack(
    input Clk,
    input Reset,
    input Hit,
    input Stand,
    input [3:0] Bet_Switches,
    output Win,
    output Lose,
    output Draw,
    output Hit_LED,
    output Reset_LED,
    output Stand_LED,
    output [2:0] State_LED,
    output [7:0] Anode_Activate,
    output [6:0] LED_out,
    output [3:0] Bet_LED
);

    wire [4:0] user_score;
    wire [4:0] dealer_score;
    wire [15:0] total_credits;

    wire [6:0] user_seg_tens, user_seg_ones;
    wire [6:0] dealer_seg_tens, dealer_seg_ones;
    wire [6:0] cred_seg_ones, cred_seg_tens, cred_seg_hundreds, cred_seg_thousands;

    blackjack bj (
        .Clk(Clk),
        .Rst(Reset),
        .Hit(Hit),
        .Stand(Stand),
        .Bet_Switches(Bet_Switches),
        .Win(Win),
        .Lose(Lose),
        .Draw(Draw),
        .State_LED(State_LED),
        .Bet_LED(Bet_LED),
        .user_score(user_score),
        .dealer_score(dealer_score),
        .total_credits(total_credits)
    );

    // Convert scores to 7-segment codes
    BCD_display user_bcd (.value(user_score), .seg_tens(user_seg_tens), .seg_ones(user_seg_ones));
    BCD_display dealer_bcd (.value(dealer_score), .seg_tens(dealer_seg_tens), .seg_ones(dealer_seg_ones));
    BCD_display_4digit cred_bcd (
        .value(total_credits),
        .seg_thousands(cred_seg_thousands),
        .seg_hundreds(cred_seg_hundreds),
        .seg_tens(cred_seg_tens),
        .seg_ones(cred_seg_ones)
    );
    
    // Multiplexing state
    reg [2:0] mux_state = 0;
    reg [16:0] refresh_counter = 0;
    reg [7:0] anode_reg;
    reg [6:0] seg_out;
    always @(posedge Clk) begin
        refresh_counter <= refresh_counter + 1;
        mux_state <= refresh_counter[16:14];
    end

    // Anode control (active low)
    always @(*) begin
        if (Win)
        begin
            case (mux_state)
            3'd0: begin anode_reg = 8'b11111110; seg_out = 7'b1001000; end //N
            3'd1: begin anode_reg = 8'b11111101; seg_out = 7'b1111001; end //I
            3'd2: begin anode_reg = 8'b11111011; seg_out = 7'b1000001; end //W
            3'd3: begin anode_reg = 8'b11110111; seg_out = 7'b1000001; end //W
            3'd4: begin anode_reg = 8'b11101111; seg_out = dealer_seg_ones; end
            3'd5: begin anode_reg = 8'b11011111; seg_out = dealer_seg_tens; end
            3'd6: begin anode_reg = 8'b10111111; seg_out = user_seg_ones; end
            3'd7: begin anode_reg = 8'b01111111; seg_out = user_seg_tens; end
        endcase
        end else if (Lose) begin
        case (mux_state)
            3'd0: begin anode_reg = 8'b11111110; seg_out = 7'b0000110; end//E
            3'd1: begin anode_reg = 8'b11111101; seg_out = 7'b0010010; end//S
            3'd2: begin anode_reg = 8'b11111011; seg_out = 7'b1000000; end//O
            3'd3: begin anode_reg = 8'b11110111; seg_out = 7'b1000111; end//L
            3'd4: begin anode_reg = 8'b11101111; seg_out = dealer_seg_ones; end
            3'd5: begin anode_reg = 8'b11011111; seg_out = dealer_seg_tens; end
            3'd6: begin anode_reg = 8'b10111111; seg_out = user_seg_ones; end
            3'd7: begin anode_reg = 8'b01111111; seg_out = user_seg_tens; end
        endcase
        end else if (Draw) begin
        case (mux_state)
            3'd0: begin anode_reg = 8'b11111110; seg_out = 7'b0000110; end//E
            3'd1: begin anode_reg = 8'b11111101; seg_out = 7'b1111001; end//I
            3'd2: begin anode_reg = 8'b11111011; seg_out = 7'b1111000; end//T
            3'd3: begin anode_reg = 8'b11110111; seg_out = 7'b1111111; end//blank
            3'd4: begin anode_reg = 8'b11101111; seg_out = dealer_seg_ones; end
            3'd5: begin anode_reg = 8'b11011111; seg_out = dealer_seg_tens; end
            3'd6: begin anode_reg = 8'b10111111; seg_out = user_seg_ones; end
            3'd7: begin anode_reg = 8'b01111111; seg_out = user_seg_tens; end
        endcase
        end else
            case (mux_state)
            3'd0: begin anode_reg = 8'b11111110; seg_out = cred_seg_ones; end
            3'd1: begin anode_reg = 8'b11111101; seg_out = cred_seg_tens; end
            3'd2: begin anode_reg = 8'b11111011; seg_out = cred_seg_hundreds; end
            3'd3: begin anode_reg = 8'b11110111; seg_out = cred_seg_thousands; end
            3'd4: begin anode_reg = 8'b11101111; seg_out = dealer_seg_ones; end
            3'd5: begin anode_reg = 8'b11011111; seg_out = dealer_seg_tens; end
            3'd6: begin anode_reg = 8'b10111111; seg_out = user_seg_ones; end
            3'd7: begin anode_reg = 8'b01111111; seg_out = user_seg_tens; end
        endcase
        end

    assign Anode_Activate = anode_reg; // upper 4 off
    assign LED_out = seg_out;

    assign Hit_LED = Hit;
    assign Reset_LED = Reset;
    assign Stand_LED = Stand;

endmodule