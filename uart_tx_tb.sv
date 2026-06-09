module uart_tx_tb();
	logic clk;
	
	initial clk = 0;
	logic rst_n;
	logic baud_tick;
	logic [7:0] data_in;
	logic tx_start;
	logic tx_serial;
	logic tx_busy;
	logic tx_done;
	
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
	
	initial begin
		rst_n = 0;
		repeat(5) @(posedge clk);
		rst_n = 1;
		repeat(5) @(posedge clk);
		
		data_in = 8'hA5;
		tx_start = 1;
		repeat(1) @(posedge clk);
		tx_start = 0;
		
		repeat(5000) @(posedge clk); // After asserting data_in we need 10 baud periods to complete
											  // One baud period is 434 so 434 x 10 = 4340 round up to 5000
		
		$stop;
	end
	
endmodule

