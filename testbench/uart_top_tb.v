`timescale 1ns/1ps

module uart_top_tb;

reg clk, rst, wr_enb, rdy_clr;
reg [7:0] data_in;

wire busy, tx, rdy;
wire [7:0] data_out;

integer errors;

// 50 MHz clock = 20 ns period
always #10 clk = ~clk;

// UART top module
uart_top DUT (
    .clk(clk),
    .wr_enb(wr_enb),
    .rst(rst),
    .data_in(data_in),
    .busy(busy),
    .tx(tx),
    .rx(tx),             // LOOPBACK
    .rdy_clr(rdy_clr),
    .rdy(rdy),
    .data_out(data_out)
);

// Task to transmit and verify one byte
task test_byte;
    input [7:0] test_data;

    begin
        $display("\nTransmitting: %h", test_data);

        // Apply data and write enable
        @(negedge clk);
        data_in = test_data;
        wr_enb = 1'b1;

        @(negedge clk);
        wr_enb = 1'b0;

        // Check busy
        if (busy !== 1'b1) begin
            $display("FAIL: Busy was not asserted");
            errors = errors + 1;
        end

        // Wait for receiver to finish
        wait (rdy == 1'b1);

        // Verify received data
        if (data_out !== test_data) begin
            $display("FAIL: Expected %h, Received %h",
                     test_data, data_out);
            errors = errors + 1;
        end
        else begin
            $display("PASS: Expected %h, Received %h",
                     test_data, data_out);
        end

        // Clear ready flag
        @(negedge clk);
        rdy_clr = 1'b1;

        @(negedge clk);
        rdy_clr = 1'b0;

        if (rdy !== 1'b0) begin
            $display("FAIL: Ready flag did not clear");
            errors = errors + 1;
        end
        else begin
            $display("PASS: Ready flag cleared");
        end

        // Wait until transmitter becomes idle
        wait (busy == 1'b0);

    end
endtask

initial begin

    $dumpfile("uart_top.vcd");
    $dumpvars(0, uart_top_tb);

    clk = 0;
    rst = 1;
    wr_enb = 0;
    rdy_clr = 0;
    data_in = 0;
    errors = 0;

    // Reset
    repeat (5) @(negedge clk);
    rst = 0;

    repeat (5) @(negedge clk);

    $display("================================");
    $display(" UART INTEGRATED LOOPBACK TEST");
    $display("================================");

    test_byte(8'hA5);
    test_byte(8'h00);
    test_byte(8'hFF);
    test_byte(8'h55);
    test_byte(8'hAA);

    $display("\n================================");

    if (errors == 0)
        $display(" ALL TESTS PASSED!");
    else
        $display(" TESTS FAILED: %0d errors", errors);

    $display("================================");

    #1000;
    $finish;

end

// Global simulation timeout
initial begin
    #20000000;
    $display("ERROR: Simulation timeout!");
    $finish;
end

endmodule