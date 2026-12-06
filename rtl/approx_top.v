// ==============================================================================
// Registered Top Wrapper for Approximate Adder (Synthesis in Vivado)
// ==============================================================================

module approx_top #(
    parameter N = 32,
    parameter K = N / 4
) (
    input  wire         clk,
    input  wire         rst,
    input  wire [N-1:0] A_in,
    input  wire [N-1:0] B_in,
    input  wire         Cin_in,
    output reg  [N-1:0] Sum_out,
    output reg          Cout_out
);
    reg [N-1:0] A_reg, B_reg;
    reg         Cin_reg;

    always @(posedge clk) begin
        if (rst) begin
            A_reg   <= {N{1'b0}};
            B_reg   <= {N{1'b0}};
            Cin_reg <= 1'b0;
        end else begin
            A_reg   <= A_in;
            B_reg   <= B_in;
            Cin_reg <= Cin_in;
        end
    end

    wire [N-1:0] sum_wire;
    wire         cout_wire;

    approx_adder #(.N(N), .K(K)) uut (
        .A(A_reg),
        .B(B_reg),
        .Cin(Cin_reg),
        .Sum(sum_wire),
        .Cout(cout_wire)
    );

    always @(posedge clk) begin
        if (rst) begin
            Sum_out  <= {N{1'b0}};
            Cout_out <= 1'b0;
        end else begin
            Sum_out  <= sum_wire;
            Cout_out <= cout_wire;
        end
    end

endmodule
