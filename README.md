# UART-implementation-using-verilog

Overview

This project implements a UART (Universal Asynchronous Receiver/Transmitter) using Verilog HDL. The design consists of a UART transmitter, receiver and a top-level integration module. The implementation was simulated using Icarus Verilog and analysed using GTKWave.

Features
  1. UART transmitter and receiver.
  2. 9600 baud communication.
  3. 50 MHz system clock.
  4. 8-bit data transmission.
  5. LSB-first data transmission.
  6. 16× oversampling in the receiver.
  7. FSM-based transmitter and receiver.
  8. TX/RX top-level integration.
  9. Loopback verification.

This project contain three files 
  1. uart_tx.v -> has the transmission file
  2. uart_rx.v -> has the receiver file
  3. uart_top.v -> combine both of the uart_tx and uart_rx into one file for easier usage

Verification was done by using GTKwave and the code was compiled using icarus iverilog.

Tools used
  1. Verilog HDL
  2. Icarus verilog
  3. GTKwave
  4. Git and Github
  5. ChatGPT (assistance for testbench development and debugging)

This implementation currently focuses on basic 8-bit UART communication with one start bit and one stop bit. Additional features such as parity checking, configurable data width and framing-error reporting are not implemented.

Author 

Aman Ghoroi
