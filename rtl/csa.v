// 3. Carry Skip Adder (CSA / Bypass Adder)
// Block size = 4 bits, parameterized for N-bit (4, 8, 16, 32)
module csa #(parameter N = 16) (
    input  wire [N-1:0] A,
    input  wire [N-1:0] B,
    input  wire         Cin,
    output wire [N-1:0] Sum,
    output wire         Cout
);
    localparam BLOCKS = N / 4;
    wire [BLOCKS:0] block_c;
    assign block_c[0] = Cin;

    genvar b;
    generate
        for (b = 0; b < BLOCKS; b = b + 1) begin : gen_csa_blocks
            wire [3:0] ripple_c;
            wire [3:0] P_blk;
            wire       skip_select;

            assign P_blk = A[4*b+3 : 4*b] ^ B[4*b+3 : 4*b];
            assign skip_select = &P_blk; // Skip if all bits propagate

            // 4-bit ripple carry chain within the block
            assign ripple_c[0] = (A[4*b] & B[4*b]) | (block_c[b] & P_blk[0]);
            assign Sum[4*b]   = P_blk[0] ^ block_c[b];

            assign ripple_c[1] = (A[4*b+1] & B[4*b+1]) | (ripple_c[0] & P_blk[1]);
            assign Sum[4*b+1] = P_blk[1] ^ ripple_c[0];

            assign ripple_c[2] = (A[4*b+2] & B[4*b+2]) | (ripple_c[1] & P_blk[2]);
            assign Sum[4*b+2] = P_blk[2] ^ ripple_c[1];

            assign ripple_c[3] = (A[4*b+3] & B[4*b+3]) | (ripple_c[2] & P_blk[3]);
            assign Sum[4*b+3] = P_blk[3] ^ ripple_c[2];

            // 2:1 Bypass multiplexer
            assign block_c[b+1] = skip_select ? block_c[b] : ripple_c[3];
        end
    endgenerate

    assign Cout = block_c[BLOCKS];
endmodule
