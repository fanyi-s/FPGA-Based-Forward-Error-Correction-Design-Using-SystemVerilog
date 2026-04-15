
module rs15_11_seq (
    input  logic clk,
    input  logic rst,


    output logic [3:0]  index,       
    output logic [3:0]  error_pos,    
    output logic [14:0] err_mask_cur, 
    output logic [14:0] codeword_tx,
    output logic [14:0] codeword_rx,
    output logic [14:0] corrected,
    output logic [10:0] data_out,
    output logic        err,
    output logic        uncorrectable
);

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            index <= 4'd0;
        end else begin
            if (index == 4'd3)
                index <= 4'd0;
            else
                index <= index + 4'd1;
        end
    end

    logic [10:0] data_reg;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            data_reg <= 11'd0;
        end else begin
            case (index)
                4'd0: data_reg <= 11'b000_0000_0001;
                4'd1: data_reg <= 11'b000_0000_0010;
                4'd2: data_reg <= 11'b000_0000_0100;
                4'd3: data_reg <= 11'b000_0000_1000;
                default: data_reg <= 11'b000_0000_0000;
            endcase
        end
    end

    assign data_cur = data_reg;

    always_ff @(posedge clk or posedge rst) begin
        if (rst) begin
            error_pos <= 4'd0;
        end else begin
            error_pos <= $urandom_range(0, 14);
        end
    end

    always_comb begin
        err_mask_cur = '0;                  
        err_mask_cur[error_pos] = 1'b1;     
    end

    rs15_11_comb u_codec (
        .data_in      (data_reg),
        .err_mask     (err_mask_cur),
        .codeword_tx  (codeword_tx),
        .codeword_rx  (codeword_rx),
        .corrected    (corrected),
        .data_out     (data_out),
        .err          (err),
        .uncorrectable(uncorrectable)
    );

endmodule
