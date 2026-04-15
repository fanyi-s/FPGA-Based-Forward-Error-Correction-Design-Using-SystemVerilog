`timescale 1ps/1ps
`include "rs15_11_encoder.sv"

module rs15_11_encoder_tb;


    logic [10:0] data_in;
    logic [3:0]  parity_out;
    logic [14:0] codeword;

    rs15_11_encoder dut (
        .data_in   (data_in),
        .parity_out(parity_out),
        .codeword  (codeword)
    );

    initial begin
        $display(" Simple RS/BCH (15,11) Encoder Test ");
        $display(" g(x) = x^4 + x + 1");

        data_in = 11'b01100011100; 
        #1;

        $display("Input message m      = %b", data_in);
        $display("Output parity bits   = %b", parity_out);
        $display("Output codeword c    = %b", codeword);

        $finish;
    end

endmodule
