
module rs15_11_encoder (
    input  logic [10:0] data_in,     
    output logic [3:0]  parity_out,  
    output logic [14:0] codeword     
);

    localparam int N = 15;             
    localparam int K = 11;             
    localparam int R = N - K;         


    localparam logic [4:0] G = 5'b1_0011;

    logic [14:0] shifted;
    logic [3:0]  remainder;
    logic [14:0] remainder_poly;


    function automatic logic [3:0] rs15_11_remainder (
        input logic [14:0] dividend
    );
        logic   [14:0] r;
        integer        i;

        begin
            r = dividend;

            for (i = 14; i >= 4; i = i - 1) begin
                if (r[i] == 1'b1) begin
                    r[i]   = r[i]   ^ G[4]; 
                    r[i-1] = r[i-1] ^ G[3]; 
                    r[i-2] = r[i-2] ^ G[2]; 
                    r[i-3] = r[i-3] ^ G[1]; 
                    r[i-4] = r[i-4] ^ G[0]; 
                end
            end

            rs15_11_remainder = r[3:0];  
        end
    endfunction



    always @* begin

        shifted = {data_in, 4'b0000};

        remainder = rs15_11_remainder(shifted);

        remainder_poly = {11'b00000000000, remainder};

        codeword   = shifted ^ remainder_poly;

        parity_out = remainder;
    end

endmodule
