`timescale 1ns / 1ps

module tb_uart_top;

    reg        clk;
    reg        rst_n;
    reg        tx_start;
    reg  [7:0] tx_data;
    wire       tx_busy;
    wire       tx_done;
    wire       tx_serial;

    wire [7:0] rx_data;
    wire       rx_ready;
    wire       frame_error;

    // Fast baud rate for simulation speed
    localparam CLK_FREQ  = 50000000;
    localparam BAUD_RATE = 1000000; // 1 MHz baud for simulation speed

    // Instantiate Top-level UART (Internal TX to RX Loopback)
    uart_top #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx_busy(tx_busy),
        .tx_done(tx_done),
        .tx_serial(tx_serial),
        .rx_serial(tx_serial), // Loopback TX directly to RX!
        .rx_data(rx_data),
        .rx_ready(rx_ready),
        .frame_error(frame_error)
    );

    // 50 MHz clock generator (20 ns period)
    always #10 clk = ~clk;

    task send_byte(input [7:0] data);
        begin
            @ (posedge clk);
            while (tx_busy) @(posedge clk);
            tx_data  <= data;
            tx_start <= 1'b1;
            @(posedge clk);
            tx_start <= 1'b0;
        end
    endtask

    initial begin
        // GTKWave VCD Dump Setup
        $dumpfile("uart.vcd");
        $dumpvars(0, tb_uart_top);

        clk      = 0;
        rst_n    = 0;
        tx_start = 0;
        tx_data  = 8'h00;

        $display("========================================");
        $display("     Starting UART Loopback Test        ");
        $display("========================================");

        #100;
        rst_n = 1;
        #100;

        // Test Packet 1: 0x55 ('U')
        $display("[UART Test 1] Transmitting 0x55 ('U')...");
        send_byte(8'h55);
        wait(rx_ready);
        if (rx_data == 8'h55)
            $display("[SUCCESS] Received: 0x%h ('%c')", rx_data, rx_data);
        else
            $display("[ERROR] Expected 0x55, got 0x%h", rx_data);

        #500;

        // Test Packet 2: 0xA5
        $display("[UART Test 2] Transmitting 0xA5...");
        send_byte(8'hA5);
        wait(rx_ready);
        if (rx_data == 8'hA5)
            $display("[SUCCESS] Received: 0x%h", rx_data);
        else
            $display("[ERROR] Expected 0xA5, got 0x%h", rx_data);

        #1000;
        $display("========================================");
        $display("      UART Simulation Completed         ");
        $display("========================================");
        $finish;
    end

endmodule
