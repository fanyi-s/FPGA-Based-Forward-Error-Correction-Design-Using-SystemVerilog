`timescale 1ns/1ps
`include "rs15_11_decoder.sv"

module rs15_11_decoder_tb;

    logic [14:0] recv;
    logic [14:0] corrected;
    logic [10:0] data;
    logic        err;
    logic        uncorrectable;

    rs15_11_decoder dut (
        .recv          (recv),
        .corrected     (corrected),
        .data          (data),
        .err           (err),
        .uncorrectable (uncorrectable)
    );

    logic [14:0] codeword;

    int i;
    int flip_pos; 

    initial begin
        $display(" Decoder-only single test start ");

        codeword = 15'b011100010010101;

        recv = codeword;
        #1;  


        flip_pos = -1; 
        for (i = 0; i < 15; i = i + 1) begin
            if (recv[i] != corrected[i]) begin
                flip_pos = i;
            end
        end

        $display("received  = %015b", recv);
        $display("corrected = %015b", corrected);
        $display("flip_pos  = %0d",   flip_pos);

        $finish;
    end

endmodule
