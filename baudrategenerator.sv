module baudrategenerator #(
							 parameter int CLK_FREQ = 50000000,
							 parameter int BAUD_RATE = 115200
						  )(
							 input logic clk,
							 input logic rst_n,
							 output logic baud_tick
						   );
								
			localparam int DIVISOR = CLK_FREQ / BAUD_RATE; // Clock freq. divided by desired baud rate
																		  // Gives clock cycles per one baud period
			
			logic [$clog2(DIVISOR)-1:0] count;
			
			always_ff @(posedge clk) begin
				if(!rst_n) begin
					count <= 0;
					baud_tick <= 0;
				end
				
				else if(count == DIVISOR-1) begin
					count <= 0;
					baud_tick <= 1;
				end
				
				else begin
					count <= count + 1;
					baud_tick <= 0;
				end
				
			end
		
endmodule

