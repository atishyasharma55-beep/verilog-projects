// 8-bit combinational ALU
module alu (
    input      [7:0] a,
    input      [7:0] b,
    input      [2:0] op,
    output reg [7:0] y,
    output reg       carry,   // carry out for ADD, borrow for SUB
    output           zero
);
    always @(*) begin
        carry = 1'b0;
        case (op)
            3'b000: {carry, y} = a + b;      // ADD
            3'b001: {carry, y} = a - b;      // SUB
            3'b010: y = a & b;               // AND
            3'b011: y = a | b;               // OR
            3'b100: y = a ^ b;               // XOR
            3'b101: y = ~a;                  // NOT
            3'b110: y = a << 1;              // Shift left
            default: y = a >> 1;             // Shift right
        endcase
    end
    assign zero = (y == 8'd0);
endmodule
