`timescale 1ns/1ps

module tb_p2_top;
    reg clk = 0;
    reg rst_n = 0;
    reg in_valid = 0;
    reg signed [15:0] x_in = 0;

    // Q1.14 moving average weights (~0.25 each => 4096 in Q14)
    reg signed [15:0] h0 = 16'sd4096;
    reg signed [15:0] h1 = 16'sd4096;
    reg signed [15:0] h2 = 16'sd4096;
    reg signed [15:0] h3 = 16'sd4096;

    wire fir_valid;
    wire signed [15:0] y_out;

    wire frame_valid;
    wire [31:0] frame_out;

    fir_pipelined #(.DATA_W(16), .COEFF_W(16), .FRAC_BITS(14)) dut_fir (
        .clk(clk), .rst_n(rst_n), .in_valid(in_valid), .x_in(x_in),
        .h0(h0), .h1(h1), .h2(h2), .h3(h3),
        .out_valid(fir_valid), .y_out(y_out)
    );

    uart_spi_framer #(.DATA_W(16), .SYNC_BYTE(8'hA5)) dut_frame (
        .clk(clk), .rst_n(rst_n), .in_valid(fir_valid), .data_in(y_out),
        .frame_valid(frame_valid), .frame_out(frame_out)
    );

    always #5 clk = ~clk; // 100 MHz clock (10 ns period)

    integer i;
    initial begin
        $dumpfile("p2_wave.vcd");
        $dumpvars(0, tb_p2_top);

        #20 rst_n = 1;

        // Impulse test: 1.0 in Q14 = 16384
        @(posedge clk); in_valid <= 1; x_in <= 16'sd16384;
        @(posedge clk); x_in <= 16'sd0;
        for (i = 0; i < 12; i = i + 1) begin
            @(posedge clk);
            if (frame_valid)
                $display("t=%0t | y_out=%0d | frame=0x%h", $time, y_out, frame_out);
        end

        in_valid <= 0;
        #40 $finish;
    end
endmodule
