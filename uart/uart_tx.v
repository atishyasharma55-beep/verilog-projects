// UART transmitter: 8 data bits, no parity, 1 stop bit
// CLKS_PER_BIT = clock frequency / baud rate (50 MHz / 115200 = 434)
module uart_tx #(parameter CLKS_PER_BIT = 434) (
    input            clk,
    input            rst,
    input            start,
    input      [7:0] data,
    output reg       tx,
    output           busy
);
    reg [9:0]  shifter;               // {stop, data, start}
    reg [3:0]  bits_left;
    reg [15:0] count;

    assign busy = (bits_left != 0);

    always @(posedge clk) begin
        if (rst) begin
            tx <= 1'b1; bits_left <= 0; count <= 0; shifter <= 10'h3FF;
        end else if (!busy) begin
            tx <= 1'b1;
            if (start) begin
                shifter <= {1'b1, data, 1'b0};
                bits_left <= 4'd10;
                count <= 0;
            end
        end else begin
            tx <= shifter[0];
            if (count == CLKS_PER_BIT - 1) begin
                count <= 0;
                shifter <= {1'b1, shifter[9:1]};
                bits_left <= bits_left - 1'b1;
            end else
                count <= count + 1'b1;
        end
    end
endmodule
