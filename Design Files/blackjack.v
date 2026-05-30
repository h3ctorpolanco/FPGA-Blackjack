`timescale 1ns / 1ps

module blackjack(
    input Clk,
    input Rst,
    input Hit,
    input Stand,
    input [3:0] Bet_Switches,
    output Win,
    output Lose,
    output Draw,
    output [2:0] State_LED,
    output [4:0] user_score,
    output [4:0] dealer_score,
    output [15:0] total_credits,
    output [3:0] Bet_LED
);

    parameter C_SIZE = 3;

    localparam [C_SIZE-1:0]
        initState    = 3'b000,
        bettingState = 3'b001,
        userState    = 3'b010,
        dealerState  = 3'b011,
        scoreState   = 3'b100;

    reg [C_SIZE-1:0] cur_state = initState;
    reg [C_SIZE-1:0] next_state = initState;
    reg [C_SIZE-1:0] prev_state = initState;

    reg win_reg, lose_reg, draw_reg;

    reg hit_before, hit_after = 1'b0, hit_pulse;
    reg stand_before, stand_after = 1'b0, stand_pulse;
    reg rst_before, rst_after = 1'b0, rst_pulse;

    reg [26:0] delay_counter = 0;
    reg [26:0] score_delay_counter = 0;
    reg score_processed = 0;

    integer dealer_score;
    integer user_score;
    reg ace_used = 0;

    reg [15:0] total_credits_reg = 1000;
    reg [15:0] total_credits_display = 1000;
    reg [15:0] bet_amount = 0;
    reg update_display = 0;

    wire rst_reg, hit_reg, stand_reg;
    Debounce_top db_rst(Rst, Clk, rst_reg);
    Debounce_top db_hit(Hit, Clk, hit_reg);
    Debounce_top db_stand(Stand, Clk, stand_reg);

    wire [4:0] user_score_wire, dealer_score_wire, user_rand_inc, dealer_rand_inc;
    random_num_gen #(.START_VAL(8))  rand_user(.clock(Clk), .val_limit(10), .rnd(user_score_wire));
    random_num_gen2 #(.START_VAL(6)) rand_dealer(.clock(Clk), .val_limit(10), .rnd(dealer_score_wire));
    random_num_gen #(.START_VAL(5))  rand_user_inc(.clock(Clk), .val_limit(10), .rnd(user_rand_inc));
    random_num_gen #(.START_VAL(4))  rand_dealer_inc(.clock(Clk), .val_limit(10), .rnd(dealer_rand_inc));

    // Button pulse detection
    always @(posedge Clk) begin
        hit_before <= hit_reg;
        hit_after  <= hit_before;
        hit_pulse  <= (hit_before != hit_after && hit_before);

        stand_before <= stand_reg;
        stand_after  <= stand_before;
        stand_pulse  <= (stand_before != stand_after && stand_before);

        rst_before <= rst_reg;
        rst_after  <= rst_before;
        rst_pulse  <= (rst_before != rst_after && rst_before);
    end

    // FSM state update
    always @(posedge Clk) begin
        if (rst_pulse) begin
            cur_state <= initState;
            prev_state <= initState;
        end else begin
            if (cur_state != next_state)
                prev_state <= cur_state;
            cur_state <= next_state;
        end
    end

    // FSM next state logic
    always @(*) begin
        next_state = cur_state;
        case (cur_state)
            initState:
                if (user_score_wire > 0 && dealer_score_wire > 0)
                    next_state = bettingState;

            bettingState:
                if (cur_state == bettingState && prev_state == initState && hit_pulse && bet_amount > 0)
                    next_state = userState;

            userState:
                if ((stand_pulse && user_score >= 16) || user_score >= 21 || dealer_score == 21)
                    next_state = dealerState;

            dealerState:
                if (dealer_score >= 17 || user_score >= 21)
                    next_state = scoreState;

            scoreState:
                if (score_processed && score_delay_counter >= 100_000_000)
                    next_state = initState;
        endcase
    end

    // FSM behavior
    always @(posedge Clk) begin
        update_display <= 0;

        case (cur_state)
            initState: begin
                if (rst_pulse) begin
                    total_credits_reg <= 1000;
                    total_credits_display <= 1000;
                end

                user_score <= user_score_wire;
                dealer_score <= dealer_score_wire;
                win_reg <= 0; lose_reg <= 0; draw_reg <= 0;
                ace_used <= 0;
                delay_counter <= 0;
                bet_amount <= 0;
                score_processed <= 0;
                score_delay_counter <= 0;

                if (total_credits_reg == 0 || total_credits_reg > 9999)
                    total_credits_reg <= 1000;

                update_display <= 1;
            end

            bettingState: begin
                if (hit_pulse && bet_amount == 0 && Bet_Switches > 0 && (Bet_Switches * 100 <= total_credits_reg)) begin
                    bet_amount <= Bet_Switches * 100;
                    total_credits_reg <= total_credits_reg - (Bet_Switches * 100);
                    update_display <= 1;
                end
            end

            userState: begin
                if (hit_pulse && user_score < 21) begin
                    if (user_rand_inc == 1 && !ace_used && user_score + 11 <= 21) begin
                        user_score <= user_score + 11;
                        ace_used <= 1;
                    end else begin
                        user_score <= user_score + user_rand_inc;
                    end
                end
            end

            dealerState: begin
                if (delay_counter < 100_000_000)
                    delay_counter <= delay_counter + 1;
                else begin
                    delay_counter <= 0;
                    dealer_score <= dealer_score + dealer_rand_inc;
                end
            end

            scoreState: begin
                if (!score_processed) begin
                    if ((user_score < dealer_score && dealer_score <= 21) || user_score > 21) begin
                        win_reg <= 0;
                        lose_reg <= 1;
                        draw_reg <= 0;
                        // no refund
                    end else if ((user_score > dealer_score && user_score <= 21) || dealer_score > 21) begin
                        win_reg <= 1;
                        lose_reg <= 0;
                        draw_reg <= 0;
                        total_credits_reg <= total_credits_reg + (bet_amount << 1); // *2
                    end else begin
                        win_reg <= 0;
                        lose_reg <= 0;
                        draw_reg <= 1;
                        total_credits_reg <= total_credits_reg + bet_amount;
                    end
                    bet_amount <= 0;
                    score_processed <= 1;
                    score_delay_counter <= 0;
                    update_display <= 1;
                end else if (score_delay_counter < 140_000_000) begin
                    score_delay_counter <= score_delay_counter + 1;
                end
                if (delay_counter < 130_000_000)
                    delay_counter <= delay_counter + 1;
                else
                    delay_counter <= 0;
            end
        endcase

        if (update_display)
            total_credits_display <= total_credits_reg;
    end

    assign Win = win_reg;
    assign Lose = lose_reg;
    assign Draw = draw_reg;
    assign State_LED = cur_state;
    assign total_credits = total_credits_display;
    assign Bet_LED = Bet_Switches;

endmodule