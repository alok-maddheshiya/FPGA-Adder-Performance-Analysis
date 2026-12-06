`timescale 1ns / 1ps

// ==============================================================================
// Combined Testbench for 16-bit and 32-bit IEEE 754 Floating Point Adders
// ==============================================================================

module tb_fpa;
    reg clk;
    reg rst;

    // 16-bit signals
    reg  [15:0] A16, B16;
    wire [15:0] Res16;

    // 32-bit signals
    reg  [31:0] A32, B32;
    wire [31:0] Res32;

    // Instantiate 16-bit FPA
    fpa16 u_fpa16 (
        .clk(clk),
        .rst(rst),
        .A(A16),
        .B(B16),
        .Result(Res16)
    );

    // Instantiate 32-bit FPA
    fpa32 u_fpa32 (
        .clk(clk),
        .rst(rst),
        .A(A32),
        .B(B32),
        .Result(Res32)
    );

    // Clock generation (100 MHz, 10ns period)
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        A16 = 0; B16 = 0;
        A32 = 0; B32 = 0;

        #20 rst = 0; // Release reset

        $display("==================================================================");
        $display("     STARTING SIMULATION FOR 16-BIT & 32-BIT FLOATING POINT ADDERS ");
        $display("==================================================================");

        // ----------------------------------------------------------------------
        // TEST 1: Simple Addition
        // 16-bit: 1.5 (0x3E00) + 2.5 (0x4100) = 4.0 (0x4400)
        // 32-bit: 1.5 (0x3FC00000) + 2.5 (0x40200000) = 4.0 (0x40800000)
        // ----------------------------------------------------------------------
        @(posedge clk);
        A16 <= 16'h3E00; B16 <= 16'h4100;
        A32 <= 32'h3FC00000; B32 <= 32'h40200000;

        // Wait 3 clock cycles for pipeline latency
        repeat(3) @(posedge clk);
        #1;
        $display("[TEST 1: Addition] (1.5 + 2.5 = 4.0)");
        $display("  16-bit Result: 0x%h (Expected: 0x4400)", Res16);
        $display("  32-bit Result: 0x%h (Expected: 0x40800000)", Res32);

        // ----------------------------------------------------------------------
        // TEST 2: Subtraction (Opposite Signs)
        // 32-bit: 5.0 (0x40A00000) + (-2.0) (0xC0000000) = 3.0 (0x40400000)
        // ----------------------------------------------------------------------
        @(posedge clk);
        A16 <= 16'h4500; B16 <= 16'hC000; // 5.0 + (-2.0) = 3.0 (0x4200)
        A32 <= 32'h40A00000; B32 <= 32'hC0000000;

        repeat(3) @(posedge clk);
        #1;
        $display("[TEST 2: Subtraction] (5.0 - 2.0 = 3.0)");
        $display("  16-bit Result: 0x%h (Expected: 0x4200)", Res16);
        $display("  32-bit Result: 0x%h (Expected: 0x40400000)", Res32);

        // ----------------------------------------------------------------------
        // TEST 3: Different Exponents Alignment
        // 32-bit: 16.0 (0x41800000) + 0.5 (0x3F000000) = 16.5 (0x41840000)
        // ----------------------------------------------------------------------
        @(posedge clk);
        A16 <= 16'h4C00; B16 <= 16'h3800; // 16.0 + 0.5 = 16.5 (0x4C40)
        A32 <= 32'h41800000; B32 <= 32'h3F000000;

        repeat(3) @(posedge clk);
        #1;
        $display("[TEST 3: Exponent Alignment] (16.0 + 0.5 = 16.5)");
        $display("  16-bit Result: 0x%h (Expected: 0x4C40)", Res16);
        $display("  32-bit Result: 0x%h (Expected: 0x41840000)", Res32);

        #30;
        $display("==================================================================");
        $display("FLOATING POINT SIMULATION FINISHED SUCCESSFULLY!");
        $display("==================================================================");
        $finish;
    end

endmodule
