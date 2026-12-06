# FPGA Adder Performance Analysis

A hardware design, synthesis, and physical FPGA verification study developed in **Verilog HDL** and evaluated in **Xilinx Vivado** for **EC-201 (Digital Logic Design)** at **IIIT Vadodara** (Team: **Binary Beats — Group 11**). The project compares area, propagation delay, power consumption, Energy-Delay Product (EDP), and numerical accuracy across conventional integer adders, a hybrid adder, floating-point adders, and an approximate adder.

## Physical FPGA Implementation (Digilent Nexys A7-100T)

Selected conventional adder designs at **4-bit and 8-bit** widths were synthesized, implemented, bitstream-generated, and physically verified on a **Digilent Nexys A7-100T (Artix-7)** FPGA board using onboard I/O peripherals (switches, buttons, LEDs, and displays) alongside XDC pin constraints. Wider designs (16-bit and 32-bit), Hybrid CLA-KSA, Floating-Point Adders (FPA16/FPA32), and LOAWA were evaluated through RTL simulation and Vivado synthesis/implementation reports.

## Evaluated Architectures & Bit Widths

* **Conventional Integer Adders (4, 8, 16, 32 bits):** Ripple Carry Adder (RCA), Carry Look-Ahead Adder (CLA), Carry Skip Adder (CSA), Carry Select Adder (CSLA), and parallel-prefix architectures—Kogge-Stone Adder (KSA), Brent-Kung Adder (BKA), and Han-Carlson Adder (HCA).
* **Hybrid Architecture (4, 8, 16, 32 bits):** Hybrid CLA-KSA combining look-ahead and prefix-based carry computation to balance LUT usage and delay.
* **Floating-Point Adders (16-bit & 32-bit):** Multi-stage datapaths covering exponent comparison/difference, mantissa alignment, addition/subtraction, normalization, and rounding.
* **Approximate Adder (4, 8, 16, 32 bits):** LOAWA evaluated across 50 test cases per bit width using accuracy (%) and Mean Absolute Error (MAE).

## Key Findings & Trade-Offs

* **Area vs. Speed:** At 32 bits, CLA and BKA achieve the lowest conventional delay and EDP ($5.602\text{ ns}$, $3.640\text{ W}\cdot\text{ns}^2$), whereas RCA and CSA use fewer LUTs with higher carry-propagation delay.
* **Hybrid Balance:** Hybrid CLA-KSA reduces 32-bit delay by ~32.6% compared to RCA while requiring fewer LUTs than pure KSA, CLA, and BKA.
* **Floating-Point Overhead:** FPA16 (135 LUTs, 64 FFs, $3.641\text{ ns}$, $0.108\text{ W}$) and FPA32 (306 LUTs, 125 FFs, $5.016\text{ ns}$, $0.127\text{ W}$) require significantly more logic and flip-flop resources than integer adders due to exponent and mantissa handling.
* **Approximate Trade-Off:** LOAWA achieves lower delay and EDP ($5.105\text{ ns}$ and $2.919\text{ W}\cdot\text{ns}^2$ at 32 bits), but accuracy drops from 66% (4-bit) to 6% (32-bit), making it suitable only for error-resilient applications.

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

## My Contributions (Alok Maddheshiya)

* Contributed to Verilog RTL design, testbench verification, and multi-width evaluation across adder architectures.
* Supported Xilinx Vivado synthesis, metric collection (LUTs, flip-flops, delay, power, EDP), and physical board testing on the **Nexys A7-100T** FPGA.
* Assisted with result comparison, report documentation, and structuring this GitHub repository.

*(Adjust the bullets above to match the exact modules, testbenches, or sections you personally owned.)*

## Repository Structure

```text
.
├── rtl/                  # Verilog HDL source files for adders and top-level modules
├── sim/                  # Testbenches and simulation/error-evaluation files
├── constraints/          # Nexys A7-100T XDC pin constraint files
├── docs/                 # Project report (DLD.pdf), schematics, and plots
└── README.md
