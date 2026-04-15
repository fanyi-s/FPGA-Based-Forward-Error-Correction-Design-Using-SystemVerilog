
module rs15_11_error_injector (
    input  logic [14:0] code_in,
    input  logic [14:0] err_mask,
    output logic [14:0] code_out
);
    assign code_out = code_in ^ err_mask;
endmodule

module rs15_11_comb (
    input  logic [10:0] data_in,
    input  logic [14:0] err_mask,
    output logic [14:0] codeword_tx,
    output logic [14:0] codeword_rx,
    output logic [14:0] corrected,
    output logic [10:0] data_out,
    output logic        err,
    output logic        uncorrectable
);
    logic [3:0] parity_dummy;

    rs15_11_encoder u_enc (
        .data_in    (data_in),
        .parity_out (parity_dummy),
        .codeword   (codeword_tx)
    );

    rs15_11_error_injector u_chan (
        .code_in  (codeword_tx),
        .err_mask (err_mask),
        .code_out (codeword_rx)
    );

    rs15_11_decoder u_dec (
        .recv         (codeword_rx),
        .corrected    (corrected),
        .data         (data_out),
        .err          (err),
        .uncorrectable(uncorrectable)
    );

endmodule
