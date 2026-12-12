.PHONY: all sim wave fpga flash clean

all: sim wave

sim:
	iverilog -o sync_FIFO_tb.vpp rtl/sync_FIFO.v tb/sync_FIFO_tb.v
	vvp sync_FIFO_tb.vpp

wave:
	gtkwave sync_FIFO_tb.vcd

fpga:
	yosys -p "synth_ice40 -top top -json top.json" fpga/top.v rtl/sync_FIFO.v
	nextpnr-ice40 --up5k --package sg48 --json top.json --pcf fpga/board.pcf --asc top.asc
	icepack top.asc top.bin

flash: fpga
	sudo iceprog top.bin

clean:
	rm -f sync_FIFO_tb.vpp sync_FIFO_tb.vcd top.json top.asc top.bin