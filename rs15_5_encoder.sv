
module rs15_5_encoder (
    input  logic [5*4-1:0]  data_in,     
    output logic [15*4-1:0] codeword_out   
);


    localparam logic [3:0] ALPHA_TO [0:14] = '{
        4'h1, // α^0 = 1
        4'h2, // α^1
        4'h4, // α^2
        4'h8, // α^3
        4'h3, // α^4
        4'h6, // α^5
        4'hC, // α^6
        4'hB, // α^7
        4'h5, // α^8
        4'hA, // α^9
        4'h7, // α^10
        4'hE, // α^11
        4'hF, // α^12
        4'hD, // α^13
        4'h9  // α^14
    };


    localparam logic [3:0] LOG [0:15] = '{
        4'd0,  // 0 (unused)
        4'd0,  // 1 = α^0
        4'd1,  // 2 = α^1
        4'd4,  // 3 = α^4
        4'd2,  // 4 = α^2
        4'd8,  // 5 = α^8
        4'd5,  // 6 = α^5
        4'd10, // 7 = α^10
        4'd3,  // 8 = α^3
        4'd14, // 9 = α^14
        4'd9,  // 10 = α^9
        4'd7,  // 11 = α^7
        4'd6,  // 12 = α^6
        4'd13, // 13 = α^13
        4'd11, // 14 = α^11
        4'd12  // 15 = α^12
    };


    localparam logic [3:0] G [0:10] = '{
        4'h7, // x^0
        4'h2, // x^1
        4'hC, // x^2 (12)
        4'h2, // x^3
        4'h4, // x^4
        4'h9, // x^5
        4'hC, // x^6
        4'hA, // x^7 (10)
        4'h8, // x^8
        4'h4, // x^9
        4'h1  // x^10
    };

    function automatic logic [3:0] gf16_mul(
        input logic [3:0] a,
        input logic [3:0] b
    );
        logic [4:0] sum; // up to 0..28
        begin
            if (a == 4'd0 || b == 4'd0) begin
                gf16_mul = 4'd0;
            end
            else begin
                sum = LOG[a] + LOG[b];
                if (sum >= 15)
                    sum = sum - 15;
                gf16_mul = ALPHA_TO[sum[3:0]];
            end
        end
    endfunction
-
    always_comb begin
       
        logic [3:0] msg [0:4];
        for (int i = 0; i < 5; i++) begin
            msg[i] = data_in[4*i +: 4]; 
        end

    
        logic [3:0] D [0:14];
        for (int i = 0; i < 15; i++) begin
            D[i] = 4'd0;
        end

 
        for (int i = 0; i < 5; i++) begin
            D[10 + i] = msg[i];
        end


        for (int p = 14; p >= 10; p--) begin
            logic [3:0] coef;
            coef = D[p];
            if (coef != 4'd0) begin
                int shift;
                shift = p - 10;
                for (int j = 0; j <= 10; j++) begin
                    D[shift + j] = D[shift + j] ^ gf16_mul(coef, G[j]);
                end
            end
        end

        logic [3:0] C [0:14];

        for (int i = 0; i < 15; i++) begin
            C[i] = 4'd0;
        end


        for (int i = 0; i < 10; i++) begin
            C[i] = D[i];
        end


        for (int i = 0; i < 5; i++) begin
            C[10 + i] = C[10 + i] ^ msg[i];
        end

        for (int i = 0; i < 15; i++) begin
            codeword_out[4*i +: 4] = C[i];
        end
    end

endmodule
