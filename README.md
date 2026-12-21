# Verilog UART/SPI Framing & Pipelined FIR Filter

A Verilog RTL mini-project I built to learn parameterized packet framing, Q1.14 fixed-point math, and pipeline stage timing using Icarus Verilog (`iverilog`) on EDA Playground.

## Live Simulation
- **EDA Playground:** [Open Simulation](https://edaplayground.com/x/TRxG)
- *(Make sure it stays saved under your linked GitHub/EDA account so it opens cleanly for others.)*

## Files in This Repo
- `design.sv`: Contains `fir_pipelined` (4-tap Q1.14 pipelined FIR filter with saturation) and `uart_spi_framer` (wraps 16-bit output into a 32-bit packet: `0xA5` sync, payload, XOR checksum).
- `testbench.sv`: `tb_p2_top` testbench with a 100 MHz clock (`10 ns` period), Q1.14 impulse (`16384` = `0x4000` = `1.0`), and `p2_wave.vcd` dump.
- `docs/epwave_p2.png`: EPWave Hex timing screenshot.

## Simulation Log (Icarus Verilog)
Ran with `iverilog -Wall -g2012 design.sv testbench.sv && unbuffer vvp a.out`:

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
