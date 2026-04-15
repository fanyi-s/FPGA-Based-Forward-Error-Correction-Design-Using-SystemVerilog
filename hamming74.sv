
module encoder (
    input  wire [3:0] data_in,
    output wire [6:0] code_out
);
    wire d1 = data_in[0];
    wire d2 = data_in[1];
    wire d3 = data_in[2];
    wire d4 = data_in[3];

    wire p1 = d1 ^ d2 ^ d4;
    wire p2 = d1 ^ d3 ^ d4;
    wire p3 = d2 ^ d3 ^ d4;

   
    assign code_out = {d4, d3, d2, p3, d1, p2, p1};
endmodule


module syndrome (
    input  wire [6:0] recv,
    output wire [2:0] syn
);
    assign syn[0] = recv[0] ^ recv[2] ^ recv[4] ^ recv[6];
    assign syn[1] = recv[1] ^ recv[2] ^ recv[5] ^ recv[6];
    assign syn[2] = recv[3] ^ recv[4] ^ recv[5] ^ recv[6];
endmodule


module corrector (
    input  wire [6:0] recv,
    input  wire [2:0] syn,
    output wire [6:0] corrected
);
    reg [6:0] tmp;
    integer idx;

    always @* begin
        tmp = recv;
        if (syn != 3'b000) begin
            idx = syn - 1;      // 1..7 -> 0..6
            tmp[idx] = ~tmp[idx];
        end
    end

    assign corrected = tmp;
endmodule

module hamming74 (
    input  wire [3:0] data_in,
    input  wire [2:0] error_pos,     
    output wire [6:0] code_tx,
    output reg  [6:0] code_rx,
    output wire [6:0] code_corrected
);
    wire [2:0] syn;
    integer eidx;

    encoder   u_enc (.data_in(data_in), .code_out(code_tx));

    always @* begin
        code_rx = code_tx;
        if (error_pos != 3'b000) begin
            eidx = error_pos - 1;
            code_rx[eidx] = ~code_rx[eidx];
        end
    end

    syndrome  u_syn (.recv(code_rx), .syn(syn));
    corrector u_cor (.recv(code_rx), .syn(syn), .corrected(code_corrected));
endmodule
