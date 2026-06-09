module UARTtransmit (
		input logic clk,
		input logic rst_n,
		input logic baud_tick,
		input logic [7:0]data_in,
		input logic tx_start,
		output logic tx_serial,
		output logic tx_busy,
		output logic tx_done
	);
	
	typedef enum logic [1:0] {
		IDLE = 2'b00,
		START = 2'b01,
		DATA = 2'b10,
		STOP = 2'b11
	} state_t;

	state_t ps, ns;

	logic [2:0] count;
	logic [7:0] shift_reg;
	logic tx_start_latch;
	
	// Latch tx_start so FSM sees the signal
	always_ff @(posedge clk) begin
     if (!rst_n) tx_start_latch <= 0;
     else if (tx_start) tx_start_latch <= 1;
     else if (ps == START) tx_start_latch <= 0;
	end

	// tx_done logic
	always_ff @(posedge clk) begin
		tx_done <= 1'b0;
		if(baud_tick && ps == STOP) tx_done <= 1'b1;
	end

	// Count logic
	always_ff @(posedge clk) begin
		if(!rst_n) count <= 0;

		else if(baud_tick) begin
			if(ps == DATA) begin
				if(count == 7) count <= 0;
				else count <= count + 1;
			end
		end
	end

	// Next State Logic
	always_ff @(posedge clk) begin
		if(!rst_n) begin
				ps <= IDLE;
			end
		else if(baud_tick) begin
				ps <= ns;
		end
	end	

	// Shift Register
	always_ff @(posedge clk) begin
		if(!rst_n) begin
			shift_reg <= '0;
		end
		else if(baud_tick) begin
			if(tx_start_latch) begin
				shift_reg <= data_in;
			end
			else if (ps == DATA) begin
				shift_reg <= {1'b0, shift_reg[7:1]};
			end
		end
	end

	// Output Logic
	always_comb begin
		tx_serial = 0;
		tx_busy = 0;
		case(ps)
			IDLE: begin
				tx_serial = 1; // TX line is high when not communicating
				tx_busy = 0;
			end
			START: begin
				tx_serial = 0; // Pull the line low to initiate communication
				tx_busy = 1;
			end
			DATA: begin
				tx_serial = shift_reg[0];
				tx_busy = 1;
			end
			STOP: begin
				tx_serial = 1; // Release the line back to high
				tx_busy = 1;
			end
			default: begin
				tx_serial = 1; // Leave the line high
				tx_busy = 0;
			end
		endcase
	end

	// State Transitions
	always_comb begin
		ns = ps;
		case(ps)
			IDLE: begin
				if (tx_start_latch == 1) ns = START;
				else ns = IDLE;
			end
			START: begin
				ns = DATA;
			end
			DATA: begin
				if(count == 7) ns = STOP;
				else ns = DATA;
			end
			STOP: begin
				ns = IDLE;
			end
			default: begin
				ns = IDLE;
			end
		endcase
	end
	
endmodule