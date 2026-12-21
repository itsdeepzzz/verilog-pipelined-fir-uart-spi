`timescale 1ns/1ps

module fir_pipelined #(
    parameter integer DATA_W = 16,
    parameter integer COEFF_W = 16,
    parameter integer FRAC_BITS = 14
) (
    input  wire                        clk,
    input  wire                        rst_n,
    input  wire                        in_valid,
    input  wire signed [DATA_W-1:0]    x_in,

    input  wire signed [COEFF_W-1:0]   h0,
    input  wire signed [COEFF_W-1:0]   h1,
    input  wire signed [COEFF_W-1:0]   h2,
    input  wire signed [COEFF_W-1:0]   h3,

    output reg                         out_valid,
    output reg  signed [DATA_W-1:0]    y_out
);
    localparam integer PROD_W = DATA_W + COEFF_W;
    localparam integer ACC_W  = PROD_W + 3;

    // Stage 1: Shift register (delay line)
    reg signed [DATA_W-1:0] d0, d1, d2, d3;
    reg                     v1;

    // Stage 2: Parallel multipliers (pipeline register)
    reg signed [PROD_W-1:0] p0, p1, p2, p3;
    reg                     v2;

    // Stage 3: Adder tree (balanced sum)
    reg signed [ACC_W-1:0]  sum_01, sum_23;
    reg                     v3;

    // Stage 4: Final accumulation + fixed-point scaling (rounding)
    reg signed [ACC_W-1:0]  acc_scaled;
    reg                     v4;

    wire signed [ACC_W-1:0] total_sum = sum_01 + sum_23;
    wire signed [ACC_W-1:0] round_bias = (FRAC_BITS > 0) ? (64'sd1 <<< (FRAC_BITS - 1)) : 0;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            d0 <= 0; d1 <= 0; d2 <= 0; d3 <= 0;
            v1 <= 1'b0;
            p0 <= 0; p1 <= 0; p2 <= 0; p3 <= 0;
            v2 <= 1'b0;
            sum_01 <= 0; sum_23 <= 0;
            v3 <= 1'b0;
            acc_scaled <= 0;
            v4 <= 1'b0;
            out_valid <= 1'b0;
            y_out <= 0;
        end else begin
            // Stage 1
            v1 <= in_valid;
            if (in_valid) begin
                d3 <= d2;
                d2 <= d1;
                d1 <= d0;
                d0 <= x_in;
            end

            // Stage 2
            v2 <= v1;
            p0 <= d0 * h0;
            p1 <= d1 * h1;
            p2 <= d2 * h2;
            p3 <= d3 * h3;

            // Stage 3
            v3 <= v2;
            sum_01 <= p0 + p1;
            sum_23 <= p2 + p3;

            // Stage 4
            v4 <= v3;
            acc_scaled <= (total_sum + round_bias) >>> FRAC_BITS;

            // Stage 5 (Output register with saturation check)
            out_valid <= v4;
            if (acc_scaled > 32767)
                y_out <= 16'sd32767;
            else if (acc_scaled < -32768)
                y_out <= -16'sd32768;
            else
                y_out <= acc_scaled[DATA_W-1:0];
        end
    end
endmodule    


`timescale 1ns/1ps

module uart_spi_framer #(
    parameter integer DATA_W = 16,
    parameter [7:0]   SYNC_BYTE = 8'hA5
) (
    input  wire                  clk,
    input  wire                  rst_n,
    input  wire                  in_valid,
    input  wire [DATA_W-1:0]     data_in,

    output reg                   frame_valid,
    output reg  [DATA_W+15:0]    frame_out   // [SYNC(8) | PAYLOAD(DATA_W) | XOR_CHK(8)]
);
    wire [7:0] low_byte  = data_in[7:0];
    wire [7:0] high_byte = (DATA_W > 8) ? data_in[15:8] : 8'h00;
    wire [7:0] chk       = SYNC_BYTE ^ low_byte ^ high_byte;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            frame_valid <= 1'b0;
            frame_out   <= 0;
        end else begin
            frame_valid <= in_valid;
            if (in_valid) begin
                frame_out <= {SYNC_BYTE, data_in, chk};
            end
        end
    end
endmodule
