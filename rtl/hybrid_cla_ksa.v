// ==============================================================================
// Hybrid CLA-KSA Adder (Sparse Kogge-Stone with 4-bit CLA Blocks)
// Parameterized for N = 4, 8, 16, 32
//
// Architecture:
//  - Stage 1: Local 4-bit CLA blocks compute block propagate (P_blk) & generate (G_blk)
//  - Stage 2: Kogge-Stone Parallel Prefix Network on block carries (Ultra-low delay)
//  - Stage 3: High-speed local parallel sum generation inside each 4-bit block
// ==============================================================================

module hybrid_cla_ksa #(
    parameter N = 4 // 4, 8, 16, 32
) (
    input  wire [N-1:0] A,
    input  wire [N-1:0] B,
    input  wire         Cin,
    output wire [N-1:0] Sum,
    output wire         Cout
);
    localparam BLOCKS = N / 4;
    localparam STAGES = (BLOCKS > 1) ? $clog2(BLOCKS) : 1;

    // Bit-level Generate & Propagate
    wire [N-1:0] p, g;
    assign p = A ^ B;
    assign g = A & B;

    // --------------------------------------------------------------------------
    // STAGE 1: 4-bit CLA Block Generate (G_blk) & Propagate (P_blk)
    // --------------------------------------------------------------------------
    wire [BLOCKS-1:0] P_blk, G_blk;

    genvar b;
    generate
        for (b = 0; b < BLOCKS; b = b + 1) begin : gen_cla_blocks
            localparam integer base = 4 * b;

            // Block Propagate = P3 & P2 & P1 & P0
            assign P_blk[b] = p[base+3] & p[base+2] & p[base+1] & p[base];

            // Block Generate = G3 | (P3 & G2) | (P3 & P2 & G1) | (P3 & P2 & P1 & G0)
            assign G_blk[b] = g[base+3] | 
                              (p[base+3] & g[base+2]) | 
                              (p[base+3] & p[base+2] & g[base+1]) | 
                              (p[base+3] & p[base+2] & p[base+1] & g[base]);
        end
    endgenerate

    // --------------------------------------------------------------------------
    // STAGE 2: Kogge-Stone Prefix Network on Block Carries
    // --------------------------------------------------------------------------
    wire [BLOCKS-1:0] P_tree [0:STAGES];
    wire [BLOCKS-1:0] G_tree [0:STAGES];
    wire [BLOCKS:0]   C_blk;

    assign P_tree[0] = P_blk;
    assign G_tree[0] = G_blk;

    genvar s, k;
    generate
        for (s = 0; s < STAGES; s = s + 1) begin : gen_ksa_tree
            localparam integer STEP = 1 << s;
            for (k = 0; k < BLOCKS; k = k + 1) begin : gen_ksa_nodes
                if (k >= STEP) begin
                    assign G_tree[s+1][k] = G_tree[s][k] | (P_tree[s][k] & G_tree[s][k - STEP]);
                    assign P_tree[s+1][k] = P_tree[s][k] & P_tree[s][k - STEP];
                end else begin
                    assign G_tree[s+1][k] = G_tree[s][k];
                    assign P_tree[s+1][k] = P_tree[s][k];
                end
            end
        end
    endgenerate

    // Global carry into each 4-bit block
    assign C_blk[0] = Cin;
    generate
        for (k = 0; k < BLOCKS; k = k + 1) begin : gen_block_carries
            assign C_blk[k+1] = G_tree[STAGES][k] | (P_tree[STAGES][k] & Cin);
        end
    endgenerate

    assign Cout = C_blk[BLOCKS];

    // --------------------------------------------------------------------------
    // STAGE 3: Local Sum & Intra-Block Carry Generation (Parallel CLA)
    // --------------------------------------------------------------------------
    wire [N-1:0] c_local;

    generate
        for (b = 0; b < BLOCKS; b = b + 1) begin : gen_local_sum
            localparam integer base = 4 * b;

            // Internal carries of 4-bit block using incoming C_blk[b]
            assign c_local[base]   = C_blk[b];
            assign c_local[base+1] = g[base] | (p[base] & C_blk[b]);
            assign c_local[base+2] = g[base+1] | 
                                     (p[base+1] & g[base]) | 
                                     (p[base+1] & p[base] & C_blk[b]);
            assign c_local[base+3] = g[base+2] | 
                                     (p[base+2] & g[base+1]) | 
                                     (p[base+2] & p[base+1] & g[base]) | 
                                     (p[base+2] & p[base+1] & p[base] & C_blk[b]);

            // Sum = Propagate XOR Carry
            assign Sum[base]   = p[base]   ^ c_local[base];
            assign Sum[base+1] = p[base+1] ^ c_local[base+1];
            assign Sum[base+2] = p[base+2] ^ c_local[base+2];
            assign Sum[base+3] = p[base+3] ^ c_local[base+3];
        end
    endgenerate

endmodule
