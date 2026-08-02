// UART Receiver Module with 16x Oversampling
// Receives 8N1 serial frames (Start bit, 8 data bits, Stop bit)

module uart_rx (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       rx_serial,
    input  wire       tick_rx,      // 16x Baud tick
    output reg  [7:0] rx_data,
    output reg        rx_ready,
    output reg        frame_error
);

    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [3:0] s_count;   // Sample tick counter (0 to 15)
    reg [2:0] bit_index; // Bit index counter (0 to 7)
    reg [7:0] rx_shifter;
    reg       rx_sync0, rx_sync1; // 2-stage synchronizer to avoid metastability

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            rx_sync0 <= 1'b1;
            rx_sync1 <= 1'b1;
        end else begin
            rx_sync0 <= rx_serial;
            rx_sync1 <= rx_sync0;
        end
    end

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state       <= IDLE;
            s_count     <= 0;
            bit_index   <= 0;
            rx_data     <= 8'h00;
            rx_ready    <= 1'b0;
            frame_error <= 1'b0;
            rx_shifter  <= 8'h00;
        end else begin
            rx_ready <= 1'b0; // Pulse output

            case (state)
                IDLE: begin
                    s_count   <= 0;
                    bit_index <= 0;
                    if (rx_sync1 == 1'b0) begin // Detect falling edge (Start bit)
                        state   <= START;
                        s_count <= 0;
                    end
                end

                START: begin
                    if (tick_rx) begin
                        if (s_count == 7) begin // Mid-point of start bit
                            s_count   <= 0;
                            bit_index <= 0;
                            state     <= DATA;
                        end else begin
                            s_count <= s_count + 1;
                        end
                    end
                end

                DATA: begin
                    if (tick_rx) begin
                        if (s_count == 15) begin // Mid-point of data bit
                            s_count <= 0;
                            rx_shifter[bit_index] <= rx_sync1;
                            if (bit_index == 3'd7) begin
                                state <= STOP;
                            end else begin
                                bit_index <= bit_index + 1;
                            end
                        end else begin
                            s_count <= s_count + 1;
                        end
                    end
                end

                STOP: begin
                    if (tick_rx) begin
                        if (s_count == 15) begin // Mid-point of stop bit
                            if (rx_sync1 == 1'b1) begin
                                rx_data     <= rx_shifter;
                                rx_ready    <= 1'b1;
                                frame_error <= 1'b0;
                            end else begin
                                frame_error <= 1'b1; // Framing error
                            end
                            state <= IDLE;
                        end else begin
                            s_count <= s_count + 1;
                        end
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
