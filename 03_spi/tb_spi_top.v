`timescale 1ns / 1ps

module tb_spi_top;

    reg        clk;
    reg        rst_n;
    reg        master_start;
    reg  [7:0] master_tx_data;
    wire [7:0] master_rx_data;
    wire       master_busy;
    wire       master_done;

    reg  [7:0] slave_tx_data;
    wire [7:0] slave_rx_data;
    wire       slave_rx_done;

    spi_top #(
        .CPOL(1'b0),
        .CPHA(1'b0),
        .CLK_DIV(4)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .master_start(master_start),
        .master_tx_data(master_tx_data),
        .master_rx_data(master_rx_data),
        .master_busy(master_busy),
        .master_done(master_done),
        .slave_tx_data(slave_tx_data),
        .slave_rx_data(slave_rx_data),
        .slave_rx_done(slave_rx_done)
    );

    always #5 clk = ~clk; // 100 MHz System Clock

    initial begin
        $dumpfile("spi.vcd");
        $dumpvars(0, tb_spi_top);

        clk            = 0;
        rst_n          = 0;
        master_start   = 0;
        master_tx_data = 8'h00;
        slave_tx_data  = 8'h00;

        $display("========================================");
        $display("       Starting SPI Full-Duplex Test    ");
        $display("========================================");

        #50;
        rst_n = 1;
        #50;

        // Test Transfer: Master sends 0xA5, Slave sends 0x3C
        master_tx_data = 8'hA5;
        slave_tx_data  = 8'h3C;
        master_start   = 1'b1;
        #10;
        master_start   = 1'b0;

        wait(master_done);
        #20;

        $display("[Master TX] 0x%h | [Master RX] 0x%h", master_tx_data, master_rx_data);
        $display("[Slave  TX] 0x%h | [Slave  RX] 0x%h", slave_tx_data, slave_rx_data);

        if (master_rx_data == 8'h3C && slave_rx_data == 8'hA5) begin
            $display("[SUCCESS] Full-duplex SPI verification passed!");
        end else begin
            $display("[ERROR] SPI data mismatch detected!");
        end

        #100;
        $display("========================================");
        $display("       SPI Simulation Completed         ");
        $display("========================================");
        $finish;
    end

endmodule
