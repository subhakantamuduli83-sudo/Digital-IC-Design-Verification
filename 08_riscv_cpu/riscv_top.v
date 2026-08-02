// Top-level Single-Cycle RV32I RISC-V Processor Core

module riscv_top (
    input  wire        clk,
    input  wire        rst_n,
    output reg  [31:0] pc,
    output wire [31:0] instr,
    output wire [31:0] alu_result,
    output wire [31:0] reg_rs1_data,
    output wire [31:0] reg_rs2_data,
    output wire [31:0] mem_rd_data
);

    wire [31:0] next_pc;
    wire [31:0] pc_plus_4;
    wire [31:0] imm_ext;
    wire [31:0] alu_b;
    wire [31:0] reg_wr_data;

    wire reg_write;
    wire alu_src;
    wire mem_write;
    wire mem_to_reg;
    wire branch;
    wire jump;
    wire [3:0] alu_control;
    wire zero;

    assign pc_plus_4 = pc + 32'd4;
    assign next_pc   = (jump || (branch && zero)) ? (pc + imm_ext) : pc_plus_4;

    // PC Register
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc <= 32'd0;
        end else begin
            pc <= next_pc;
        end
    end

    // Instruction ROM
    instr_mem imem (
        .pc(pc),
        .instr(instr)
    );

    // Control Unit Decoder
    control_unit ctrl (
        .opcode(instr[6:0]),
        .funct3(instr[14:12]),
        .funct7_bit(instr[30]),
        .reg_write(reg_write),
        .alu_src(alu_src),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .branch(branch),
        .jump(jump),
        .alu_control(alu_control)
    );

    // Immediate Generator
    imm_gen igen (
        .instr(instr),
        .imm_ext(imm_ext)
    );

    // Register File
    assign reg_wr_data = mem_to_reg ? mem_rd_data : (jump ? pc_plus_4 : alu_result);

    reg_file rfile (
        .clk(clk),
        .rst_n(rst_n),
        .rs1_addr(instr[19:15]),
        .rs2_addr(instr[24:20]),
        .rd_addr(instr[11:7]),
        .wr_data(reg_wr_data),
        .reg_write(reg_write),
        .rs1_data(reg_rs1_data),
        .rs2_data(reg_rs2_data)
    );

    // ALU Input Multiplexer
    assign alu_b = alu_src ? imm_ext : reg_rs2_data;

    // 32-bit ALU
    riscv_alu alu (
        .a(reg_rs1_data),
        .b(alu_b),
        .alu_control(alu_control),
        .result(alu_result),
        .zero(zero)
    );

    // Data RAM Memory
    data_mem dmem (
        .clk(clk),
        .mem_write(mem_write),
        .addr(alu_result),
        .wr_data(reg_rs2_data),
        .rd_data(mem_rd_data)
    );

endmodule
