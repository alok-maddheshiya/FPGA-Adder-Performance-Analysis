# Performance Comparison of Various Adders Implemented on FPGA

A hardware design and benchmarking study developed in **Verilog HDL** and synthesized in **Xilinx Vivado** for **EC-201 (Digital Logic Design)** at **IIIT Vadodara** (Group: **Binary Beats**). This project compares area, timing, power, energy-delay product (EDP), and numerical accuracy across multiple adder families and bit widths.

## Evaluated Architectures & Bit Widths

* **Conventional Integer Adders (4, 8, 16, 32 bits):** Ripple Carry (RCA), Carry Look-Ahead (CLA), Carry Skip (CSA), Carry Select (CSLA), and parallel-prefix trees—Kogge-Stone (KSA), Brent-Kung (BKA), and Han-Carlson (HCA).
* **Hybrid Architecture (4, 8, 16, 32 bits):** Hybrid CLA-KSA balancing LUT utilization and carry propagation delay.
* **Floating-Point Adders (16-bit & 32-bit):** Exponent comparison/difference, mantissa alignment, addition/subtraction, normalization, and rounding datapaths.
* **Approximate Adder (4, 8, 16, 32 bits):** LOAWA evaluated across 50 test cases per width using accuracy (%) and Mean Absolute Error (MAE).

## Key Highlights & Verification

* **Metrics Analyzed:** Slice LUTs, Flip-Flops (FFs), path delay (ns), power (W), EDP ($P \times D^2$), accuracy, and MAE.
* **Physical Hardware Testing:** Selected 4-bit and 8-bit conventional designs verified on a **Digilent Nexys A7-100T (Artix-7)** FPGA board.
* **Key Trade-off Findings:** CLA and BKA achieve the lowest 32-bit conventional delay/EDP ($5.602\text{ ns}$, $3.640\text{ W}\cdot\text{ns}^2$), RCA and CSA minimize LUTs, Hybrid CLA-KSA cuts 32-bit delay by ~32.6% over RCA with fewer LUTs than pure KSA/CLA/BKA, and LOAWA trades accuracy (dropping from 66% at 4-bit to 6% at 32-bit) for lower delay/EDP.

## 32-Bit Integer & Approximate Summary

| Architecture | Category | LUTs | FFs | Delay (ns) | Power (W) | EDP ($\text{W}\cdot\text{ns}^2$) | Accuracy / MAE |
| :--- | :--- | :---: | :---: | :---: | :---: | :---: | :---: |
| **RCA** | Conventional | 56 | 98 | 9.371 | 0.115 | 10.099 | 100% / 0 |
| **CLA** | Conventional | 133 | 98 | 5.602 | 0.116 | 3.640 | 100% / 0 |
| **CSA** | Conventional | 55 | 98 | 8.339 | 0.115 | 7.997 | 100% / 0 |
| **CSLA** | Conventional | 55 | 98 | 6.267 | 0.116 | 4.556 | 100% / 0 |
| **KSA** | Parallel-Prefix | 149 | 98 | 5.757 | 0.116 | 3.845 | 100% / 0 |
| **BKA** | Parallel-Prefix | 133 | 98 | 5.602 | 0.116 | 3.640 | 100% / 0 |
| **HCA** | Parallel-Prefix | 76 | 98 | 6.238 | 0.115 | 4.475 | 100% / 0 |
| **Hybrid CLA-KSA** | Hybrid Integer | 81 | 98 | 6.315 | 0.115 | 4.586 | 100% / 0 |
| **LOAWA** | Approximate | 97 | 98 | 5.105 | 0.112 | 2.919 | 6% / 47.48 |

*(Note: 16-bit and 32-bit Floating-Point Adders—FPA16 with 135 LUTs, 64 FFs, 3.641 ns delay, 0.108 W power; FPA32 with 306 LUTs, 125 FFs, 5.016 ns delay, 0.127 W power—are evaluated separately due to their floating-point datapaths.)*

## Suggested Repository Structure

```text
.
├── rtl/                  # Verilog HDL source files for adders and top modules
├── sim/                  # Testbenches and simulation scripts
├── constraints/          # Nexys A7-100T XDC pin constraint files
├── docs/                 # Project report (DLD.pdf), schematics, and plots
└── README.md
