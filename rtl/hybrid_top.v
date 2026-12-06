// ==============================================================================
// Top Registered Wrapper for Hybrid CLA-KSA Adder
// Use this as the Top Module for Synthesis & Implementation in Vivado
// ==============================================================================

module hybrid_top #(
    parameter N = 32// Set to 4, 8, 16, or 32 for synthesis
) (
    input  wire         clk,
    input  wire         rst,
    input  wire [N-1:0] A_in,
    input  wire [N-1:0] B_in,
    input  wire         Cin_in,
    output reg  [N-1:0] Sum_out,
    output reg          Cout_out
);
    // Input Flip-Flops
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

    // Combinational Output Wires
    wire [N-1:0] sum_wire;
    wire         cout_wire;

    // Instantiate Hybrid CLA-KSA Adder
    hybrid_cla_ksa #(.N(N)) uut (
        .A(A_reg),
        .B(B_reg),
        .Cin(Cin_reg),
        .Sum(sum_wire),
        .Cout(cout_wire)
    );

    // Output Flip-Flops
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
