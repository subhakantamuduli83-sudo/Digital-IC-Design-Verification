// I2C Master Controller
// Supports START, STOP, Write, Read, ACK/NACK generation

module i2c_master #(
    parameter CLK_FREQ = 50000000,
    parameter I2C_FREQ = 100000    // 100 kHz Standard I2C Mode
)(
    input  wire       clk,
    input  wire       rst_n,
    // Control interface
    input  wire       start_cmd,
    input  wire       stop_cmd,
    input  wire       write_cmd,
    input  wire       read_cmd,
    input  wire       ack_in,        // Master ACK to send during read
    input  wire [7:0] data_in,       // Data/Address to transmit
    output reg  [7:0] data_out,      // Received data
    output reg        busy,
    output reg        ack_out,       // ACK bit received from slave
    // I2C Bus Signals (Tri-state buffers)
    inout  wire       sda,
    inout  wire       scl
);

    localparam CLK_DIV = CLK_FREQ / (I2C_FREQ * 4);

    localparam IDLE  = 3'b000;
    localparam START = 3'b001;
    localparam WRITE = 3'b010;
    localparam READ  = 3'b011;
    localparam STOP  = 3'b100;

    reg [2:0] state;
    reg [$clog2(CLK_DIV)-1:0] clk_cnt;
    reg [1:0] quarter_cnt;
    reg [2:0] bit_cnt;
    reg [7:0] tx_shifter;
    reg [7:0] rx_shifter;

    reg sda_out, sda_oe;
    reg scl_out, scl_oe;

    // Open-drain drive logic: drive low when _oe=1 and _out=0, otherwise tri-state (high-z pulled high by external resistor)
    assign sda = (sda_oe && !sda_out) ? 1'b0 : 1'bz;
    assign scl = (scl_oe && !scl_out) ? 1'b0 : 1'bz;

    wire sda_in = sda;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state       <= IDLE;
            busy        <= 1'b0;
            ack_out     <= 1'b0;
            data_out    <= 8'h00;
            clk_cnt     <= 0;
            quarter_cnt <= 0;
            bit_cnt     <= 0;
            sda_out     <= 1'b1;
            sda_oe      <= 1'b0;
            scl_out     <= 1'b1;
            scl_oe      <= 1'b0;
            tx_shifter  <= 8'h00;
            rx_shifter  <= 8'h00;
        end else begin
            case (state)
                IDLE: begin
                    busy    <= 1'b0;
                    sda_oe  <= 1'b0;
                    scl_oe  <= 1'b0;
                    clk_cnt <= 0;

                    if (start_cmd) begin
                        state      <= START;
                        busy       <= 1'b1;
                        tx_shifter <= data_in;
                    end else if (write_cmd) begin
                        state      <= WRITE;
                        busy       <= 1'b1;
                        tx_shifter <= data_in;
                        bit_cnt    <= 3'd7;
                    end else if (read_cmd) begin
                        state   <= READ;
                        busy    <= 1'b1;
                        bit_cnt <= 3'd7;
                    end else if (stop_cmd) begin
                        state <= STOP;
                        busy  <= 1'b1;
                    end
                end

                START: begin
                    // Generate START condition: SDA falls while SCL is HIGH
                    sda_oe <= 1'b1; sda_out <= 1'b0; // SDA = 0
                    scl_oe <= 1'b0;                 // SCL = 1 (pulled up)
                    state  <= IDLE;
                end

                WRITE: begin
                    // Write 8 bits + ACK phase
                    if (clk_cnt == CLK_DIV - 1) begin
                        clk_cnt <= 0;
                        quarter_cnt <= quarter_cnt + 1;
                        case (quarter_cnt)
                            2'b00: begin // SCL Low, update SDA
                                scl_oe  <= 1'b1; scl_out <= 1'b0;
                                if (bit_cnt >= 0) begin
                                    sda_oe  <= 1'b1;
                                    sda_out <= tx_shifter[bit_cnt];
                                end else begin // ACK slot
                                    sda_oe  <= 1'b0; // Release SDA for slave ACK
                                end
                            end
                            2'b01: begin // SCL High
                                scl_oe <= 1'b0;
                            end
                            2'b10: begin // Sample ACK on SCL High
                                if (bit_cnt == 3'd0) begin
                                    ack_out <= sda_in; // 0 = ACK, 1 = NACK
                                end
                            end
                            2'b11: begin // SCL Low
                                scl_oe <= 1'b1; scl_out <= 1'b0;
                                if (bit_cnt == 0) begin
                                    state <= IDLE;
                                end else begin
                                    bit_cnt <= bit_cnt - 1;
                                end
                            end
                        endcase
                    end else begin
                        clk_cnt <= clk_cnt + 1;
                    end
                end

                READ: begin
                    if (clk_cnt == CLK_DIV - 1) begin
                        clk_cnt <= 0;
                        quarter_cnt <= quarter_cnt + 1;
                        case (quarter_cnt)
                            2'b00: begin
                                scl_oe <= 1'b1; scl_out <= 1'b0;
                                if (bit_cnt >= 0) begin
                                    sda_oe <= 1'b0; // Release SDA for slave data
                                end else begin
                                    sda_oe  <= 1'b1;
                                    sda_out <= ack_in; // Drive master ACK/NACK
                                end
                            end
                            2'b01: begin
                                scl_oe <= 1'b0;
                            end
                            2'b10: begin
                                if (bit_cnt >= 0) begin
                                    rx_shifter[bit_cnt] <= sda_in;
                                end
                            end
                            2'b11: begin
                                scl_oe <= 1'b1; scl_out <= 1'b0;
                                if (bit_cnt == 0) begin
                                    data_out <= rx_shifter;
                                    state    <= IDLE;
                                end else begin
                                    bit_cnt <= bit_cnt - 1;
                                end
                            end
                        endcase
                    end else begin
                        clk_cnt <= clk_cnt + 1;
                    end
                end

                STOP: begin
                    // STOP condition: SDA rises while SCL is HIGH
                    scl_oe  <= 1'b0; // SCL High
                    sda_oe  <= 1'b1; sda_out <= 1'b0; // SDA Low
                    #100;
                    sda_oe  <= 1'b0; // SDA High (pulled up)
                    state   <= IDLE;
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
