`timescale 1ns/1ps
module adders_tb;
    reg a, b, cin;
    wire hs, hc, fs, fc;
    integer i, errors = 0;

    half_adder h (.a(a), .b(b), .sum(hs), .carry(hc));
    full_adder f (.a(a), .b(b), .cin(cin), .sum(fs), .cout(fc));

    initial begin
        $dumpfile("adders.vcd"); $dumpvars(0, adders_tb);
        $display("a b cin | HA: c s | FA: c s");
        for (i = 0; i < 8; i = i + 1) begin
            {a, b, cin} = i;
            #10;
            $display("%b %b  %b  |     %b %b |     %b %b", a, b, cin, hc, hs, fc, fs);
            if ({hc, hs} !== a + b) errors = errors + 1;
            if ({fc, fs} !== a + b + cin) errors = errors + 1;
        end
        if (errors == 0) $display("ADDERS TEST PASSED");
        else $display("ADDERS TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
