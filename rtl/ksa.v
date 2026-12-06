// 5. Kogge-Stone Adder (KSA)
// High-speed Parallel Prefix Adder, parameterized for N-bit (4, 8, 16, 32)
module ksa #(parameter N = 16) (
    input  wire [N-1:0] A,
    input  wire [N-1:0] B,
    input  wire         Cin,
    output wire [N-1:0] Sum,
    output wire         Cout
);
    localparam STAGES = $clog2(N);

    wire [N-1:0] P_stage [0:STAGES];
    wire [N-1:0] G_stage [0:STAGES];
    wire [N:0]   C;

    // Stage 0: Initial Generate & Propagate
    assign P_stage[0] = A ^ B;
    assign G_stage[0] = A & B;

    // Full Kogge-Stone Prefix Network
    genvar s, idx;
    generate
        for (s = 0; s < STAGES; s = s + 1) begin : gen_stages
            localparam integer STEP = 1 << s;
            for (idx = 0; idx < N; idx = idx + 1) begin : gen_nodes
                if (idx >= STEP) begin
                    // Black Cell: G = G_cur | (P_cur & G_prev)
                    assign G_stage[s+1][idx] = G_stage[s][idx] | (P_stage[s][idx] & G_stage[s][idx - STEP]);
                    assign P_stage[s+1][idx] = P_stage[s][idx] & P_stage[s][idx - STEP];
                end else begin
                    // Pass-through Buffer
                    assign G_stage[s+1][idx] = G_stage[s][idx];
                    assign P_stage[s+1][idx] = P_stage[s][idx];
                end
            end
        end
    endgenerate

    // Final Carry Generation
    assign C[0] = Cin;
    generate
        for (idx = 0; idx < N; idx = idx + 1) begin : gen_final_carry
            assign C[idx+1] = G_stage[STAGES][idx] | (P_stage[STAGES][idx] & Cin);
            assign Sum[idx] = P_stage[0][idx] ^ C[idx];
        end
    endgenerate

    assign Cout = C[N];
endmodule
