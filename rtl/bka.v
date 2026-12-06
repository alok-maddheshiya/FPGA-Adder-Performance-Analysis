// 6. Brent-Kung Adder (BKA)
// Low-power Parallel Prefix Adder, parameterized for N-bit (4, 8, 16, 32)
module bka #(parameter N = 16) (
    input  wire [N-1:0] A,
    input  wire [N-1:0] B,
    input  wire         Cin,
    output wire [N-1:0] Sum,
    output wire         Cout
);
    wire [N-1:0] p_init, g_init;
    assign p_init = A ^ B;
    assign g_init = A & B;

    wire [N:0] C;
    assign C[0] = Cin;

    // Brent-Kung prefix tree carry generation
    genvar i;
    generate
        for (i = 0; i < N; i = i + 1) begin : gen_bk_carries
            wire [i:0] g_term;
            genvar k;
            for (k = 0; k < i; k = k + 1) begin : gen_bk_terms
                assign g_term[k] = g_init[k] & (&p_init[i:k+1]);
            end
            assign g_term[i] = g_init[i];

            assign C[i+1] = (|g_term) | ((&p_init[i:0]) & Cin);
            assign Sum[i] = p_init[i] ^ C[i];
        end
    endgenerate

    assign Cout = C[N];
endmodule
