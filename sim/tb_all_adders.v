`timescale 1ns / 1ps

// 9. Combined Testbench for All 7 Adders
// Parameterized: change N to 4, 8, 16, or 32
module tb_all_adders;
    parameter N = 8;

    reg  [N-1:0] A;
    reg  [N-1:0] B;
    reg          Cin;

    // Output wires for all 7 adders
    wire [N-1:0] sum_rca,  sum_cla,  sum_csa,  sum_csla,  sum_ksa,  sum_bka,  sum_hca;
    wire         cout_rca, cout_cla, cout_csa, cout_csla, cout_ksa, cout_bka, cout_hca;

    // Golden Reference
    wire [N:0] golden_result;
    assign golden_result = A + B + Cin;

    // 1. RCA
    rca  #(.N(N)) u_rca  (.A(A), .B(B), .Cin(Cin), .Sum(sum_rca),  .Cout(cout_rca));
    // 2. CLA
    cla  #(.N(N)) u_cla  (.A(A), .B(B), .Cin(Cin), .Sum(sum_cla),  .Cout(cout_cla));
    // 3. CSA
    csa  #(.N(N)) u_csa  (.A(A), .B(B), .Cin(Cin), .Sum(sum_csa),  .Cout(cout_csa));
    // 4. CSLA
    csla #(.N(N)) u_csla (.A(A), .B(B), .Cin(Cin), .Sum(sum_csla), .Cout(cout_csla));
    // 5. KSA
    ksa  #(.N(N)) u_ksa  (.A(A), .B(B), .Cin(Cin), .Sum(sum_ksa),  .Cout(cout_ksa));
    // 6. BKA
    bka  #(.N(N)) u_bka  (.A(A), .B(B), .Cin(Cin), .Sum(sum_bka),  .Cout(cout_bka));
    // 7. HCA
    hca  #(.N(N)) u_hca  (.A(A), .B(B), .Cin(Cin), .Sum(sum_hca),  .Cout(cout_hca));

    integer test_idx;
    integer errors;

    initial begin
        $display("==================================================================");
        $display("       STARTING SIMULATION FOR ALL 7 ADDERS (N = %0d BITS)        ", N);
        $display("==================================================================");
        errors = 0;

        // Test 1: All Zeros
        A = {N{1'b0}}; B = {N{1'b0}}; Cin = 1'b0;
        #10; check_outputs("Zero Check");

        // Test 2: Max values with Cin = 1
        A = {N{1'b1}}; B = {N{1'b1}}; Cin = 1'b1;
        #10; check_outputs("Max Overflow Check");

        // Test 3: Alternating bit pattern
        A = { (N/2){2'b10} }; B = { (N/2){2'b01} }; Cin = 1'b0;
        #10; check_outputs("Alternating Bits Check");

        // Test 4: Randomized Test Vectors
        for (test_idx = 0; test_idx < 50; test_idx = test_idx + 1) begin
            A   = $urandom;
            B   = $urandom;
            Cin = $urandom % 2;
            #10;
            check_outputs("Random Vector");
        end

        if (errors == 0) begin
            $display("==================================================================");
            $display("SUCCESS: ALL 7 ADDERS PASSED ALL TESTS WITH ZERO ERRORS!");
            $display("==================================================================");
        end else begin
            $display("ERROR: FOUND %0d MISMATCHES!", errors);
        end

        $finish;
    end

    // Automatic Golden Comparison Task
    task check_outputs(input [8*25:1] test_name);
        begin
            if ({cout_rca,  sum_rca}  !== golden_result ||
                {cout_cla,  sum_cla}  !== golden_result ||
                {cout_csa,  sum_csa}  !== golden_result ||
                {cout_csla, sum_csla} !== golden_result ||
                {cout_ksa,  sum_ksa}  !== golden_result ||
                {cout_bka,  sum_bka}  !== golden_result ||
                {cout_hca,  sum_hca}  !== golden_result) begin
                
                $display("[FAIL] %0s | A=%h, B=%h, Cin=%b | Expected: %h", test_name, A, B, Cin, golden_result);
                $display("       RCA={%b,%h} CLA={%b,%h} CSA={%b,%h} CSLA={%b,%h} KSA={%b,%h} BKA={%b,%h} HCA={%b,%h}",
                    cout_rca, sum_rca, cout_cla, sum_cla, cout_csa, sum_csa, cout_csla, sum_csla,
                    cout_ksa, sum_ksa, cout_bka, sum_bka, cout_hca, sum_hca);
                errors = errors + 1;
            end else begin
                $display("[PASS] %0s | A=%0d, B=%0d, Cin=%0d => Output=%0d", test_name, A, B, Cin, golden_result);
            end
        end
    endtask

endmodule
