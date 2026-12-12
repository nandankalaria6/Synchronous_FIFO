all: sim wave

sim:
	iverilog -o sync_FIFO_tb.vpp sync_FIFO.v sync_FIFO_tb.v
	vvp sync_FIFO_tb.vpp

wave:
	gtkwave sync_FIFO_tb.vcd


