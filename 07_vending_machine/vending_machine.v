// Vending Machine Controller FSM
// Accepts coins (5, 10, 20 units), dispenses Item A (15 units) or Item B (25 units), and provides exact change/refund

module vending_machine (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       coin_5,
    input  wire       coin_10,
    input  wire       coin_20,
    input  wire       select_a,      // Cost = 15
    input  wire       select_b,      // Cost = 25
    input  wire       cancel_refund, // Refund request
    output reg        dispense_a,
    output reg        dispense_b,
    output reg  [7:0] change_val,    // Exact change output
    output reg  [7:0] balance        // Current balance output
);

    localparam ITEM_A_COST = 8'd15;
    localparam ITEM_B_COST = 8'd25;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            balance    <= 8'd0;
            dispense_a <= 1'b0;
            dispense_b <= 1'b0;
            change_val <= 8'd0;
        end else begin
            // Default pulse outputs
            dispense_a <= 1'b0;
            dispense_b <= 1'b0;
            change_val <= 8'd0;

            // Coin Deposit handling
            if (coin_5)       balance <= balance + 8'd5;
            else if (coin_10) balance <= balance + 8'd10;
            else if (coin_20) balance <= balance + 8'd20;

            // Item Selection / Purchase Logic
            else if (select_a) begin
                if (balance >= ITEM_A_COST) begin
                    dispense_a <= 1'b1;
                    change_val <= balance - ITEM_A_COST;
                    balance    <= 8'd0;
                end
            end else if (select_b) begin
                if (balance >= ITEM_B_COST) begin
                    dispense_b <= 1'b1;
                    change_val <= balance - ITEM_B_COST;
                    balance    <= 8'd0;
                end
            end else if (cancel_refund) begin
                change_val <= balance;
                balance    <= 8'd0;
            end
        end
    end

endmodule
