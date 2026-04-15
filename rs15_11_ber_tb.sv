`timescale 1ns/1ps
`include "rs15_11_encoder.sv"
`include "rs15_11_decoder.sv"
`include "rs15_11_comb.sv"
module rs15_11_ber_tb;


    logic [10:0] data_in;
    logic [14:0] err_mask;
    logic [14:0] codeword_tx;
    logic [14:0] codeword_rx;
    logic [14:0] corrected;
    logic [10:0] data_out;
    logic        err;
    logic        uncorrectable;


    integer i, j, k;
    integer total_bits;
    integer error_bits;
    integer file;

    real p;
    real ber;


    rs15_11_comb u_codec (
        .data_in       (data_in),
        .err_mask      (err_mask),
        .codeword_tx   (codeword_tx),
        .codeword_rx   (codeword_rx),
        .corrected     (corrected),
        .data_out      (data_out),
        .err           (err),
        .uncorrectable (uncorrectable)
    );


    function automatic integer count_ones_11(input logic [10:0] v);
        integer n;
        begin
            count_ones_11 = 0;
            for (n = 0; n < 11; n = n + 1) begin
                count_ones_11 = count_ones_11 + v[n];
            end
        end
    endfunction

    task automatic gen_err_mask(input real prob, output logic [14:0] mask);
        integer b;
        integer rand_int;
        begin
            mask = 15'b0;
            for (b = 0; b < 15; b = b + 1) begin
                rand_int = $urandom_range(0, 999999);
                if (rand_int < prob * 1000000.0)
                    mask[b] = 1'b1;
                else
                    mask[b] = 1'b0;
            end
        end
    endtask


    initial begin
        file = $fopen("ber_results_sv.csv", "w");
        if (file == 0) begin
            $display("ERROR: cannot open ber_results_sv.csv");
            $finish;
        end

        $fwrite(file, "p,ber\n");


        for (k = 0; k < 7; k = k + 1) begin
            case (k)
                0: p = 0.000;
                1: p = 0.001;
                2: p = 0.005;
                3: p = 0.010;
                4: p = 0.020;
                5: p = 0.050;
                6: p = 0.100;
                default: p = 0.000;
            endcase

            total_bits = 0;
            error_bits = 0;

 
            for (i = 0; i < 10000; i = i + 1) begin
                data_in = $urandom_range(0, 2047);

                gen_err_mask(p, err_mask);
                #1;
                error_bits = error_bits + count_ones_11(data_in ^ data_out);
                total_bits = total_bits + 11;
            end

            ber = error_bits * 1.0 / total_bits;

            $display("p = %0.4f, error_bits = %0d, total_bits = %0d, BER = %e",
                     p, error_bits, total_bits, ber);

            $fwrite(file, "%0.6f,%e\n", p, ber);
        end

        $fclose(file);
        $display("BER simulation finished. Results written to ber_results_sv.csv");
        $finish;
    end

endmodule