// ==============================================================================
// 16-bit IEEE 754 Half-Precision Floating Point Adder (16FPA)
// Structure: 1 Sign bit, 5 Exponent bits (Bias = 15), 10 Mantissa bits
// Pipelined architecture (matches multi-step pipeline described in paper)
// ==============================================================================

module fpa16 (
    input  wire        clk,
    input  wire        rst,
    input  wire [15:0] A,
    input  wire [15:0] B,
    output reg  [15:0] Result
);
    // Unpack inputs: [Sign, Exponent, Mantissa with hidden bit]
    wire        s_a = A[15];
    wire [4:0]  e_a = A[14:10];
    wire [10:0] m_a = (e_a == 5'b0) ? {1'b0, A[9:0]} : {1'b1, A[9:0]}; // Hidden 1

    wire        s_b = B[15];
    wire [4:0]  e_b = B[14:10];
    wire [10:0] m_b = (e_b == 5'b0) ? {1'b0, B[9:0]} : {1'b1, B[9:0]};

    // --------------------------------------------------------------------------
    // PIPELINE STAGE 1: Exponent Compare & Mantissa Alignment
    // --------------------------------------------------------------------------
    reg        s1_sign_large, s1_sign_small;
    reg [4:0]  s1_exp_large;
    reg [11:0] s1_mant_large;
    reg [11:0] s1_mant_small_aligned;
    reg        s1_eff_sub;

    always @(posedge clk) begin
        if (rst) begin
            s1_sign_large         <= 1'b0;
            s1_sign_small         <= 1'b0;
            s1_exp_large          <= 5'b0;
            s1_mant_large         <= 12'b0;
            s1_mant_small_aligned <= 12'b0;
            s1_eff_sub            <= 1'b0;
        end else begin
            if (e_a > e_b || (e_a == e_b && m_a >= m_b)) begin
                s1_sign_large         <= s_a;
                s1_sign_small         <= s_b;
                s1_exp_large          <= e_a;
                s1_mant_large         <= {1'b0, m_a};
                s1_mant_small_aligned <= {1'b0, m_b} >> (e_a - e_b);
            end else begin
                s1_sign_large         <= s_b;
                s1_sign_small         <= s_a;
                s1_exp_large          <= e_b;
                s1_mant_large         <= {1'b0, m_b};
                s1_mant_small_aligned <= {1'b0, m_a} >> (e_b - e_a);
            end
            s1_eff_sub <= s_a ^ s_b;
        end
    end

    // --------------------------------------------------------------------------
    // PIPELINE STAGE 2: Mantissa Add/Subtract
    // --------------------------------------------------------------------------
    reg        s2_sign;
    reg [4:0]  s2_exp;
    reg [12:0] s2_mant_sum; // extra bit for overflow carry

    always @(posedge clk) begin
        if (rst) begin
            s2_sign     <= 1'b0;
            s2_exp      <= 5'b0;
            s2_mant_sum <= 13'b0;
        end else begin
            s2_sign <= s1_sign_large;
            s2_exp  <= s1_exp_large;
            if (s1_eff_sub)
                s2_mant_sum <= {1'b0, s1_mant_large} - {1'b0, s1_mant_small_aligned};
            else
                s2_mant_sum <= {1'b0, s1_mant_large} + {1'b0, s1_mant_small_aligned};
        end
    end

    // --------------------------------------------------------------------------
    // PIPELINE STAGE 3: Normalization & Output Packing
    // --------------------------------------------------------------------------
    always @(posedge clk) begin
        if (rst) begin
            Result <= 16'b0;
        end else begin
            if (s2_mant_sum == 13'b0) begin
                Result <= 16'b0; // Exact Zero
            end else if (s2_mant_sum[12] == 1'b1) begin
                // Overflow in mantissa addition: shift right by 1, increment exponent
                Result <= {s2_sign, s2_exp + 5'd1, s2_mant_sum[11:2]};
            end else if (s2_mant_sum[11] == 1'b1) begin
                // Already normalized
                Result <= {s2_sign, s2_exp, s2_mant_sum[10:1]};
            end else begin
                // Underflow / Cancellation from subtraction (shift left)
                if (s2_mant_sum[10])      Result <= {s2_sign, s2_exp - 5'd1, s2_mant_sum[9:0]};
                else if (s2_mant_sum[9])  Result <= {s2_sign, s2_exp - 5'd2, s2_mant_sum[8:0], 1'b0};
                else if (s2_mant_sum[8])  Result <= {s2_sign, s2_exp - 5'd3, s2_mant_sum[7:0], 2'b0};
                else                      Result <= {s2_sign, s2_exp, s2_mant_sum[9:0]};
            end
        end
    end

endmodule
