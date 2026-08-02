// UART Baud Rate Generator
// Generates tick pulses for TX (1x baud) and RX (16x oversampling baud)

module baud_gen #(
    parameter CLK_FREQ = 50000000, // 50 MHz default system clock
    parameter BAUD_RATE = 115200   // Target baud rate
)(
    input  wire clk,
    input  wire rst_n,
    output reg  tick_rx,           // 16x Baud tick pulse for RX
    output reg  tick_tx            // 1x Baud tick pulse for TX
);

    localparam RX_LIMIT = CLK_FREQ / (BAUD_RATE * 16);
    localparam TX_LIMIT = CLK_FREQ / BAUD_RATE;

    reg [$clog2(RX_LIMIT)-1:0] count_rx;
    reg [$clog2(TX_LIMIT)-1:0] count_tx;

    // RX 16x baud generator
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count_rx <= 0;
            tick_rx  <= 1'b0;
        end else begin
            if (count_rx == RX_LIMIT - 1) begin
                count_rx <= 0;
                tick_rx  <= 1'b1;
            end else begin
                count_rx <= count_rx + 1;
                tick_rx  <= 1'b0;
            end
        end
    end

    // TX 1x baud generator
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count_tx <= 0;
            tick_tx  <= 1'b0;
        end else begin
            if (count_tx == TX_LIMIT - 1) begin
                count_tx <= 0;
                tick_tx  <= 1'b1;
            end else begin
                count_tx <= count_tx + 1;
                tick_tx  <= 1'b0;
            end
        end
    end

endmodule
