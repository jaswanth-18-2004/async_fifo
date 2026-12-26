# Asynchronous FIFO (SystemVerilog)

## Overview
A dual-clock FIFO that passes data safely between two unrelated clock domains. Default size is 16 x 8.

## Features
- Parameterized data width (`DW`) and address width (`AW`)
- Gray-coded read and write pointers
- Two-flip-flop synchronizers in both directions
- Registered `full` and `empty` flags

## Block Diagram
![Diagram](picture/block_diagram.png)

## Signals
| Signal | Direction | Meaning |
|---|---|---|
| wclk, wrst_n | in | Write clock, active-low reset |
| winc, wdata | in | Write request and data |
| full | out | No space to write |
| rclk, rrst_n | in | Read clock, active-low reset |
| rinc | in | Read request |
| rdata | out | Data at the read pointer |
| empty | out | Nothing to read |

## Verification
Self-checking testbench, 100 MHz write clock and ~38 MHz read clock: fill until full, drain until empty, random read and write together, final drain.

Result: 233 words written, 233 read, zero mismatches.

## Waveform
![Waveform](waveforms/waveform.png)

Fill until full, then drain until empty (first 1000 ns).

## Project Structure
```
rtl/asyn_fifo.sv
tb/tb_asyn_fifo.sv
picture/
waveforms/
documentation/
README.md
```

## Tools
AMD Vivado (XSim). Set `tb_asyn_fifo` as simulation top.

## Future Improvements
- Timing constraints for the clock domain crossing
- Assertions and functional coverage
- UVM testbench
