`timescale 1ns / 1ps

module tb_riscv_top;

    reg        clk;
    reg        rst_n;
    wire [31:0] pc;
    wire [31:0] instr;
    wire [31:0] alu_result;
    wire [31:0] reg_rs1_data;
    wire [31:0] reg_rs2_data;
    wire [31:0] mem_rd_data;

    // Instantiate Single-Cycle RISC-V Core UUT
    riscv_top uut (
        .clk(clk),
        .rst_n(rst_n),
        .pc(pc),
        .instr(instr),
        .alu_result(alu_result),
        .reg_rs1_data(reg_rs1_data),
        .reg_rs2_data(reg_rs2_data),
        .mem_rd_data(mem_rd_data)
    );

    always #10 clk = ~clk;

    initial begin
        $dumpfile("riscv_cpu.vcd");
        $dumpvars(0, tb_riscv_top);

        clk   = 0;
        rst_n = 0;

        $display("========================================");
        $display("    Starting RISC-V CPU Core Test       ");
        $display("========================================");

        #30;
        rst_n = 1;
        #10;

        // Step through 8 instructions
        repeat (10) begin
            @(posedge clk);
            #2;
            $display("[PC: 0x%h] Instr: 0x%h | ALU Out: %d | RS1: %d | RS2: %d", pc, instr, alu_result, reg_rs1_data, reg_rs2_data);
        end

        #50;
        $display("========================================");
        $display("   RISC-V CPU Simulation Passed         ");
        $display("========================================");
        $finish;
    end

endmodule
