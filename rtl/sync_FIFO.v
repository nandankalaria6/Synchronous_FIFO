`timescale 1ns/1ps

module sync_FIFO #(parameter WIDTH = 8 ,parameter DEPTH = 8)
(
    input wire clk,
    input wire rstn,
    input wire wr_en,
    input wire rd_en,
    input wire [WIDTH-1 : 0] data_in,
    output reg [WIDTH-1 : 0] data_out,
    output wire full,
    output wire empty,
    output [$clog2(DEPTH):0] count 
);

    reg [$clog2(DEPTH): 0] w_ptr;
    reg [$clog2(DEPTH): 0] r_ptr;
    //if like DEPTH is 8 bits, we make 4 bit pointers to see wrap arounds


    reg [WIDTH-1:0] fifo[DEPTH-1:0];

    always@(posedge clk)
        begin
            if(!rstn) w_ptr <= 0;
            else
                begin
                    if(wr_en & ~full)
                        begin
                            fifo[w_ptr[$clog2(DEPTH)-1:0]] <= data_in;
                            w_ptr <= w_ptr + 1'b1;
                        end
                end
        end
    // write vadi masti

    always@(posedge clk)
        begin
            if(!rstn)r_ptr <= 0;
            else 
                begin
                    if(rd_en & ~empty)
                        begin
                            data_out <= fifo[r_ptr[$clog2(DEPTH)-1:0]];
                            r_ptr <= r_ptr +1'b1;
                        end
                end
        end
    // read vadi masti


    assign empty = (w_ptr == r_ptr);
    //1 extra bit so wrap arounds taken care of 

    assign full = (w_ptr[$clog2(DEPTH)] != r_ptr[$clog2(DEPTH)]) && (w_ptr[$clog2(DEPTH)-1:0] == r_ptr[$clog2(DEPTH)-1:0]);
    // wrap around ex if r_ptr at 0010 and w_ptr at 1010, then w_ptr has wrapped around
    assign count = w_ptr - r_ptr;

endmodule