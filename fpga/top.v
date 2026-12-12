module top(
    output wire led_full,      
    output wire led_empty,      
    output wire led_b,      
    output wire [3:0] dbg_out 
    //RED  - full
    //GREEN- empty
    //BLUE - heartbeat(1hz)
    //header pins - lower 4 bits of data_out
);

    // internal oscillator 48/4=12Mhz
    wire clk_12mhz;
    SB_HFOSC #(
        .CLKHF_DIV("0b10") // 0b00=48MHz, 0b01=24MHz, 0b10=12MHz, 0b11=6MHz
    ) u_hfosc (
        .CLKHFPU(1'b1),
        .CLKHFEN(1'b1),
        .CLKHF(clk_12mhz)
    );

    //power-on reset ,holds rstn = 0 for first 16 cycles after configuration
    reg [3:0] por_cnt = 4'd0;
    wire rstn = &por_cnt; // Becomes 1 once por_cnt reaches 4'b1111(16 cycles)
    always @(posedge clk_12mhz) begin
        if (!rstn)
            por_cnt <= por_cnt + 1'b1;
    end

    // clock divider to create a 1 Hz from 12 MHz
    reg [23:0] div_cnt = 24'd0;
    reg tick_1hz = 1'b0;
    always @(posedge clk_12mhz) begin
        if (!rstn) begin
            div_cnt  <= 24'd0;
            tick_1hz <= 1'b0;
        end else if (div_cnt == 24'd11_999_999) begin
            div_cnt  <= 24'd0;
            tick_1hz <= 1'b1;
        end else begin
            div_cnt  <= div_cnt + 1'b1;
            tick_1hz <= 1'b0;
        end
    end

    // 4. Automatic Fill-Then-Drain Controller (every 1 second)
    // Phase 0 (drain_mode = 0): writes 0, 1, 2... until FIFO becomes full
    // Phase 1 (drain_mode = 1): reads words out until FIFO becomes empty
    reg       drain_mode = 1'b0;
    reg [7:0] test_data  = 8'd0;
    wire      fifo_full;
    wire      fifo_empty;
    wire [7:0] fifo_dout;
    wire [3:0] fifo_count;

    always @(posedge clk_12mhz) begin
        if (!rstn) begin
            drain_mode <= 1'b0;
            test_data  <= 8'd0;
        end else if (tick_1hz) begin
            if (!drain_mode) begin
                if (fifo_full)
                    drain_mode <= 1'b1;      // Switch to reading once full
                else
                    test_data  <= test_data + 1'b1;
            end else begin
                if (fifo_empty)
                    drain_mode <= 1'b0;      // Switch back to writing once empty
            end
        end
    end

    // Pulse wr_en or rd_en for exactly 1 fast clock cycle per second
    wire wr_en = tick_1hz && !drain_mode && !fifo_full;
    wire rd_en = tick_1hz &&  drain_mode && !fifo_empty;

    // 5. Instantiate your exact sync_FIFO module
    sync_FIFO #(
        .WIDTH(8),
        .DEPTH(8)
    ) u_fifo (
        .clk      (clk_12mhz),
        .rstn     (rstn),
        .wr_en    (wr_en),
        .rd_en    (rd_en),
        .data_in  (test_data),
        .data_out (fifo_dout),
        .full     (fifo_full),
        .empty    (fifo_empty),
        .count    (fifo_count)
    );

    // 6. Drive Outputs (NOTE: VSDSquadron Mini RGB LEDs are typically active-low)
    reg heartbeat = 1'b0;
    always @(posedge clk_12mhz) begin
        if (tick_1hz)
            heartbeat <= ~heartbeat;
    end

    assign led_full   = fifo_full;   // Red ON when FIFO is full
    assign led_empty   =fifo_empty;  // Green ON when FIFO is empty
    assign led_b   = ~heartbeat;   // Blue blinks every 1 second
    assign dbg_out = fifo_dout[3:0];

endmodule


