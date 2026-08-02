// SPI Master Controller (Supports CPOL & CPHA Modes 0, 1, 2, 3)

module spi_master #(
    parameter CPOL = 1'b0, // Clock Polarity (0: idle LOW, 1: idle HIGH)
    parameter CPHA = 1'b0, // Clock Phase (0: sample on 1st edge, 1: sample on 2nd edge)
    parameter CLK_DIV = 4  // SCLK division ratio (clk / (2 * CLK_DIV))
)(
    input  wire       clk,
    input  wire       rst_n,
    input  wire       start,
    input  wire [7:0] tx_data,
    output reg  [7:0] rx_data,
    output reg        busy,
    output reg        done,
    // Physical SPI Bus Lines
    output reg        sclk,
    output reg        cs_n,
    output reg        mosi,
    input  wire       miso
);

    localparam IDLE     = 2'b00;
    localparam TRANSFER = 2'b01;
    localparam FINISH   = 2'b10;

    reg [1:0] state;
    reg [7:0] clk_cnt;
    reg [2:0] bit_cnt;
    reg [7:0] shift_tx;
    reg [7:0] shift_rx;
    reg       sclk_reg;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state    <= IDLE;
            cs_n     <= 1'b1;
            sclk     <= CPOL;
            sclk_reg <= CPOL;
            mosi     <= 1'b0;
            rx_data  <= 8'h00;
            busy     <= 1'b0;
            done     <= 1'b0;
            clk_cnt  <= 0;
            bit_cnt  <= 0;
            shift_tx <= 8'h00;
            shift_rx <= 8'h00;
        end else begin
            done <= 1'b0; // Pulse output

            case (state)
                IDLE: begin
                    cs_n     <= 1'b1;
                    sclk     <= CPOL;
                    sclk_reg <= CPOL;
                    busy     <= 1'b0;
                    clk_cnt  <= 0;
                    bit_cnt  <= 3'd7;

                    if (start) begin
                        state    <= TRANSFER;
                        cs_n     <= 1'b0;
                        busy     <= 1'b1;
                        shift_tx <= tx_data;
                        shift_rx <= 8'h00;
                        if (CPHA == 1'b0) begin
                            mosi <= tx_data[7]; // Setup MSB immediately for CPHA=0
                        end
                    end
                end

                TRANSFER: begin
                    if (clk_cnt == CLK_DIV - 1) begin
                        clk_cnt  <= 0;
                        sclk_reg <= ~sclk_reg;
                        sclk     <= ~sclk_reg;

                        // Check sampling vs shift edge
                        if ((sclk_reg == CPOL) ^ CPHA) begin
                            // Sampling edge
                            shift_rx[bit_cnt] <= miso;
                        end else begin
                            // Shifting edge
                            if (CPHA == 1'b1) begin
                                mosi <= shift_tx[bit_cnt];
                            end
                            if (bit_cnt == 0) begin
                                state <= FINISH;
                            end else begin
                                bit_cnt <= bit_cnt - 1;
                                if (CPHA == 1'b0) begin
                                    mosi <= shift_tx[bit_cnt - 1];
                                end
                            end
                        end
                    end else begin
                        clk_cnt <= clk_cnt + 1;
                    end
                end

                FINISH: begin
                    if (clk_cnt == CLK_DIV - 1) begin
                        cs_n    <= 1'b1;
                        sclk    <= CPOL;
                        busy    <= 1'b0;
                        done    <= 1'b1;
                        rx_data <= shift_rx;
                        state   <= IDLE;
                    end else begin
                        clk_cnt <= clk_cnt + 1;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
