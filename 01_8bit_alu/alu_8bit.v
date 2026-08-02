// 8-Bit Arithmetic Logic Unit (ALU)
// Module: alu_8bit
// Standard IEEE 1364-2005 Verilog

module alu_8bit (
    input  wire [7:0] A,          // 8-bit Input Operand A
    input  wire [7:0] B,          // 8-bit Input Operand B
    input  wire [3:0] ALU_Sel,    // 4-bit Operation Select Code
    output reg  [7:0] ALU_Out,    // 8-bit ALU Output
    output reg        Carry_Flag, // Carry Flag out
    output wire       Zero_Flag,  // Zero Flag out
    output wire       Overflow_Flag, // Signed Overflow Flag out
    output wire       Negative_Flag  // Negative Flag out
);

    // Operation Codes
    localparam ALU_ADD = 4'b0000;
    localparam ALU_SUB = 4'b0001;
    localparam ALU_AND = 4'b0010;
    localparam ALU_OR  = 4'b0011;
    localparam ALU_XOR = 4'b0100;
    localparam ALU_NOT = 4'b0101;
    localparam ALU_SLL = 4'b0110;
    localparam ALU_SRL = 4'b0111;
    localparam ALU_SLT = 4'b1000;
    localparam ALU_ROL = 4'b1001;
    localparam ALU_ROR = 4'b1010;

    reg [8:0] extended_res;
    reg overflow_reg;

    always @(*) begin
        Carry_Flag   = 1'b0;
        overflow_reg = 1'b0;
        extended_res = 9'b0;

        case (ALU_Sel)
            ALU_ADD: begin
                extended_res = {1'b0, A} + {1'b0, B};
                ALU_Out      = extended_res[7:0];
                Carry_Flag   = extended_res[8];
                // Overflow occurred if inputs have same sign but result has different sign
                overflow_reg = (A[7] == B[7]) && (ALU_Out[7] != A[7]);
            end

            ALU_SUB: begin
                extended_res = {1'b0, A} - {1'b0, B};
                ALU_Out      = extended_res[7:0];
                Carry_Flag   = extended_res[8]; // Borrow indicator
                overflow_reg = (A[7] != B[7]) && (ALU_Out[7] != A[7]);
            end

            ALU_AND: ALU_Out = A & B;
            ALU_OR:  ALU_Out = A | B;
            ALU_XOR: ALU_Out = A ^ B;
            ALU_NOT: ALU_Out = ~A;
            ALU_SLL: ALU_Out = A << B[2:0];
            ALU_SRL: ALU_Out = A >> B[2:0];
            ALU_SLT: ALU_Out = ($signed(A) < $signed(B)) ? 8'h01 : 8'h00;
            ALU_ROL: ALU_Out = (A << B[2:0]) | (A >> (8 - B[2:0]));
            ALU_ROR: ALU_Out = (A >> B[2:0]) | (A << (8 - B[2:0]));

            default: ALU_Out = 8'h00;
        endcase
    end

    assign Zero_Flag     = (ALU_Out == 8'h00);
    assign Negative_Flag = ALU_Out[7];
    assign Overflow_Flag = overflow_reg;

endmodule
