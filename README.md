## Synchronous FIFO (sync_FIFO)

A parameterized, synthesizable synchronous First-In, First-Out (FIFO) memory buffer implemented in Verilog (sync_FIFO), accompanied by a verification testbench (tb) and build automation (Makefile) for Icarus Verilog and GTKWave.

sync_FIFO buffers data words between a writer and a reader operating within a single clock domain (clk). It uses (N + 1) bit binary pointers (N = $clog2(DEPTH)) to handle wrap-around detection cleanly without ambiguity between full and empty states, and shows occupancy count with standard full and empty status flags.


## Verification Overview
The included testbench (tb) instantiates sync_FIFO with WIDTH = 16 and DEPTH = 8 (50 MHz clock, 20 ns period) and verifies:

Reset Behavior: Asserts active-low reset (rstn = 0) and confirms empty = 1, full = 0, and pointers initialized to 0.

Sustained write & periodic read: Keeps wr_en = 1 while incrementing data_in on each clock cycle and toggling rd_en every cycle, verifying pointer increments, occupancy growth, full flag saturation, and data ordering on data_out.

Console & Waveform Visibility: Logs internal pointers (w_ptr, r_ptr, count) alongside top-level flags via $monitor and dumps full signal hierarchy to sync_FIFO_tb.vcd.

## FPGA Implementation (VSDSquadron FPGA Mini)

`fpga/top.v` wraps `sync_FIFO` for the **Lattice iCE40UP5K-SG48** using the internal oscillator (`SB_HFOSC` at 12 MHz), a power-on reset counter, and a 1 Hz enable strobe so fill-then-drain behavior (`full`, `empty`, and `dbg_out[3:0]`) is visible on the onboard RGB LEDs and header pins via `fpga/board.pcf`.


### FPGA & Makefile Commands

| Command | Action |
| :--- | :--- |
| `make sim` | Compile and run the `iverilog` testbench |
| `make wave` | Open `sync_FIFO_tb.vcd` in GTKWave |
| `make fpga` | Synthesize (`yosys`), place-and-route (`nextpnr-ice40`), and pack `top.bin` |
| `make flash` | Build `fpga` target and program the board with `iceprog` |
| `make clean` | Remove simulation and FPGA build artifacts |


