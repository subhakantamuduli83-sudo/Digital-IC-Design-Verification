`timescale 1ns / 1ps

module tb_i2c_master;

    reg        clk;
    reg        rst_n;
    reg        start_cmd;
    reg        stop_cmd;
    reg        write_cmd;
    reg        read_cmd;
    reg        ack_in;
    reg  [7:0] data_in;
    wire [7:0] data_out;
    wire       busy;
    wire       ack_out;

    wire sda;
    wire scl;

    // External pull-up resistors for open-drain I2C bus
    pullup(sda);
    pullup(scl);

    // Instantiate Master Controller
    i2c_master #(
        .CLK_FREQ(50000000),
        .I2C_FREQ(1000000) // 1 MHz fast speed for simulation
    ) master_inst (
        .clk(clk),
        .rst_n(rst_n),
        .start_cmd(start_cmd),
        .stop_cmd(stop_cmd),
        .write_cmd(write_cmd),
        .read_cmd(read_cmd),
        .ack_in(ack_in),
        .data_in(data_in),
        .data_out(data_out),
        .busy(busy),
        .ack_out(ack_out),
        .sda(sda),
        .scl(scl)
    );

    // Instantiate Slave EEPROM Model
    i2c_slave_model #(
        .SLAVE_ADDR(7'h50)
    ) slave_inst (
        .sda(sda),
        .scl(scl)
    );

    // 50 MHz clock
    always #10 clk = ~clk;

    initial begin
        $dumpfile("i2c.vcd");
        $dumpvars(0, tb_i2c_master);

        clk       = 0;
        rst_n     = 0;
        start_cmd = 0;
        stop_cmd  = 0;
        write_cmd = 0;
        read_cmd  = 0;
        ack_in    = 0;
        data_in   = 8'h00;

        $display("========================================");
        $display("         Starting I2C Master Test       ");
        $display("========================================");

        #100;
        rst_n = 1;
        #100;

        // Step 1: Issue START condition
        $display("[I2C] Issuing START Condition...");
        start_cmd = 1; #20; start_cmd = 0;
        #1000;

        // Step 2: Send Slave Address 0x50 + Write (0xa0)
        $display("[I2C] Sending Address 0x50 (Write)...");
        data_in = 8'hA0; write_cmd = 1; #20; write_cmd = 0;
        wait(!busy);
        $display("[I2C] Address ACK Received: %b (0 = ACK)", ack_out);

        // Step 3: Send Memory Address 0x02
        $display("[I2C] Sending Memory Address 0x02...");
        data_in = 8'h02; write_cmd = 1; #20; write_cmd = 0;
        wait(!busy);

        // Step 4: Write Data Byte 0xBE
        $display("[I2C] Writing Data 0xBE to Memory[0x02]...");
        data_in = 8'hBE; write_cmd = 1; #20; write_cmd = 0;
        wait(!busy);

        // Step 5: Issue STOP Condition
        $display("[I2C] Issuing STOP Condition...");
        stop_cmd = 1; #20; stop_cmd = 0;
        #1000;

        $display("========================================");
        $display("       I2C Simulation Completed         ");
        $display("========================================");
        $finish;
    end

endmodule
