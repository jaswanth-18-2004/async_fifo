`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 11:48:25
// Design Name: 
// Module Name: asyn_fifo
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


module async_fifo #(parameter DW = 8, parameter AW = 4) (   // depth = 2^4 = 16
    input  logic          wclk, wrst_n, winc,
    input  logic [DW-1:0] wdata,
    output logic          full,
    input  logic          rclk, rrst_n, rinc,
    output logic [DW-1:0] rdata,
    output logic          empty
);
    logic [DW-1:0] mem [0:(1<<AW)-1];

    // Pointers have 1 extra bit to tell full and empty apart
    logic [AW:0] wbin, wgray, wbin_next, wgray_next;
    logic [AW:0] rbin, rgray, rbin_next, rgray_next;
    logic [AW:0] rgray_s1, rgray_s2;   // read pointer synced to wclk
    logic [AW:0] wgray_s1, wgray_s2;   // write pointer synced to rclk

    // ---------- Write side ----------
    assign wbin_next  = wbin + (winc && !full);
    assign wgray_next = (wbin_next >> 1) ^ wbin_next;   // binary to Gray

    always_ff @(posedge wclk)
        if (winc && !full) mem[wbin[AW-1:0]] <= wdata;

    always_ff @(posedge wclk or negedge wrst_n)
        if (!wrst_n) {wbin, wgray, full} <= '0;
        else begin
            wbin  <= wbin_next;
            wgray <= wgray_next;
            // full: top 2 bits differ, remaining bits same
            full  <= (wgray_next == {~rgray_s2[AW:AW-1], rgray_s2[AW-2:0]});
        end

    always_ff @(posedge wclk or negedge wrst_n)
        if (!wrst_n) {rgray_s2, rgray_s1} <= '0;
        else         {rgray_s2, rgray_s1} <= {rgray_s1, rgray};

    // ---------- Read side ----------
    assign rbin_next  = rbin + (rinc && !empty);
    assign rgray_next = (rbin_next >> 1) ^ rbin_next;

    assign rdata = mem[rbin[AW-1:0]];   // next data is already visible

    always_ff @(posedge rclk or negedge rrst_n)
        if (!rrst_n) begin
            rbin  <= '0;
            rgray <= '0;
            empty <= 1'b1;
        end else begin
            rbin  <= rbin_next;
            rgray <= rgray_next;
            empty <= (rgray_next == wgray_s2);
        end

    always_ff @(posedge rclk or negedge rrst_n)
        if (!rrst_n) {wgray_s2, wgray_s1} <= '0;
        else         {wgray_s2, wgray_s1} <= {wgray_s1, wgray};
endmodule
