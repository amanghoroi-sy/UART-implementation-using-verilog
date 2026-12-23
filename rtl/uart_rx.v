module uart_rx(clk ,rst ,rx ,rdy_clr, rx_enb, rdy, data_out);

input clk, rst, rx, rdy_clr;

output reg rdy;
output reg [7:0] data_out;
output rx_enb;

parameter start_state = 2'b00;
parameter data_out_state = 2'b01;
parameter stop_state = 2'b10;
reg [9:0] rx_counter;

reg [1:0] state = start_state;
reg [3:0] sample = 4'b0000;
reg [2:0] index = 3'b000;
reg [7:0] temp_register = 8'b0;

always @(posedge clk) begin
    if (rst) begin
        rx_counter <= 0;
    end
    else if (rx_counter == 324) begin // cycles for rx op and 9600 baudrate with 16 sampling 
        rx_counter <= 0;
    end
    else begin
        rx_counter <= rx_counter + 1'b1;
    end
end

assign rx_enb = (rx_counter == 0) ? 1'b1:1'b0;

always @(posedge clk) begin
    if (rst) begin
        rdy <= 0;
        data_out <= 0;
        state <= start_state;
        sample <= 0;
        index <= 0;
        temp_register <= 0;
    end
    else if (rdy_clr) begin
        rdy <= 0;
    end
    else if (rx_enb) begin
        case (state)
            start_state: begin
                if (rx == 1'b0) begin
                    if (sample == 7) begin
                        state <= data_out_state;
                        sample <= 0;
                        index <= 0;
                        temp_register <= 0;
                    end
                    else begin
                        sample <= sample + 1'b1;
                    end
                    end
                else begin
                    sample <= 0;
                end
            end

            data_out_state: begin
                if (sample == 15) begin
                    sample <= 0;
                    temp_register[index] <= rx;
                
                if (index == 7) begin
                    state <= stop_state;
                end
                else begin
                    index <= index + 1'b1;
                end
                end
                else begin
                    sample <= sample + 1'b1;
                end
            end

            stop_state: begin
                if (sample == 15) begin
                    sample <= 0;
                    state <= start_state;

                    if (rx == 1'b1) begin
                        data_out <= temp_register;
                        rdy <= 1'b1;
                    end
                    end
                else begin
                    sample <= sample + 1'b1;
                end
            end

            default: begin
                state <= start_state;
            end
        endcase
    end
end
    
endmodule