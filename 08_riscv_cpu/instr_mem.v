// RISC-V Instruction Memory (ROM Pre-loaded with test program)

module instr_mem (
    input  wire [31:0] pc,
    output wire [31:0] instr
);

    reg [31:0] rom [0:63]; // 64 instructions space

    initial begin
        // Program Assembly Instructions:
        // 0: ADDI x1, x0, 10  => x1 = 10
        rom[0] = 32'h00A00093;
        // 1: ADDI x2, x0, 20  => x2 = 20
        rom[1] = 32'h01400113;
        // 2: ADD  x3, x1, x2  => x3 = 30 (0x1E)
        rom[2] = 32'h002081B3;
        // 3: SUB  x4, x2, x1  => x4 = 10 (0x0A)
        rom[3] = 32'h40110233;
        // 4: SW   x3, 4(x0)   => Store x3 (30) at Data Mem addr 4
        rom[4] = 32'h00302223;
        // 5: LW   x5, 4(x0)   => Load Data Mem addr 4 into x5 (30)
        rom[5] = 32'h00402283;
        // 6: AND  x6, x1, x2  => x6 = 10 & 20 = 0
        rom[6] = 32'h0020F333;
        // 7: OR   x7, x1, x2  => x7 = 10 | 20 = 30
        rom[7] = 32'h0020E3B3;
    end

    // Word aligned instruction fetch (pc >> 2)
    assign instr = rom[pc[31:2]];

endmodule
