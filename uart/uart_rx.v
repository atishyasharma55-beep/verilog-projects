// UART receiver: 8N1, samples each bit at its middle
module uart_rx #(parameter CLKS_PER_BIT = 434) (
    input            clk,
    input            rst,
    input            rx,
    output reg [7:0] data,
    output reg       valid            // high for one clock when data is ready
);
    localparam IDLE = 2'd0, START = 2'd1, DATA = 2'd2, STOP = 2'd3;

    reg [1:0]  state;
    reg [15:0] count;
    reg [2:0]  index;
    reg        rx_meta, rx_sync;      // two flip-flop synchronizer

    always @(posedge clk) begin
        rx_meta <= rx;
        rx_sync <= rx_meta;
    end

    always @(posedge clk) begin
        if (rst) begin
            state <= IDLE; count <= 0; index <= 0; data <= 0; valid <= 0;
        end else begin
            valid <= 1'b0;
            case (state)
                IDLE: begin
                    count <= 0; index <= 0;
                    if (!rx_sync) state <= START;
                end
                START: if (count == CLKS_PER_BIT/2 - 1) begin
                    count <= 0;
                    state <= rx_sync ? IDLE : DATA;   // reject glitches
                end else count <= count + 1'b1;
                DATA: if (count == CLKS_PER_BIT - 1) begin
                    count <= 0;
                    data[index] <= rx_sync;           // LSB first
                    if (index == 3'd7) state <= STOP;
                    else index <= index + 1'b1;
                end else count <= count + 1'b1;
                STOP: if (count == CLKS_PER_BIT - 1) begin
                    count <= 0;
                    valid <= rx_sync;                 // stop bit must be 1
                    state <= IDLE;
                end else count <= count + 1'b1;
            endcase
        end
    end
endmodule
