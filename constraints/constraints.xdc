# ==============================================================================
# Timing Constraints File for FPGA Adder Benchmark
# Target: 100 MHz (Period = 10.000 ns), 50% Duty Cycle (Waveform: 0 to 5 ns)
# Matches the exact timing constraints used in the research paper
# ==============================================================================

create_clock -period 10.000 -name sys_clk -waveform {0.000 5.000} [get_ports clk]
