
`timescale 1ns/1ps

module uart_rx_tb;

    reg clk;
    reg rst;
    reg rx;
    reg rdy_clr;

    wire rx_enb;
    wire rdy;
    wire [7:0] data_out;

    integer i;
    reg [7:0] test_data;

    // DUT
    uart_rx dut (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .rdy_clr(rdy_clr),
        .rx_enb(rx_enb),
        .rdy(rdy),
        .data_out(data_out)
    );

    // 50 MHz clock
    initial clk = 0;
    always #10 clk = ~clk;

    // UART bit duration: approximately 104.167 us
    task send_bit;
        input bit_value;
        begin
            rx = bit_value;
            #104167;
        end
    endtask

    initial begin
        rst = 1;
        rx = 1;
        rdy_clr = 0;
        test_data = 8'hA5;

        #200;
        rst = 0;

        repeat(10) @(posedge clk);

        $display("\n===== UART RX TEST =====");

        // Start bit
        send_bit(0);

        // Eight data bits, LSB first
        for (i = 0; i < 8; i = i + 1)
            send_bit(test_data[i]);

        // Stop bit
        send_bit(1);

        // Wait for receiver ready
        wait(rdy == 1);

        $display("Received data: 0x%02h", data_out);

        if (data_out == test_data)
            $display("PASS: Correct data received");
        else
            $display("FAIL: Incorrect received data");

        if (rdy)
            $display("PASS: Ready flag asserted");
        else
            $display("FAIL: Ready flag not asserted");

        // Clear ready
        @(negedge clk);
        rdy_clr = 1;

        @(negedge clk);
        rdy_clr = 0;

        repeat(5) @(posedge clk);

        if (!rdy)
            $display("PASS: Ready flag cleared");
        else
            $display("FAIL: Ready flag not cleared");

        $display("\n===== UART RX TEST FINISHED =====");

        $finish;
    end

    // Watchdog
    initial begin
        #2000000;
        $display("ERROR: RX TEST TIMEOUT");
        $finish;
    end

    // Waveform
    initial begin
        $dumpfile("uart_rx.vcd");
        $dumpvars(0, uart_rx_tb);
    end

endmodule
