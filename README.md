# Verilog UART/SPI Framing & Pipelined FIR Filter

A simple Verilog RTL project I built to learn parameterized packet framing, fixed-point math, and pipeline stage timing using Icarus Verilog (`iverilog`) on EDA Playground.

## Live Simulation Link
- **EDA Playground:** [Open Simulation (edaplayground.com/x/TRxG)](https://edaplayground.com/x/TRxG)
- *(Note: Make sure to click Save in EDA Playground so this link stays active.)*

## What's Inside
- `design.sv` (or split into `fir_filter.v` and `packet_framer.v`):
  - **`fir_pipelined`**: A 4-tap pipelined fixed-point FIR filter (Q1.14 format). It splits the work into register stages (shift register -> multiply -> adder tree -> rounding/scaling -> output saturation) so each clock cycle stays short and clean.
  - **`uart_spi_framer`**: Wraps the 16-bit filtered output into a 32-bit packet: `[SYNC: 0xA5 | DATA: 16-bit | XOR_CHK: 8-bit]`.
- `testbench.sv` (`tb_p2_top`): Drives a 100 MHz clock (`10 ns` period), applies a Q1.14 impulse (`16384` = `1.0`), and dumps the waveform (`p2_wave.vcd`).

## Simulation Output (Verified on Icarus Verilog)
Ran with `iverilog -Wall -g2012 design.sv testbench.sv && unbuffer vvp a.out` (zero errors/warnings):

```text
VCD info: dumpfile p2_wave.vcd opened for output.
t=95000 | y_out=4096 | frame=0xa51000b5
t=105000 | y_out=4096 | frame=0xa51000b5
t=115000 | y_out=4096 | frame=0xa51000b5
t=125000 | y_out=0 | frame=0xa51000b5
t=135000 | y_out=0 | frame=0xa50000a5
t=145000 | y_out=0 | frame=0xa50000a5
t=155000 | y_out=0 | frame=0xa50000a5
testbench.sv:51: $finish called at 195000 (1ps)
