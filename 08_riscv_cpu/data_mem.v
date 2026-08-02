// RISC-V Data Memory (RAM)

module data_mem (
    input  wire        clk,
    input  wire        mem_write,
    input  wire [31:0] addr,
    input  wire [31:0] wr_data,
    output wire [31:0] rd_data
);

    reg [31:0] ram [0:63]; // 64 words memory

    // Async Read
    assign rd_data = ram[addr[31:2]];

    // Sync Write
    always @(posedge clk) begin
        if (mem_write) begin
            ram[addr[31:2]] <= wr_data;
        end
    end

endmodule
