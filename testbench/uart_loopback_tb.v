
`timescale 1ns/1ps

module uart_loopback_tb;

    reg clk;
    reg rst;
    reg wr_enb;
    reg rdy_clr;
    reg [7:0] data_in;

    wire tx;
    wire tx_enb;
    wire busy;

    wire rx_enb;
    wire rdy;
    wire [7:0] data_out;

    integer timeout;

    // UART transmitter
    uart_tx transmitter (
        .clk(clk),
        .tx_enb(tx_enb),
        .wr_enb(wr_enb),
        .rst(rst),
        .data_in(data_in),
        .busy(busy),
        .tx(tx)
    );

    // UART receiver
    uart_rx receiver (
        .clk(clk),
        .rst(rst),
        .rx(tx),
        .rdy_clr(rdy_clr),
        .rx_enb(rx_enb),
        .rdy(rdy),
        .data_out(data_out)
    );

    // 50 MHz clock
    initial clk = 0;
    always #10 clk = ~clk;

    // Main test
    initial begin
        rst = 1;
        wr_enb = 0;
        rdy_clr = 0;
        data_in = 0;

        #200;
        rst = 0;

        repeat(10) @(posedge clk);

        $display("\n===== UART LOOPBACK TEST =====");

        // Transmit A5
        @(negedge clk);
        data_in = 8'hA5;
        wr_enb = 1;

        @(negedge clk);
        wr_enb = 0;

        // Wait for receiver
        wait(rdy == 1);

        $display("TRANSMITTED DATA: 0xA5");
        $display("RECEIVED DATA:    0x%02h", data_out);

        if (data_out == 8'hA5)
            $display("PASS: UART loopback data matched");
        else
            $display("FAIL: UART loopback data mismatch");

        if (!busy)
            $display("PASS: Transmitter returned to IDLE");
        else
            $display("FAIL: Transmitter still busy");

        if (rdy)
            $display("PASS: Receiver ready flag asserted");
        else
            $display("FAIL: Receiver ready flag not asserted");

        // Clear receiver ready flag
        @(negedge clk);
        rdy_clr = 1;

        @(negedge clk);
        rdy_clr = 0;

        repeat(5) @(posedge clk);

        if (!rdy)
            $display("PASS: Receiver ready flag cleared");
        else
            $display("FAIL: Receiver ready flag not cleared");

        $display("\n===== LOOPBACK TEST FINISHED =====");

        $finish;
    end

    // Watchdog
    initial begin
        #2000000;
        $display("ERROR: LOOPBACK TEST TIMEOUT");
        $finish;
    end

    // Waveform
    initial begin
        $dumpfile("uart_loopback.vcd");
        $dumpvars(0, uart_loopback_tb);
    end

endmodule
