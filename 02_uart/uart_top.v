// Top-level UART Module integrating Baud Rate Generator, TX, and RX

module uart_top #(
    parameter CLK_FREQ = 50000000,
    parameter BAUD_RATE = 115200
)(
    input  wire       clk,
    input  wire       rst_n,
    // TX interface
    input  wire       tx_start,
    input  wire [7:0] tx_data,
    output wire       tx_busy,
    output wire       tx_done,
    output wire       tx_serial,
    // RX interface
    input  wire       rx_serial,
    output wire [7:0] rx_data,
    output wire       rx_ready,
    output wire       frame_error
);

    wire tick_rx;
    wire tick_tx;

    // Instantiate Baud Rate Generator
    baud_gen #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) baud_inst (
        .clk(clk),
        .rst_n(rst_n),
        .tick_rx(tick_rx),
        .tick_tx(tick_tx)
    );

    // Instantiate UART Transmitter
    uart_tx tx_inst (
        .clk(clk),
        .rst_n(rst_n),
        .tx_start(tx_start),
        .tick_tx(tick_tx),
        .tx_data(tx_data),
        .tx_busy(tx_busy),
        .tx_done(tx_done),
        .tx_serial(tx_serial)
    );

    // Instantiate UART Receiver
    uart_rx rx_inst (
        .clk(clk),
        .rst_n(rst_n),
        .rx_serial(rx_serial),
        .tick_rx(tick_rx),
        .rx_data(rx_data),
        .rx_ready(rx_ready),
        .frame_error(frame_error)
    );

endmodule
