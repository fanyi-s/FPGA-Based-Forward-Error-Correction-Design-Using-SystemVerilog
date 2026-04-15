`timescale 1ns/1ps
`include "hamming74.sv"

module hamming74_tb;

    logic [3:0] data_in;
    logic [2:0] error_pos;
    logic [6:0] code_tx, code_rx, code_corrected;

    // DUT
    hamming74 dut (
        .data_in(data_in),
        .error_pos(error_pos),
        .code_tx(code_tx),
        .code_rx(code_rx),
        .code_corrected(code_corrected)
    );

    initial begin
        $dumpfile("hamming74_tb.vcd");
        $dumpvars(0, hamming74_tb);
    end
    
    initial begin
        $display("data  err  tx        rx        corrected");

        data_in   = 4'b0000;
        error_pos = 0;

        repeat (8) begin
            #10;
            error_pos = 0;
            #10;
            error_pos = $urandom_range(0,7);
            #10;
            data_in++;
        end

        #20;
        $finish;
    end

    initial begin
        $monitor("%b   %0d   %b   %b   %b",
                 data_in, error_pos, code_tx, code_rx, code_corrected);
    end

endmodule
