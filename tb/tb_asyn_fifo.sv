`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 24.12.2026 11:48:54
// Design Name: 
// Module Name: tb_asyn_fifo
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


module tb_asyn_fifo;
    logic wclk = 0, rclk = 0, wrst_n = 0, rrst_n = 0;
    logic winc = 0, rinc = 0, full, empty;
    logic [7:0] wdata = 0, rdata;

    logic [7:0] expected [0:4095];    // copy of everything written
    int wcount = 0, rcount = 0, errors = 0, full_seen = 0;
    int wr_pct = 0, rd_pct = 0;       // how often to write / read

    async_fifo dut (.*);

    always #5  wclk = ~wclk;   // 100 MHz
    always #13 rclk = ~rclk;   // about 38 MHz

    always @(negedge wclk) begin
        winc  = wrst_n && ($urandom_range(1, 100) <= wr_pct);
        wdata = $urandom;
    end
    always @(negedge rclk)
        rinc = rrst_n && ($urandom_range(1, 100) <= rd_pct);

    // Remember accepted writes
    always @(posedge wclk) if (wrst_n) begin
        if (full) full_seen++;
        if (winc && !full) begin
            expected[wcount] = wdata;
            wcount++;
        end
    end

    // Check every accepted read
    always @(posedge rclk) if (rrst_n && rinc && !empty) begin
        if (rdata !== expected[rcount]) begin
            errors++;
            $display("FAIL at %0t: expected %h got %h", $time, expected[rcount], rdata);
        end
        rcount++;
    end

    initial begin
        #40 wrst_n = 1; rrst_n = 1;
        wr_pct = 100; rd_pct = 0;   #500;    // fill until FULL
        wr_pct = 0;   rd_pct = 100; #800;    // drain until EMPTY
        wr_pct = 50;  rd_pct = 50;  #10000;  // both together
        wr_pct = 0;   rd_pct = 100; #1000;   // drain the rest

        $display("written=%0d read=%0d full_cycles=%0d", wcount, rcount, full_seen);
        if (errors == 0 && wcount == rcount && wcount > 0 && full_seen > 0 && empty)
            $display("TEST PASSED");
        else
            $display("TEST FAILED: errors=%0d", errors);
        $finish;
    end
endmodule
