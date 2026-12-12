module tb;

  reg 	 		clk;
  reg [15:0]    data_in;
  wire [15:0] 	data_out;
  reg [15:0] 	rdata;
  wire 			empty;
  reg 			rd_en;
  reg 			wr_en;
  wire 			full;
  reg 			rstn;
  integer       i;
  
    localparam TB_WIDTH =16;
    localparam TB_DEPTH =8;


   sync_FIFO #(.WIDTH(TB_WIDTH) , .DEPTH(TB_DEPTH)) u_sync_fifo ( .rstn(rstn),
                         .wr_en(wr_en),
                         .rd_en(rd_en),
                         .clk(clk),
                         .data_in(data_in),
                         .data_out(data_out),
                         .empty(empty),
                         .full(full)
                        );

  always #10 clk = ~clk;

  initial begin
    clk 	<= 0;
    rstn 	<= 0;
    wr_en 	<= 0;
    rd_en 	<= 0;

    #50 rstn <= 1;
  end


  initial begin
  // 1. Initialize signals and assert reset
  $dumpfile("sync_FIFO_tb.vcd"); 
  $dumpvars(0, tb);
  clk      = 1'b0;
  rstn    = 1'b0;      
  wr_en     = 1'b0;
  rd_en     = 1'b0;
  data_in  = {TB_WIDTH{1'b0}};

  //hold reset for 2 cycles
  repeat (2) @(posedge clk);
  @(negedge clk);
  rstn    = 1'b1;
  wr_en     = 1'b1;      // wrd_en stays 1 from here on
  rd_en     = 1'b0;      // start with rd_en = 0, then toggle every posedge clk


  repeat (40) begin
    @(posedge clk);
    $monitor("t=%0t | wr_en=%b rd_en=%b | w_ptr=%0d r_ptr=%0d count=%0d | full=%b empty=%b | data_out=%0d",
           $time, wr_en, rd_en, u_sync_fifo.w_ptr, u_sync_fifo.r_ptr, u_sync_fifo.count, full, empty, data_out);
    @(negedge clk);
    data_in  = data_in + 1'b1; //+1 on every posedge clk
    rd_en     = ~rd_en;          // toggles every clock cycle 
  end

  //stopping
  @(negedge clk);
  wr_en     = 1'b0;
  rd_en     = 1'b0;
  #40;
  $finish;
end

endmodule