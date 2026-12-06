`timescale 1ns/1ps
// Loopback test: transmitter output feeds receiver input
module uart_tb;
    reg clk = 0, rst = 1, start = 0;
    reg  [7:0] tx_data = 0;
    wire line, busy, valid;
    wire [7:0] rx_data;
    integer i, errors = 0, received = 0;
    reg [7:0] got;

    uart_tx #(.CLKS_PER_BIT(16)) t (.clk(clk), .rst(rst), .start(start),
                                   .data(tx_data), .tx(line), .busy(busy));
    uart_rx #(.CLKS_PER_BIT(16)) r (.clk(clk), .rst(rst), .rx(line),
                                   .data(rx_data), .valid(valid));

    always #10 clk = ~clk;
    always @(posedge clk) if (valid) begin got <= rx_data; received = received + 1; end

    initial begin
        $dumpfile("uart.vcd"); $dumpvars(0, uart_tb);
        repeat (4) @(negedge clk);
        rst = 0;
        for (i = 0; i < 50; i = i + 1) begin
            tx_data = $random; start = 1; @(negedge clk); start = 0;
            wait (!busy);
            repeat (40) @(negedge clk);
            if (got !== tx_data || received != i + 1) errors = errors + 1;
        end
        if (errors == 0) $display("UART TEST PASSED (50 bytes)");
        else $display("UART TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
