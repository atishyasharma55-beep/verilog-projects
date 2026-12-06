`timescale 1ns/1ps
module fifo_tb;
    reg clk = 0, rst = 1, wr_en = 0, rd_en = 0;
    reg  [7:0] din = 0;
    wire [7:0] dout;
    wire full, empty;
    integer i, errors = 0;

    fifo dut (.clk(clk), .rst(rst), .wr_en(wr_en), .rd_en(rd_en),
              .din(din), .dout(dout), .full(full), .empty(empty));

    always #5 clk = ~clk;

    initial begin
        $dumpfile("fifo.vcd"); $dumpvars(0, fifo_tb);
        repeat (2) @(negedge clk);
        rst = 0;
        if (!empty || full) errors = errors + 1;

        // fill completely, then try one extra write (must be ignored)
        for (i = 0; i < 17; i = i + 1) begin
            wr_en = 1; din = i + 8'h20; @(negedge clk);
        end
        wr_en = 0;
        if (!full) errors = errors + 1;

        // read everything back in order
        for (i = 0; i < 16; i = i + 1) begin
            rd_en = 1; @(negedge clk);
            if (dout !== i + 8'h20) errors = errors + 1;
        end
        rd_en = 0;
        if (!empty) errors = errors + 1;

        if (errors == 0) $display("FIFO TEST PASSED");
        else $display("FIFO TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
