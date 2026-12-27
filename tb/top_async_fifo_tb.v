`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.12.2026 15:06:50
// Design Name: 
// Module Name: top_async_fifo_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module top_async_fifo_tb;
parameter DEPTH = 8;
parameter DATA_WIDTH = 8;

reg wclk, wrst_n;
reg rclk, rrst_n;
reg w_en, r_en;
reg [DATA_WIDTH-1:0] data_in;

wire [DATA_WIDTH-1:0] data_out;
wire full, empty;

// DUT instantiation
top_async_fifo #(
    .DEPTH(DEPTH),
    .DATA_WIDTH(DATA_WIDTH)
) dut (
    .wclk(wclk),
    .wrst_n(wrst_n),
    .rclk(rclk),
    .rrst_n(rrst_n),
    .w_en(w_en),
    .r_en(r_en),
    .data_in(data_in),
    .data_out(data_out),
    .full(full),
    .empty(empty)
);

// Write clock: 10 ns period
initial begin
    wclk = 0;
    forever #5 wclk = ~wclk;
end

// Read clock: 14 ns period
initial begin
    rclk = 0;
    forever #7 rclk = ~rclk;
end

// Test sequence
initial begin

    // Initialize signals
    wrst_n = 0;
    rrst_n = 0;
    w_en = 0;
    r_en = 0;
    data_in = 0;

    // Reset
    #20;
    wrst_n = 1;
    rrst_n = 1;

    #20;

    // TEST 1: Write 8 data values
    $display("TEST 1: Writing data");

    repeat (8) begin
        @(negedge wclk);
        w_en = 1;
        data_in = data_in + 8'h11;
    end

    @(negedge wclk);
    w_en = 0;

    #30;

    // TEST 2: Check FULL condition
    $display("TEST 2: Checking FULL");

    if (full)
        $display("PASS: FIFO is FULL");
    else
        $display("FAIL: FIFO is not FULL");

    // TEST 3: Read 8 data values
    $display("TEST 3: Reading data");

    repeat (8) begin
        @(negedge rclk);
        r_en = 1;

        @(posedge rclk);
        #1;
        $display("Read Data = %h", data_out);
    end

    @(negedge rclk);
    r_en = 0;

    #30;

    // TEST 4: Check EMPTY condition
    $display("TEST 4: Checking EMPTY");

    if (empty)
        $display("PASS: FIFO is EMPTY");
    else
        $display("FAIL: FIFO is not EMPTY");

    // TEST 5: Simultaneous read and write
    $display("TEST 5: Simultaneous read/write");

    repeat (4) begin
        @(negedge wclk);
        w_en = 1;
        data_in = data_in + 1;

        @(negedge rclk);
        r_en = 1;
    end

    @(negedge wclk);
    w_en = 0;

    @(negedge rclk);
    r_en = 0;

    #50;

    $display("Simulation completed");

    $finish;
end

// Monitor signals
initial begin
    $monitor("Time=%0t | WCLK=%b WEN=%b DATA_IN=%h | RCLK=%b REN=%b DATA_OUT=%h | FULL=%b EMPTY=%b",
              $time, wclk, w_en, data_in,
              rclk, r_en, data_out, full, empty);
end

endmodule
