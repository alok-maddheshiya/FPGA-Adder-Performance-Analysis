// 7. Han-Carlson Adder (HCA)
// Balanced Area-Delay Parallel Prefix Adder, parameterized for N-bit (4, 8, 16, 32)
module hca #(parameter N = 16) (
    input  wire [N-1:0] A,
    input  wire [N-1:0] B,
    input  wire         Cin,
    output wire [N-1:0] Sum,
    output wire         Cout
);
    wire [N-1:0] P0, G0;
    assign P0 = A ^ B;
    assign G0 = A & B;

    // Stage 1: Pre-processing (odd bits combined with previous even bit)
    wire [N-1:0] P1, G1;
    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : gen_lvl1
            if (i % 2 == 1) begin
                assign G1[i] = G0[i] | (P0[i] & G0[i-1]);
                assign P1[i] = P0[i] & P0[i-1];
            end else begin
                assign G1[i] = G0[i];
                assign P1[i] = P0[i];
            end
        end
    endgenerate

    // Mid Stages: Kogge-Stone style reduction on odd indices only
    localparam MID_STAGES = $clog2(N) - 1;
    wire [N-1:0] P_mid [0:MID_STAGES];
    wire [N-1:0] G_mid [0:MID_STAGES];

    assign P_mid[0] = P1;
    assign G_mid[0] = G1;

    genvar s, idx;
    generate
        for (s = 0; s < MID_STAGES; s = s + 1) begin : gen_mid_stages
            localparam integer SPAN = 2 << s; // 2, 4, 8, 16...
            for (idx = 0; idx < N; idx = idx + 1) begin : gen_mid_nodes
                if ((idx % 2 == 1) && (idx >= SPAN)) begin
                    assign G_mid[s+1][idx] = G_mid[s][idx] | (P_mid[s][idx] & G_mid[s][idx - SPAN]);
                    assign P_mid[s+1][idx] = P_mid[s][idx] & P_mid[s][idx - SPAN];
                end else begin
                    assign G_mid[s+1][idx] = G_mid[s][idx];
                    assign P_mid[s+1][idx] = P_mid[s][idx];
                end
            end
        end
    endgenerate

    // Final Stage: Post-processing & Distribution to even positions
    wire [N:0] C;
    assign C[0] = Cin;
    generate
        for (i = 0; i < N; i = i + 1) begin : gen_hca_out
            wire g_final, p_final;
            if (i % 2 == 1) begin
                assign g_final = G_mid[MID_STAGES][i];
                assign p_final = P_mid[MID_STAGES][i];
            end else if (i == 0) begin
                assign g_final = G0[0];
                assign p_final = P0[0];
            end else begin
                assign g_final = G0[i] | (P0[i] & G_mid[MID_STAGES][i-1]);
                assign p_final = P0[i] & P_mid[MID_STAGES][i-1];
            end

            assign C[i+1] = g_final | (p_final & Cin);
            assign Sum[i] = P0[i] ^ C[i];
        end
    endgenerate

    assign Cout = C[N];
endmodule
