// Dual-Clock Asynchronous FIFO with Gray-code Pointer Synchronization
// Prevents metastability across independent Write & Read clock domains

module fifo_async #(
    parameter DATA_WIDTH = 8,
    parameter ADDR_SIZE  = 4  // Depth = 2^ADDR_SIZE = 16
)(
    // Write Clock Domain
    input  wire                  wr_clk,
    input  wire                  wr_rst_n,
    input  wire                  wr_en,
    input  wire [DATA_WIDTH-1:0] wr_data,
    output wire                  full,

    // Read Clock Domain
    input  wire                  rd_clk,
    input  wire                  rd_rst_n,
    input  wire                  rd_en,
    output wire [DATA_WIDTH-1:0] rd_data,
    output wire                  empty
);

    localparam DEPTH = 1 << ADDR_SIZE;

    reg [DATA_WIDTH-1:0] mem [0:DEPTH-1];

    // Binary Pointers
    reg [ADDR_SIZE:0] wr_bin_ptr;
    reg [ADDR_SIZE:0] rd_bin_ptr;

    // Gray Pointers
    wire [ADDR_SIZE:0] wr_gray_ptr = wr_bin_ptr ^ (wr_bin_ptr >> 1);
    wire [ADDR_SIZE:0] rd_gray_ptr = rd_bin_ptr ^ (rd_bin_ptr >> 1);

    // Synchronizers: 2-stage flip-flops
    reg [ADDR_SIZE:0] wr_gray_sync0, wr_gray_sync1;
    reg [ADDR_SIZE:0] rd_gray_sync0, rd_gray_sync1;

    // Synchronize Read Pointer into Write Clock Domain
    always @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            rd_gray_sync0 <= 0;
            rd_gray_sync1 <= 0;
        end else begin
            rd_gray_sync0 <= rd_gray_ptr;
            rd_gray_sync1 <= rd_gray_sync0;
        end
    end

    // Synchronize Write Pointer into Read Clock Domain
    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            wr_gray_sync0 <= 0;
            wr_gray_sync1 <= 0;
        end else begin
            wr_gray_sync0 <= wr_gray_ptr;
            wr_gray_sync1 <= wr_gray_sync0;
        end
    end

    // Write Logic
    always @(posedge wr_clk or negedge wr_rst_n) begin
        if (!wr_rst_n) begin
            wr_bin_ptr <= 0;
        end else if (wr_en && !full) begin
            mem[wr_bin_ptr[ADDR_SIZE-1:0]] <= wr_data;
            wr_bin_ptr <= wr_bin_ptr + 1;
        end
    end

    // Read Logic
    always @(posedge rd_clk or negedge rd_rst_n) begin
        if (!rd_rst_n) begin
            rd_bin_ptr <= 0;
        end else if (rd_en && !empty) begin
            rd_bin_ptr <= rd_bin_ptr + 1;
        end
    end

    assign rd_data = mem[rd_bin_ptr[ADDR_SIZE-1:0]];

    // Full condition: Gray MSB and MSB-1 differ, remaining bits match
    assign full  = (wr_gray_ptr == {~rd_gray_sync1[ADDR_SIZE:ADDR_SIZE-1], rd_gray_sync1[ADDR_SIZE-2:0]});

    // Empty condition: Write Gray synchronized equals Read Gray pointer
    assign empty = (wr_gray_sync1 == rd_gray_ptr);

endmodule
