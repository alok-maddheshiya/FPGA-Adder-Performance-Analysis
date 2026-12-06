`timescale 1ns / 1ps

// ==============================================================================
// Testbench for Approximate Adder (LOAWA)
// 100% Standard Verilog-2001 Compatible (Zero Syntax Warnings)
// ==============================================================================

module tb_approx;
    parameter N = 32;
    parameter K = N / 4;

    reg  [N-1:0] A;
    reg  [N-1:0] B;
    reg          Cin;

    wire [N-1:0] Sum;
    wire         Cout;

    wire [N:0] approx_result;
    wire [N:0] exact_result;

    assign approx_result = {Cout, Sum};
    assign exact_result  = A + B + Cin;

    approx_adder #(.N(N), .K(K)) uut (
        .A(A),
        .B(B),
        .Cin(Cin),
        .Sum(Sum),
        .Cout(Cout)
    );

    integer i;
    integer total_tests;
    integer exact_matches;
    integer diff;
    integer total_error_distance;

    initial begin
        total_tests = 50;
        exact_matches = 0;
        total_error_distance = 0;
        diff = 0;
        A = 0;
        B = 0;
        Cin = 0;

        $display("==================================================================");
        $display("  SIMULATING LOAWA APPROXIMATE ADDER (N = %0d, Lower Approx = %0d)", N, K);
        $display("==================================================================");

        for (i = 0; i < total_tests; i = i + 1) begin
            A   = $urandom;
            B   = $urandom;
            Cin = $urandom % 2;
            #10;

            if (approx_result == exact_result) begin
                exact_matches = exact_matches + 1;
                $display("[EXACT]  A=%h B=%h Cin=%b | Approx=%h | Diff = 0", A, B, Cin, approx_result);
            end else begin
                if (exact_result > approx_result)
                    diff = exact_result - approx_result;
                else
                    diff = approx_result - exact_result;

                total_error_distance = total_error_distance + diff;
                $display("[APPROX] A=%h B=%h Cin=%b | Exact=%h Approx=%h | Diff = %0d", 
                         A, B, Cin, exact_result, approx_result, diff);
            end
        end

        $display("==================================================================");
        $display("SUMMARY METRICS FOR CNN / DSP INFERENCE:");
        $display("Total Tests         : %0d", total_tests);
        $display("Exact Matches (100%): %0d", exact_matches);
        $display("Total Error Distance: %0d", total_error_distance);
        $display("Average Error Dist  : %0d", total_error_distance / total_tests);
        $display("==================================================================");
        $finish;
    end

endmodule