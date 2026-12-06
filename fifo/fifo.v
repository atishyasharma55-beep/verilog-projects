// Synchronous FIFO. DEPTH = 2**ADDR_W
module fifo #(parameter DATA_W = 8, parameter ADDR_W = 4) (
    input                   clk,
    input                   rst,      // synchronous, active high
    input                   wr_en,
    input                   rd_en,
    input      [DATA_W-1:0] din,
    output reg [DATA_W-1:0] dout,     // valid one clock after a read
    output                  full,
    output                  empty
);
    reg [DATA_W-1:0] mem [0:(1<<ADDR_W)-1];
    reg [ADDR_W:0]   wptr, rptr;      // extra MSB tells full from empty

    assign empty = (wptr == rptr);
    assign full  = (wptr[ADDR_W] != rptr[ADDR_W]) &&
                   (wptr[ADDR_W-1:0] == rptr[ADDR_W-1:0]);

    always @(posedge clk) begin
        if (rst) begin
            wptr <= 0; rptr <= 0; dout <= 0;
        end else begin
            if (wr_en && !full) begin
                mem[wptr[ADDR_W-1:0]] <= din;
                wptr <= wptr + 1'b1;
            end
            if (rd_en && !empty) begin
                dout <= mem[rptr[ADDR_W-1:0]];
                rptr <= rptr + 1'b1;
            end
        end
    end
endmodule
