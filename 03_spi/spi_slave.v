// SPI Slave Controller

module spi_slave #(
    parameter CPOL = 1'b0,
    parameter CPHA = 1'b0
)(
    input  wire       clk,
    input  wire       rst_n,
    // SPI Bus Lines
    input  wire       sclk,
    input  wire       cs_n,
    input  wire       mosi,
    output reg        miso,
    // Slave Internal Interface
    input  wire [7:0] tx_data,
    output reg  [7:0] rx_data,
    output reg        rx_done
);

    reg [2:0] bit_cnt;
    reg [7:0] shift_tx;
    reg [7:0] shift_rx;

    // Detect sclk edges
    reg sclk_d0, sclk_d1;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            sclk_d0 <= CPOL;
            sclk_d1 <= CPOL;
        end else begin
            sclk_d0 <= sclk;
            sclk_d1 <= sclk_d0;
        end
    end

    wire posedge_sclk = (sclk_d0 == 1'b1) && (sclk_d1 == 1'b0);
    wire negedge_sclk = (sclk_d0 == 1'b0) && (sclk_d1 == 1'b1);

    wire sample_edge = (CPOL == 1'b0) ? ((CPHA == 1'b0) ? posedge_sclk : negedge_sclk) :
                                        ((CPHA == 1'b0) ? negedge_sclk : posedge_sclk);
    wire shift_edge  = (CPOL == 1'b0) ? ((CPHA == 1'b0) ? negedge_sclk : posedge_sclk) :
                                        ((CPHA == 1'b0) ? posedge_sclk : negedge_sclk);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            bit_cnt  <= 3'd7;
            shift_tx <= 8'h00;
            shift_rx <= 8'h00;
            rx_data  <= 8'h00;
            rx_done  <= 1'b0;
            miso     <= 1'b0;
        end else begin
            rx_done <= 1'b0;

            if (cs_n) begin
                bit_cnt  <= 3'd7;
                shift_tx <= tx_data;
                miso     <= (CPHA == 1'b0) ? tx_data[7] : 1'b0;
            end else begin
                if (sample_edge) begin
                    shift_rx[bit_cnt] <= mosi;
                end

                if (shift_edge) begin
                    if (bit_cnt == 0) begin
                        rx_data  <= shift_rx;
                        rx_done  <= 1'b1;
                        bit_cnt  <= 3'd7;
                        shift_tx <= tx_data;
                        miso     <= tx_data[7];
                    end else begin
                        bit_cnt <= bit_cnt - 1;
                        miso    <= shift_tx[bit_cnt - 1];
                    end
                end
            end
        end
    end

endmodule
