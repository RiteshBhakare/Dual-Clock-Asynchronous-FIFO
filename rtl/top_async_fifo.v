`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 19.12.2026 14:50:48
// Design Name: 
// Module Name: top_async_fifo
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


module top_async_fifo #(parameter DEPTH = 8, DATA_WIDTH= 8)(
        input wclk, wrst_n,
        input rclk, rrst_n,
        input w_en, r_en,
        input [DATA_WIDTH-1:0] data_in,
        output [DATA_WIDTH-1:0] data_out,
        output full, empty);
        
localparam PTR_WIDTH = $clog2(DEPTH);

wire [PTR_WIDTH:0] g_wptr_sync, g_rptr_sync;
wire [PTR_WIDTH:0] b_wptr, b_rptr;
wire [PTR_WIDTH:0] g_wptr, g_rptr;


two_flip_flop_synchronizer #(PTR_WIDTH) sync_wptr (rclk, rrst_n, g_wptr, g_wptr_sync); //write pointer to read clk domain
two_flip_flop_synchronizer #(PTR_WIDTH) sync_rptr (wclk, wrst_n, g_rptr, g_rptr_sync); // read pointer to write clk domain

wptr_handler #(PTR_WIDTH) wptr_h (wclk, wrst_n, w_en, g_rptr_sync, b_wptr, g_wptr, full);
rptr_handler #(PTR_WIDTH) rptr_h (rclk, rrst_n, r_en, g_wptr_sync, b_rptr, g_rptr, empty);
fifo_memory #(DEPTH, DATA_WIDTH, PTR_WIDTH) fifom (wclk, w_en, rclk, r_en, b_wptr, b_rptr, data_in, full, empty, data_out);


endmodule
