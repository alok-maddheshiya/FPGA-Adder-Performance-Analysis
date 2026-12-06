// 8. Registered Top Wrapper for FPGA Synthesis & Automation
module adder_top #(
    parameter N = 32,
    parameter ADDER_TYPE = 4 // 0:RCA, 1:CLA, 2:CSA, 3:CSLA, 4:KSA, 5:BKA, 6:HCA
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

    // Combinational Output Wires from Adder
    wire [N-1:0] sum_wire;
    wire         cout_wire;

    // Parameterized Instantiation for all 7 Adders
    generate
        if (ADDER_TYPE == 0) begin : gen_rca
            rca  #(.N(N)) uut (.A(A_reg), .B(B_reg), .Cin(Cin_reg), .Sum(sum_wire), .Cout(cout_wire));
        end else if (ADDER_TYPE == 1) begin : gen_cla
            cla  #(.N(N)) uut (.A(A_reg), .B(B_reg), .Cin(Cin_reg), .Sum(sum_wire), .Cout(cout_wire));
        end else if (ADDER_TYPE == 2) begin : gen_csa
            csa  #(.N(N)) uut (.A(A_reg), .B(B_reg), .Cin(Cin_reg), .Sum(sum_wire), .Cout(cout_wire));
        end else if (ADDER_TYPE == 3) begin : gen_csla
            csla #(.N(N)) uut (.A(A_reg), .B(B_reg), .Cin(Cin_reg), .Sum(sum_wire), .Cout(cout_wire));
        end else if (ADDER_TYPE == 4) begin : gen_ksa
            ksa  #(.N(N)) uut (.A(A_reg), .B(B_reg), .Cin(Cin_reg), .Sum(sum_wire), .Cout(cout_wire));
        end else if (ADDER_TYPE == 5) begin : gen_bka
            bka  #(.N(N)) uut (.A(A_reg), .B(B_reg), .Cin(Cin_reg), .Sum(sum_wire), .Cout(cout_wire));
        end else if (ADDER_TYPE == 6) begin : gen_hca
            hca  #(.N(N)) uut (.A(A_reg), .B(B_reg), .Cin(Cin_reg), .Sum(sum_wire), .Cout(cout_wire));
        end else begin : gen_default
            rca  #(.N(N)) uut (.A(A_reg), .B(B_reg), .Cin(Cin_reg), .Sum(sum_wire), .Cout(cout_wire));
        end
    endgenerate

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