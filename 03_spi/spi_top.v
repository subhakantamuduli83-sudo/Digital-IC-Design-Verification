// SPI Top Wrapper connecting Master and Slave

module spi_top #(
    parameter CPOL = 1'b0,
    parameter CPHA = 1'b0,
    parameter CLK_DIV = 4
)(
    input  wire       clk,
    input  wire       rst_n,
    // Master Interface
    input  wire       master_start,
    input  wire [7:0] master_tx_data,
    output wire [7:0] master_rx_data,
    output wire       master_busy,
    output wire       master_done,
    // Slave Interface
    input  wire [7:0] slave_tx_data,
    output wire [7:0] slave_rx_data,
    output wire       slave_rx_done
);

    wire sclk;
    wire cs_n;
    wire mosi;
    wire miso;

    spi_master #(
        .CPOL(CPOL),
        .CPHA(CPHA),
        .CLK_DIV(CLK_DIV)
    ) master_inst (
        .clk(clk),
        .rst_n(rst_n),
        .start(master_start),
        .tx_data(master_tx_data),
        .rx_data(master_rx_data),
        .busy(master_busy),
        .done(master_done),
        .sclk(sclk),
        .cs_n(cs_n),
        .mosi(mosi),
        .miso(miso)
    );

    spi_slave #(
        .CPOL(CPOL),
        .CPHA(CPHA)
    ) slave_inst (
        .clk(clk),
        .rst_n(rst_n),
        .sclk(sclk),
        .cs_n(cs_n),
        .mosi(mosi),
        .miso(miso),
        .tx_data(slave_tx_data),
        .rx_data(slave_rx_data),
        .rx_done(slave_rx_done)
    );

endmodule
