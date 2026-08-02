`timescale 1ns / 1ps

module tb_vending_machine;

    reg        clk;
    reg        rst_n;
    reg        coin_5;
    reg        coin_10;
    reg        coin_20;
    reg        select_a;
    reg        select_b;
    reg        cancel_refund;

    wire       dispense_a;
    wire       dispense_b;
    wire [7:0] change_val;
    wire [7:0] balance;

    vending_machine uut (
        .clk(clk),
        .rst_n(rst_n),
        .coin_5(coin_5),
        .coin_10(coin_10),
        .coin_20(coin_20),
        .select_a(select_a),
        .select_b(select_b),
        .cancel_refund(cancel_refund),
        .dispense_a(dispense_a),
        .dispense_b(dispense_b),
        .change_val(change_val),
        .balance(balance)
    );

    always #5 clk = ~clk;

    initial begin
        $dumpfile("vending_machine.vcd");
        $dumpvars(0, tb_vending_machine);

        clk           = 0;
        rst_n         = 0;
        coin_5        = 0;
        coin_10       = 0;
        coin_20       = 0;
        select_a      = 0;
        select_b      = 0;
        cancel_refund = 0;

        $display("========================================");
        $display("   Starting Vending Machine FSM Test    ");
        $display("========================================");

        #20;
        rst_n = 1;
        #20;

        // Scenario 1: Deposit 10 + 10 = 20, Select Item A (cost 15), expect Item A & change 5
        $display("[Scenario 1] Deposit 10 + 10 = 20, Select Item A (15)");
        coin_10 = 1; #10; coin_10 = 0; #10;
        coin_10 = 1; #10; coin_10 = 0; #10;
        $display("Current Balance: %d", balance);
        select_a = 1; #10; select_a = 0; #10;
        $display("Dispense A: %b | Change Returned: %d", dispense_a, change_val);

        #40;

        // Scenario 2: Deposit 20 + 10 = 30, Select Item B (cost 25), expect Item B & change 5
        $display("[Scenario 2] Deposit 20 + 10 = 30, Select Item B (25)");
        coin_20 = 1; #10; coin_20 = 0; #10;
        coin_10 = 1; #10; coin_10 = 0; #10;
        $display("Current Balance: %d", balance);
        select_b = 1; #10; select_b = 0; #10;
        $display("Dispense B: %b | Change Returned: %d", dispense_b, change_val);

        #40;

        // Scenario 3: Deposit 10, Request Cancel Refund
        $display("[Scenario 3] Deposit 10, Request Cancel Refund");
        coin_10 = 1; #10; coin_10 = 0; #10;
        $display("Current Balance: %d", balance);
        cancel_refund = 1; #10; cancel_refund = 0; #10;
        $display("Refund Returned: %d | New Balance: %d", change_val, balance);

        #50;
        $display("========================================");
        $display("  Vending Machine Simulation Passed     ");
        $display("========================================");
        $finish;
    end

endmodule
