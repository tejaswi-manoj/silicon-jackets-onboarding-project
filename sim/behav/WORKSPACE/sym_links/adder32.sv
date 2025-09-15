/*
* Module describing a 32-bit ripple carry adder, with no carry output or input
*/

module adder32 import calculator_pkg::*; (
    // port list or port declaration - input and output signals of module
    input logic [DATA_W - 1 : 0] a_i, 
    input logic [DATA_W - 1 : 0] b_i,
    output logic [DATA_W - 1 : 0] sum_o
);

    logic [DATA_W-1:0] carry;

    //TODO: use a generate block to chain together 32 full adders. 
    // Imagine you are connecting 32 single-bit adder modules together. 

    genvar i;
    generate

        full_adder u1 (.a(a_i[0]), .b(b_i[0]), .cin('0), .s(sum_o[0]), .cout(carry[0]));

        for (i=1; i<DATA_W; i = i+1) begin: adder_loop
            full_adder u (.a(a_i[i]), .b(b_i[i]), .cin(carry[i-1]), .s(sum_o[i]), .cout(carry[i]));
        end
        
    endgenerate

endmodule