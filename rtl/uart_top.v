module uart_top (clk, wr_enb, rst, data_in, busy, tx,rx ,rdy_clr, rdy, data_out);

    input clk, rst, wr_enb, rx, rdy_clr;
    input [7:0] data_in;

    output busy, tx, rdy;
    output [7:0] data_out;

    wire tx_enb, rx_enb;

    uart_tx m1 (.clk(clk), .tx_enb(), .wr_enb(wr_enb), .rst(rst), .data_in(data_in), .busy(busy), .tx(tx)); 

    uart_rx m2 (.clk(clk) ,.rst(rst) ,.rx(rx) ,.rdy_clr(rdy_clr), .rx_enb(), .rdy(rdy), .data_out(data_out));

endmodule