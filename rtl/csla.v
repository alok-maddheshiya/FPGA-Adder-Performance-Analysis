// 4. Carry Select Adder (CSLA)
// Block size = 4 bits, parameterized for N-bit (4, 8, 16, 32)
module csla #(parameter N = 16) (
    input  wire [N-1:0] A,
    input  wire [N-1:0] B,
    input  wire         Cin,
    output wire [N-1:0] Sum,
    output wire         Cout
);
    localparam BLOCKS = N / 4;
    wire [BLOCKS:0] block_c;
    assign block_c[0] = Cin;

    // First 4-bit block computes directly with Cin
    wire [4:0] c0;
    assign c0[0] = Cin;
    genvar i;
    generate
        for (i = 0; i < 4; i = i + 1) begin : gen_first_blk
            assign Sum[i]   = A[i] ^ B[i] ^ c0[i];
            assign c0[i+1] = (A[i] & B[i]) | (c0[i] & (A[i] ^ B[i]));
        end
    endgenerate
    assign block_c[1] = c0[4];

    // Subsequent blocks compute for both Cin=0 and Cin=1 concurrently
    genvar b;
    generate
        for (b = 1; b < BLOCKS; b = b + 1) begin : gen_csla_blocks
            wire [3:0] sum0, sum1;
            wire [4:0] c_case0, c_case1;

            assign c_case0[0] = 1'b0;
            assign c_case1[0] = 1'b1;

            for (i = 0; i < 4; i = i + 1) begin : gen_dual_rca
                // Case Cin = 0
                assign sum0[i]       = A[4*b+i] ^ B[4*b+i] ^ c_case0[i];
                assign c_case0[i+1] = (A[4*b+i] & B[4*b+i]) | (c_case0[i] & (A[4*b+i] ^ B[4*b+i]));

                // Case Cin = 1
                assign sum1[i]       = A[4*b+i] ^ B[4*b+i] ^ c_case1[i];
                assign c_case1[i+1] = (A[4*b+i] & B[4*b+i]) | (c_case1[i] & (A[4*b+i] ^ B[4*b+i]));
            end

            // MUX selection controlled by previous stage carry
            assign Sum[4*b+3 : 4*b] = block_c[b] ? sum1 : sum0;
            assign block_c[b+1]     = block_c[b] ? c_case1[4] : c_case0[4];
        end
    endgenerate

    assign Cout = block_c[BLOCKS];
endmodule
