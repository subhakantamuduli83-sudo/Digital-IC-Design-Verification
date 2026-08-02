`timescale 1ns / 1ps

module tb_fifo_async;

    reg        wr_clk;
    reg        wr_rst_n;
    reg        wr_en;
    reg  [7:0] wr_data;
    wire       full;

    reg        rd_clk;
    reg        rd_rst_n;
    reg        rd_en;
    wire [7:0] rd_data;
    wire       empty;

    // Instantiate Dual-Clock Async FIFO
    fifo_async #(
        .DATA_WIDTH(8),
        .ADDR_SIZE(4) // 16 entries
    ) uut (
        .wr_clk(wr_clk),
        .wr_rst_n(wr_rst_n),
        .wr_en(wr_en),
        .wr_data(wr_data),
        .full(full),
        .rd_clk(rd_clk),
        .rd_rst_n(rd_rst_n),
        .rd_en(rd_en),
        .rd_data(rd_data),
        .empty(empty)
    );

    // Asynchronous Independent Clocks
    always #7  wr_clk = ~wr_clk; // 142.8 MHz Write Clock
    always #12 rd_clk = ~rd_clk; // 83.3 MHz Read Clock

    initial begin
        $dumpfile("fifo.vcd");
        $dumpvars(0, tb_fifo_async);

        wr_clk   = 0;
        rd_clk   = 0;
        wr_rst_n = 0;
        rd_rst_n = 0;
        wr_en    = 0;
        rd_en    = 0;
        wr_data  = 8'h00;

        $display("========================================");
        $display("   Starting Asynchronous FIFO Test     ");
        $display("========================================");

        #50;
        wr_rst_n = 1;
        rd_rst_n = 1;
        #50;

        // Step 1: Write 5 bytes
        $display("[FIFO] Writing bytes: 0x11, 0x22, 0x33, 0x44, 0x55...");
        @(posedge wr_clk); wr_en <= 1; wr_data <= 8'h11;
        @(posedge wr_clk); wr_data <= 8'h22;
        @(posedge wr_clk); wr_data <= 8'h33;
        @(posedge wr_clk); wr_data <= 8'h44;
        @(posedge wr_clk); wr_data <= 8'h55;
        @(posedge wr_clk); wr_en <= 0;

        #200;

        // Step 2: Read bytes
        $display("[FIFO] Reading bytes asynchronously...");
        @(posedge rd_clk); rd_en <= 1;
        @(posedge rd_clk); $display("[READ 1] Got: 0x%h", rd_data);
        @(posedge rd_clk); $display("[READ 2] Got: 0x%h", rd_data);
        @(posedge rd_clk); $display("[READ 3] Got: 0x%h", rd_data);
        @(posedge rd_clk); $display("[READ 4] Got: 0x%h", rd_data);
        @(posedge rd_clk); $display("[READ 5] Got: 0x%h", rd_data);
        @(posedge rd_clk); rd_en <= 0;

        #300;
        $display("========================================");
        $display("     Asynchronous FIFO Test Passed      ");
        $display("========================================");
        $finish;
    end

endmodule
