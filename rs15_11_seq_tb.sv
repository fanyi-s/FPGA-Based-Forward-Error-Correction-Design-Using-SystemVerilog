`timescale 1ns/1ps
`include "rs15_11_encoder.sv"
`include "rs15_11_decoder.sv"
`include "rs15_11_comb.sv"
`include "rs15_11_seq.sv"

module rs15_11_seq_tb;
    logic clk;
    logic rst;

    logic [3:0]  index;
    logic [10:0] data_cur;
    logic [3:0]  error_pos;
    logic [14:0] err_mask_cur;
    logic [14:0] codeword_tx;
    logic [14:0] codeword_rx;
    logic [14:0] corrected;
    logic [10:0] data_out;
    logic        err;
    logic        uncorrectable;

    rs15_11_seq dut (
        .clk          (clk),
        .rst          (rst),
        .index        (index),
        .data_cur     (data_cur),
        .error_pos    (error_pos),
        .err_mask_cur (err_mask_cur),
        .codeword_tx  (codeword_tx),
        .codeword_rx  (codeword_rx),
        .corrected    (corrected),
        .data_out     (data_out),
        .err          (err),
        .uncorrectable(uncorrectable)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        $dumpfile("rs15_11_seq_tb.vcd");   
        $dumpvars(0, rs15_11_seq_tb);      
    end

    initial begin
        rst = 1;
        #20;
        rst = 0;

        repeat (20) begin
            @(posedge clk);
            $display("t=%0t idx=%0d data=%b err_pos=%0d err_mask=%b tx=%b rx=%b corr=%b out=%b err=%0d uncorr=%0d",
                      $time, index, data_cur, error_pos, err_mask_cur,
                      codeword_tx, codeword_rx, corrected, data_out, err, uncorrectable);
        end

        $finish;
    end
endmodule