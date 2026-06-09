module uart_top(
					 input logic MAX10_CLK1_50,
					 input logic [1:0]KEY,
					 input logic [9:0]SW,
					 inout wire ARDUINO_IO[9:8],
					 output logic [9:0]LEDR);
	
	logic baud_tick;
	logic tx_serial;
	logic tx_done;
	logic rx_busy;
	
	baudrategenerator #(.CLK_FREQ(50000000), .BAUD_RATE(115200)) brg (
		 .clk(MAX10_CLK1_50),
		 .rst_n(KEY[0]),
		 .baud_tick(baud_tick)
	);

	UARTtransmit tx (
		 .clk(MAX10_CLK1_50),
		 .rst_n(KEY[0]),
		 .baud_tick(baud_tick),
		 .data_in(SW[7:0]),
		 .tx_start(~KEY[1]),
		 .tx_serial(ARDUINO_IO[9]),
		 .tx_busy(LEDR[9]),
		 .tx_done(tx_done)
	);
	
	UARTreceive #(.CLK_FREQ(50000000), .BAUD_RATE(115200)) rx (
		.clk(MAX10_CLK1_50),
		.rst_n(KEY[0]),
		.rx_serial(ARDUINO_IO[8]),
		.data_out(LEDR[7:0]),
		.rx_done(LEDR[8]),
		.rx_busy(rx_busy)
	);
	
endmodule