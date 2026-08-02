// RISC-V Main Control Unit & ALU Decoder

module control_unit (
    input  wire [6:0] opcode,
    input  wire [2:0] funct3,
    input  wire [7:0] funct7_bit, // instr[30]
    output reg        reg_write,
    output reg        alu_src,
    output reg        mem_write,
    output reg        mem_to_reg,
    output reg        branch,
    output reg        jump,
    output reg  [3:0] alu_control
);

    always @(*) begin
        // Defaults
        reg_write   = 1'b0;
        alu_src     = 1'b0;
        mem_write   = 1'b0;
        mem_to_reg  = 1'b0;
        branch      = 1'b0;
        jump        = 1'b0;
        alu_control = 4'b0000;

        case (opcode)
            // R-Type
            7'b0110011: begin
                reg_write = 1'b1;
                case (funct3)
                    3'b000: alu_control = (funct7_bit) ? 4'b0001 : 4'b0000; // SUB vs ADD
                    3'b111: alu_control = 4'b0010; // AND
                    3'b110: alu_control = 4'b0011; // OR
                    3'b100: alu_control = 4'b0100; // XOR
                    3'b010: alu_control = 4'b0101; // SLT
                    3'b001: alu_control = 4'b0110; // SLL
                    3'b101: alu_control = 4'b0111; // SRL
                    default: alu_control = 4'b0000;
                endcase
            end

            // I-Type ALU (ADDI, ANDI, ORI, etc.)
            7'b0010011: begin
                reg_write = 1'b1;
                alu_src   = 1'b1;
                case (funct3)
                    3'b000: alu_control = 4'b0000; // ADDI
                    3'b111: alu_control = 4'b0010; // ANDI
                    3'b110: alu_control = 4'b0011; // ORI
                    3'b100: alu_control = 4'b0100; // XORI
                    3'b010: alu_control = 4'b0101; // SLTI
                    default: alu_control = 4'b0000;
                endcase
            end

            // Load (LW)
            7'b0000011: begin
                reg_write  = 1'b1;
                alu_src    = 1'b1;
                mem_to_reg = 1'b1;
                alu_control= 4'b0000; // Address ADD
            end

            // Store (SW)
            7'b0100011: begin
                mem_write  = 1'b1;
                alu_src    = 1'b1;
                alu_control= 4'b0000; // Address ADD
            end

            // Branch (BEQ/BNE)
            7'b1100011: begin
                branch      = 1'b1;
                alu_control = 4'b0001; // SUB for comparison
            end

            // Jump (JAL)
            7'b1101111: begin
                jump      = 1'b1;
                reg_write = 1'b1;
            end

            default: ;
        endcase
    end

endmodule
