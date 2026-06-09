module uart_loopback_tb();
	
	logic clk;
	
	initial clk = 0;
	logic rst_n;
	logic baud_tick;
	logic [7:0] data_in;
	logic tx_start;
	logic tx_serial;
	logic tx_busy;
	logic tx_done;
	logic [7:0] data_out;
	logic rx_done;
	logic rx_busy;
	
	always #10 clk = ~clk;
	
	baudrategenerator #(.CLK_FREQ(50000000), .BAUD_RATE(115200)) dut1 (
		 .clk(clk),
		 .rst_n(rst_n),
		 .baud_tick(baud_tick)
	);
	UARTtransmit dut2 (
		 .clk(clk),
		 .rst_n(rst_n),
		 .baud_tick(baud_tick),
		 .data_in(data_in),
		 .tx_start(tx_start),
		 .tx_serial(tx_serial),
		 .tx_busy(tx_busy),
		 .tx_done(tx_done)
	);
	
	UARTreceive #(.CLK_FREQ(50000000), .BAUD_RATE(115200)) dut3 (
		.clk(clk),
		.rst_n(rst_n),
		.rx_serial(tx_serial),
		.data_out(data_out),
		.rx_done(rx_done),
		.rx_busy(rx_busy)
	);

	// Task to send one byte and check the result
	task automatic send_and_check(input logic [7:0] byte_to_send);
		@(posedge clk);
		data_in  = byte_to_send;
		tx_start = 1;
		@(posedge clk);
		tx_start = 0;
		@(posedge rx_done);
		if(data_out === byte_to_send)
			$display("PASS: sent 0x%02X, received 0x%02X", byte_to_send, data_out);
		else
			$display("FAIL: sent 0x%02X, expected 0x%02X, got 0x%02X", byte_to_send, byte_to_send, data_out);
		repeat(10) @(posedge clk); // small gap between transmissions
	endtask
	
	initial begin
		rst_n    = 0;
		tx_start = 0;
		data_in  = 0;
		repeat(5) @(posedge clk);
		rst_n = 1;
		repeat(5) @(posedge clk);

		send_and_check(8'hA5);  // mixed pattern
		send_and_check(8'h00);  // all zeros
		send_and_check(8'hFF);  // all ones
		send_and_check(8'h55);  // alternating 01010101
		send_and_check(8'hAA);  // alternating 10101010
		send_and_check(8'h01);  // only LSB
		send_and_check(8'h80);  // only MSB

		$display("All tests complete.");
		$stop;
	end
	
	initial begin
		#500_000_000;
		$display("TIMEOUT");
		$stop;
	end
	
endmodule