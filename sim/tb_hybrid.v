`timescale 1ns / 1ps

// ==============================================================================
// Testbench for Hybrid CLA-KSA Adder
// Parameterized: Change parameter N = 4, 8, 16, or 32
// Automatically verifies against Golden Reference Output
// ==============================================================================

module tb_hybrid;
    parameter N = 4; // Set to 4, 8, 16, or 32

    reg  [N-1:0] A;
    reg  [N-1:0] B;
    reg          Cin;

    wire [N-1:0] Sum;
    wire         Cout;

    // Golden Reference
    wire [N:0] golden_result;
    assign golden_result = A + B + Cin;

    // Instantiate Hybrid CLA-KSA Adder
    hybrid_cla_ksa #(.N(N)) uut (
        .A(A),
        .B(B),
        .Cin(Cin),
        .Sum(Sum),
        .Cout(Cout)
    );

    integer i;
    integer errors;

    initial begin
        $display("==================================================================");
        $display("   STARTING SIMULATION FOR HYBRID CLA-KSA ADDER (N = %0d BITS)   ", N);
        $display("==================================================================");
        errors = 0;

        // Test 1: All Zeros
        A = {N{1'b0}}; B = {N{1'b0}}; Cin = 1'b0;
        #10; check_result("Zero Vector Check");

        // Test 2: Max Overflow (All Ones)
        A = {N{1'b1}}; B = {N{1'b1}}; Cin = 1'b1;
        #10; check_result("Max Overflow Check");

        // Test 3: Alternating Pattern 1010... and 0101...
        A = { (N/2){2'b10} }; B = { (N/2){2'b01} }; Cin = 1'b0;
        #10; check_result("Alternating Bits Check");

        // Test 4: Carry propagation across all blocks
        A = {N{1'b1}}; B = {N{1'b0}}; Cin = 1'b1;
        #10; check_result("Full Carry Propagation Check");

        // Test 5: 100 Randomized Test Vectors
        for (i = 0; i < 100; i = i + 1) begin
            A   = $urandom;
            B   = $urandom;
            Cin = $urandom % 2;
            #10;
            check_result("Randomized Vector");
        end

        if (errors == 0) begin
            $display("==================================================================");
            $display("SUCCESS: HYBRID CLA-KSA PASSED ALL 104 TESTS WITH 0 ERRORS!");
            $display("==================================================================");
        end else begin
            $display("ERROR: FOUND %0d MISMATCHES IN HYBRID ADDER!", errors);
        end

        $finish;
    end

    // Verification Task
    task check_result(input [8*30:1] test_name);
        begin
            if ({Cout, Sum} !== golden_result) begin
                $display("[FAIL] %0s | A=%h, B=%h, Cin=%b | Got: {%b, %h} | Expected: %h", 
                         test_name, A, B, Cin, Cout, Sum, golden_result);
                errors = errors + 1;
            end else begin
                $display("[PASS] %0s | A=%0d, B=%0d, Cin=%0d => Output=%0d", 
                         test_name, A, B, Cin, golden_result);
            end
        end
    endtask

endmodule
