`timescale 1ns / 1ps

module tb_alu_8bit;

    reg  [7:0] A;
    reg  [7:0] B;
    reg  [3:0] ALU_Sel;
    wire [7:0] ALU_Out;
    wire       Carry_Flag;
    wire       Zero_Flag;
    wire       Overflow_Flag;
    wire       Negative_Flag;

    // Instantiate ALU UUT
    alu_8bit uut (
        .A(A),
        .B(B),
        .ALU_Sel(ALU_Sel),
        .ALU_Out(ALU_Out),
        .Carry_Flag(Carry_Flag),
        .Zero_Flag(Zero_Flag),
        .Overflow_Flag(Overflow_Flag),
        .Negative_Flag(Negative_Flag)
    );

    initial begin
        // VCD Dump setup for GTKWave
        $dumpfile("alu_8bit.vcd");
        $dumpvars(0, tb_alu_8bit);

        $display("========================================");
        $display("         Starting 8-Bit ALU Test        ");
        $display("========================================");

        // Test 1: ADD
        A = 8'd25; B = 8'd10; ALU_Sel = 4'b0000; #10;
        $display("[ADD]  %d + %d = %d | Z=%b C=%b V=%b N=%b", A, B, ALU_Out, Zero_Flag, Carry_Flag, Overflow_Flag, Negative_Flag);

        // Test 2: SUB
        A = 8'd50; B = 8'd20; ALU_Sel = 4'b0001; #10;
        $display("[SUB]  %d - %d = %d | Z=%b C=%b V=%b N=%b", A, B, ALU_Out, Zero_Flag, Carry_Flag, Overflow_Flag, Negative_Flag);

        // Test 3: SUB with Negative result
        A = 8'd10; B = 8'd25; ALU_Sel = 4'b0001; #10;
        $display("[SUB]  %d - %d = %d (signed %d) | Z=%b C=%b V=%b N=%b", A, B, ALU_Out, $signed(ALU_Out), Zero_Flag, Carry_Flag, Overflow_Flag, Negative_Flag);

        // Test 4: AND
        A = 8'hF0; B = 8'h3C; ALU_Sel = 4'b0010; #10;
        $display("[AND]  %h & %h = %h", A, B, ALU_Out);

        // Test 5: OR
        A = 8'hF0; B = 8'h0F; ALU_Sel = 4'b0011; #10;
        $display("[OR]   %h | %h = %h", A, B, ALU_Out);

        // Test 6: XOR
        A = 8'hAA; B = 8'h55; ALU_Sel = 4'b0100; #10;
        $display("[XOR]  %h ^ %h = %h", A, B, ALU_Out);

        // Test 7: NOT
        A = 8'hAA; ALU_Sel = 4'b0101; #10;
        $display("[NOT]  ~%h = %h", A, ALU_Out);

        // Test 8: SLL
        A = 8'b00000011; B = 8'd2; ALU_Sel = 4'b0110; #10;
        $display("[SLL]  %b << %d = %b", A, B[2:0], ALU_Out);

        // Test 9: SRL
        A = 8'b11000000; B = 8'd2; ALU_Sel = 4'b0111; #10;
        $display("[SRL]  %b >> %d = %b", A, B[2:0], ALU_Out);

        // Test 10: Zero Flag
        A = 8'd15; B = 8'd15; ALU_Sel = 4'b0001; #10;
        $display("[ZERO] %d - %d = %d | Zero_Flag = %b", A, B, ALU_Out, Zero_Flag);

        // Test 11: Overflow Flag (Signed ADD overflow: 120 + 20 = 140 > 127)
        A = 8'd120; B = 8'd20; ALU_Sel = 4'b0000; #10;
        $display("[OVERFLOW] %d + %d = %d | Overflow_Flag = %b", $signed(A), $signed(B), $signed(ALU_Out), Overflow_Flag);

        $display("========================================");
        $display("       ALU Simulation Completed         ");
        $display("========================================");
        $finish;
    end

endmodule
