
`timescale 1ns/1ps

module uart_tx_tb;

    reg clk;
    reg rst;
    reg wr_enb;
    reg [7:0] data_in;

    wire tx;
    wire tx_enb;
    wire busy;

    reg [7:0] received_data;
    integer i;

    // DUT
    uart_tx dut (
        .clk(clk),
        .tx_enb(tx_enb),
        .wr_enb(wr_enb),
        .rst(rst),
        .data_in(data_in),
        .busy(busy),
        .tx(tx)
    );

    // 50 MHz clock
    initial clk = 0;
    always #10 clk = ~clk;

    // Reset
    initial begin
        rst = 1;
        wr_enb = 0;
        data_in = 0;

        #100;
        rst = 0;
    end

    // Main test
    initial begin
        wait(rst == 0);
        repeat(5) @(posedge clk);

        $display("\n===== UART TX TEST =====");

        // Transmit A5
        @(negedge clk);
        data_in = 8'hA5;
        wr_enb = 1;

        @(negedge clk);
        wr_enb = 0;

        // Wait for start bit
        wait(tx == 0);
        $display("Start bit detected");

        // Sample data bits at their bit centres
        // Start bit begins at tx falling edge
        #104167;

        received_data = 0;

        for (i = 0; i < 8; i = i + 1) begin
            received_data[i] = tx;
            $display("Bit %0d = %b", i, tx);
            #104167;
        end

        // Stop bit
        if (tx == 1)
            $display("PASS: Stop bit HIGH");
        else
            $display("FAIL: Stop bit LOW");

        if (received_data == 8'hA5)
            $display("PASS: Correct data received: 0x%02h", received_data);
        else
            $display("FAIL: Expected A5, got %02h", received_data);

        wait(busy == 0);

        $display("PASS: Transmitter returned to idle");
        $display("\n===== UART TX TEST FINISHED =====");

        $finish;
    end

    // Watchdog
    initial begin
        #2000000;
        $display("ERROR: TX TEST TIMEOUT");
        $finish;
    end

    // Waveform
    initial begin
        $dumpfile("uart_tx.vcd");
        $dumpvars(0, uart_tx_tb);
    end

endmodule
