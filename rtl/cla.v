// 2. Carry Look Ahead Adder (CLA)
// Parameterized for N-bit addition (4, 8, 16, 32)
module cla #(parameter N = 16) (
    input  wire [N-1:0] A,
    input  wire [N-1:0] B,
    input  wire         Cin,
    output wire [N-1:0] Sum,
    output wire         Cout
);
    wire [N-1:0] P, G;
    wire [N:0]   C;

    assign P = A ^ B; // Propagate
    assign G = A & B; // Generate
    assign C[0] = Cin;

    // Parallel carry calculation
    genvar i, j;
    generate
        for (i = 0; i < N; i = i + 1) begin : gen_cla_carry
            wire [i:0] terms;
            wire term_cin;
            assign term_cin = (&P[i:0]) & Cin;

            for (j = 0; j < i; j = j + 1) begin : gen_terms
                assign terms[j] = G[j] & (&P[i:j+1]);
            end
            assign terms[i] = G[i];

            assign C[i+1] = (|terms) | term_cin;
            assign Sum[i] = P[i] ^ C[i];
        end
    endgenerate

    assign Cout = C[N];
endmodule
