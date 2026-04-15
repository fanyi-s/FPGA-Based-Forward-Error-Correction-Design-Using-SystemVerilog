
module rs15_11_decoder (
    input  logic [14:0] recv,        
    output logic [14:0] corrected,   
    output logic [10:0] data,        
    output logic        err,         
    output logic        uncorrectable
);


    localparam logic [4:0] G = 5'b1_0011;
    function automatic logic [3:0] div_rem (input logic [14:0] v);
        logic [14:0] r;
        int i;
        begin
            r = v;

            for (i = 14; i >= 4; i = i - 1) begin
                if (r[i] == 1'b1) begin
                    r[i]   = r[i]   ^ G[4]; // x^4
                    r[i-1] = r[i-1] ^ G[3]; // x^3
                    r[i-2] = r[i-2] ^ G[2]; // x^2
                    r[i-3] = r[i-3] ^ G[1]; // x^1
                    r[i-4] = r[i-4] ^ G[0]; // x^0
                end
            end

        
            div_rem = r[3:0];
        end
    endfunction

    function automatic int find_error_pos (input logic [3:0] syn);
        logic [14:0] e;
        logic [3:0]  rem;
        int pos;

        begin
            find_error_pos = -1; 

            for (pos = 0; pos < 15; pos = pos + 1) begin
                e       = 15'b0;
                e[pos]  = 1'b1;

                rem = div_rem(e);

                if (rem == syn) begin
                    find_error_pos = pos;
                end
            end
        end
    endfunction

    logic [3:0] syn;
    int         err_pos;

    always @* begin
        syn = div_rem(recv);

        corrected     = recv;
        err           = 1'b0;
        uncorrectable = 1'b0;

        if (syn == 4'b0000) begin
            err           = 1'b0;
            uncorrectable = 1'b0;
        end else begin
            err_pos = find_error_pos(syn);

            if (err_pos >= 0 && err_pos < 15) begin
                corrected[err_pos] = ~corrected[err_pos];
                err           = 1'b1;
                uncorrectable = 1'b0;
            end else begin
                err           = 1'b0;
                uncorrectable = 1'b1;
            end
        end
    end

    always @* begin
        data = corrected[14:4];
    end

endmodule
