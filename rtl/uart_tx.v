module uart_tx(clk, tx_enb, wr_enb, rst, data_in, busy, tx);

input clk, rst, wr_enb;
input [7:0] data_in;
output reg tx;
output tx_enb, busy;

reg [12:0] tx_counter;
reg [7:0] data;
reg [2:0] index;

parameter idle_state = 2'b00;
parameter start_state = 2'b01;
parameter data_state = 2'b10;
parameter stop_state = 2'b11;

reg [1:0] state = idle_state;

always @(posedge clk) begin
    if (rst) begin
        tx_counter <= 0;
    end
    else if (tx_counter == 5207) begin // cycles for tx op and 9600 baudrate
        tx_counter <= 0;
    end
    else begin
        tx_counter <= tx_counter + 1'b1;
    end
end
    

assign tx_enb = (tx_counter == 0) ? 1'b1:1'b0;


always @(posedge clk) begin
    if (rst) begin
        state <= idle_state;
        tx <= 1'b1;
        data <= 8'b0;
        index <= 3'b0;
    end
    else begin
    case (state)
        idle_state: begin
            if (wr_enb) begin
                state <= start_state;
                data <= data_in;
                index <= 3'h0;
                tx <= 1'b1;                
            end
            else 
            state <= idle_state;
        end

        start_state: begin
            if (tx_enb) begin
                tx <= 1'b0;
                state <= data_state;
            end
            else begin
                state <= start_state;
            end
        end

        data_state: begin
            if (tx_enb) begin
                tx <= data[index];

                if (index == 3'd7) begin
                    state <= stop_state;
                end
                else begin
                    index <= index + 1'b1;
                end
            end
        end

        stop_state: begin
            if (tx_enb) begin
                tx <= 1'b1;
                state <= idle_state;
            end
        end

        default: begin
            tx <= 1'b1;
            state <= idle_state;
        end 
    endcase    
    end
end

assign busy = (state != idle_state);

endmodule