`timescale 1ns/1ps
`include "rs15_11_encoder.sv"
`include "rs15_11_decoder.sv"
`include "rs15_11_comb.sv"

module rs15_11_comb_tb;

    logic [10:0] data_in;
    logic [14:0] err_mask;

    logic [14:0] codeword_tx;
    logic [14:0] codeword_rx;
    logic [14:0] corrected;
    logic [10:0] data_out;
    logic        err;
    logic        uncorrectable;

    rs15_11_comb dut (
        .data_in      (data_in),
        .err_mask     (err_mask),
        .codeword_tx  (codeword_tx),
        .codeword_rx  (codeword_rx),
        .corrected    (corrected),
        .data_out     (data_out),
        .err          (err),
        .uncorrectable(uncorrectable)
    );

    int flip_pos;
    int detected_flip;
    int i;

    initial begin


        data_in = 11'b10110100101;

        err_mask = 15'b0;
        flip_pos = $urandom_range(0, 14);
        err_mask[flip_pos] = 1'b1;

        #1; 

        detected_flip = -1;
        for (i = 0; i < 15; i = i + 1) begin
            if (codeword_rx[i] != corrected[i]) begin
                detected_flip = i;
            end
        end

        $display("data_in        = %011b", data_in);
        $display("codeword_tx    = %015b", codeword_tx);
        $display("err_mask       = %015b", err_mask);
        $display("codeword_rx    = %015b", codeword_rx);
        $display("corrected      = %015b", corrected);
        $display("injected flip  = %0d", flip_pos);
        $display("detected flip  = %0d", detected_flip);
        $display("err            = %0d", err);
        $display("uncorrectable  = %0d", uncorrectable);
        $display("data_out       = %011b", data_out);

        if (data_out == data_in && err && !uncorrectable)
            $display("PASS: single-bit error corrected");
        else
            $display("FAIL: decoding error");

        $finish;
    end

endmodule
