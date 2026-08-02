// UART Transmitter Module
// Transmits 8N1 serial frames (Start bit, 8 data bits, Stop bit)

module uart_tx (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       tx_start,
    input  wire       tick_tx,
    input  wire [7:0] tx_data,
    output reg        tx_busy,
    output reg        tx_done,
    output reg        tx_serial
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [2:0] bit_index;
    reg [7:0] data_shifter;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state        <= IDLE;
            tx_serial    <= 1'b1; // Idle state line is HIGH
            tx_busy      <= 1'b0;
            tx_done      <= 1'b0;
            bit_index    <= 0;
            data_shifter <= 8'h00;
        end else begin
            tx_done <= 1'b0; // Default pulse

            case (state)
                IDLE: begin
                    tx_serial <= 1'b1;
                    tx_busy   <= 1'b0;
                    bit_index <= 0;
                    if (tx_start) begin
                        state        <= START;
                        data_shifter <= tx_data;
                        tx_busy      <= 1'b1;
                    end
                end

                START: begin
                    if (tick_tx) begin
                        tx_serial <= 1'b0; // Start bit is LOW
                        state     <= DATA;
                    end
                end

                DATA: begin
                    if (tick_tx) begin
                        tx_serial    <= data_shifter[bit_index];
                        if (bit_index == 3'd7) begin
                            bit_index <= 0;
                            state     <= STOP;
                        end else begin
                            bit_index <= bit_index + 1;
                        end
                    end
                end

                STOP: begin
                    if (tick_tx) begin
                        tx_serial <= 1'b1; // Stop bit is HIGH
                        tx_done   <= 1'b1;
                        tx_busy   <= 1'b0;
                        state     <= IDLE;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
