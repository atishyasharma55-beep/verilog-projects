`timescale 1ns/1ps
module alu_tb;
    reg  [7:0] a, b;
    reg  [2:0] op;
    wire [7:0] y;
    wire       carry, zero;
    reg  [8:0] exp;
    integer i, errors = 0;

    alu dut (.a(a), .b(b), .op(op), .y(y), .carry(carry), .zero(zero));

    initial begin
        $dumpfile("alu.vcd"); $dumpvars(0, alu_tb);
        for (i = 0; i < 1000; i = i + 1) begin
            a = $random; b = $random; op = $random;
            #10;
            case (op)
                3'd0: exp = a + b;
                3'd1: exp = {1'b0, a} - {1'b0, b};
                3'd2: exp = {1'b0, a & b};
                3'd3: exp = {1'b0, a | b};
                3'd4: exp = {1'b0, a ^ b};
                3'd5: exp = {1'b0, ~a};
                3'd6: exp = {1'b0, a[6:0], 1'b0};
                default: exp = {2'b00, a[7:1]};
            endcase
            if ({carry, y} !== exp || zero !== (exp[7:0] == 0)) errors = errors + 1;
        end
        if (errors == 0) $display("ALU TEST PASSED (1000 random vectors)");
        else $display("ALU TEST FAILED: %0d errors", errors);
        $finish;
    end
endmodule
