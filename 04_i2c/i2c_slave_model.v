// Behavioral I2C Slave Model (7-bit Address = 0x50 / 7'b1010000)

module i2c_slave_model #(
    parameter [6:0] SLAVE_ADDR = 7'h50
)(
    inout wire sda,
    input wire scl
);

    reg [7:0] memory [0:255]; // 256-byte internal memory array
    reg [7:0] mem_addr;
    reg [7:0] shift_reg;
    reg [2:0] bit_cnt;
    reg       sda_out;
    reg       sda_oe;

    assign sda = sda_oe ? sda_out : 1'bz;

    initial begin
        memory[0] = 8'hDE;
        memory[1] = 8'hAD;
        memory[2] = 8'hBE;
        memory[3] = 8'hEF;
    end

    // Slave response logic
    reg [2:0] state;
    localparam IDLE      = 3'b000;
    localparam DEV_ADDR  = 3'b001;
    localparam ACK_ADDR  = 3'b010;
    localparam MEM_ADDR  = 3'b011;
    localparam ACK_MEM   = 3'b100;
    localparam WRITE_DATA= 3'b101;
    localparam READ_DATA = 3'b110;

    // Monitor start/stop conditions
    reg sda_d;
    always @(sda) sda_d <= sda;

    always @(negedge sda) begin
        if (scl == 1'b1) begin
            // START condition detected
            state   <= DEV_ADDR;
            bit_cnt <= 3'd7;
            sda_oe  <= 1'b0;
        end
    end

    always @(posedge scl) begin
        case (state)
            DEV_ADDR: begin
                shift_reg[bit_cnt] <= sda;
                if (bit_cnt == 0) begin
                    if (shift_reg[7:1] == SLAVE_ADDR) begin
                        state <= ACK_ADDR;
                    end else begin
                        state <= IDLE;
                    end
                end else begin
                    bit_cnt <= bit_cnt - 1;
                end
            end

            MEM_ADDR: begin
                shift_reg[bit_cnt] <= sda;
                if (bit_cnt == 0) begin
                    mem_addr <= shift_reg;
                    state    <= ACK_MEM;
                end else begin
                    bit_cnt <= bit_cnt - 1;
                end
            end

            WRITE_DATA: begin
                shift_reg[bit_cnt] <= sda;
                if (bit_cnt == 0) begin
                    memory[mem_addr] <= shift_reg;
                    mem_addr         <= mem_addr + 1;
                    state            <= ACK_MEM;
                end else begin
                    bit_cnt <= bit_cnt - 1;
                end
            end
        endcase
    end

    always @(negedge scl) begin
        case (state)
            ACK_ADDR: begin
                sda_oe  <= 1'b1;
                sda_out <= 1'b0; // Send ACK
                if (shift_reg[0] == 1'b0) begin // Write command
                    state   <= MEM_ADDR;
                    bit_cnt <= 3'd7;
                end else begin // Read command
                    state    <= READ_DATA;
                    shift_reg<= memory[mem_addr];
                    bit_cnt  <= 3'd7;
                end
            end

            ACK_MEM: begin
                sda_oe  <= 1'b1;
                sda_out <= 1'b0; // Send ACK
                state   <= WRITE_DATA;
                bit_cnt <= 3'd7;
            end

            READ_DATA: begin
                sda_oe  <= 1'b1;
                sda_out <= shift_reg[bit_cnt];
                if (bit_cnt == 0) begin
                    state   <= IDLE;
                    sda_oe  <= 1'b0;
                end else begin
                    bit_cnt <= bit_cnt - 1;
                end
            end
        endcase
    end

endmodule
