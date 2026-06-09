module UARTreceive #(
    parameter int CLK_FREQ = 50000000,
    parameter int BAUD_RATE = 115200
                    ) (
    input logic clk,
    input logic rst_n,
    input logic rx_serial,
    output logic [7:0]data_out,
    output logic rx_done,
    output logic rx_busy
                    );
    localparam int FULLCYCLE = CLK_FREQ / BAUD_RATE;  // one full baud period in clock cycles
    localparam int HALFCYCLE = FULLCYCLE / 2;          // half baud period for mid-bit alignment

    typedef enum logic [1:0] {
        IDLE  = 2'b00,
        START = 2'b01,
        DATA  = 2'b10,
        STOP  = 2'b11
    } state_t;

    state_t ps, ns;

    logic [$clog2(FULLCYCLE)-1:0] clk_count;
    logic [7:0] rx_buffer;
    logic [2:0] bit_index;

    // Double-flop synchroniser
    logic rx_d1, rx_d2;
    always_ff @(posedge clk) begin
        rx_d1 <= rx_serial;
        rx_d2 <= rx_d1;
    end

    // Main always_ff
    always_ff @(posedge clk) begin
        if(!rst_n) begin
            ps        <= IDLE;
            clk_count <= 0;
            rx_buffer <= 0;
            bit_index <= 0;
            rx_busy   <= 0;
            data_out  <= 0;
        end else begin

            if(ps == DATA && clk_count == FULLCYCLE - 1) begin
                rx_buffer[bit_index] <= rx_d2;
                bit_index            <= bit_index + 1;
            end

            if(ps != ns) begin
                clk_count <= 0;
            end else begin
                case(ps)
                    START: clk_count <= clk_count + 1;
                    DATA: begin
                        if(clk_count == FULLCYCLE - 1) clk_count <= 0;
                        else clk_count <= clk_count + 1;
                    end
                    STOP: clk_count <= clk_count + 1;
                    default: clk_count <= 0;
                endcase
            end

            if(ps == IDLE) rx_busy <= 1'b0;
            else           rx_busy <= 1'b1;

            if(ps == STOP && clk_count == FULLCYCLE - 1) data_out <= rx_buffer;

            ps <= ns;
        end
    end

    // rx_done Logic
    always_ff @(posedge clk) begin
        if(!rst_n) rx_done <= 1'b0;
        else if(clk_count == FULLCYCLE - 1 && ps == STOP) rx_done <= 1'b1;
        else rx_done <= 1'b0;
    end

    // State Transition Logic
    always_comb begin
        ns = ps;
        case(ps)
            IDLE: begin
                if(rx_d2 == 0) ns = START;
                else ns = IDLE;
            end
            START: begin
                if(clk_count == HALFCYCLE) begin
                    if(rx_d2 == 1'b0) ns = DATA;
                    else ns = IDLE;
                end else ns = START;
            end
            DATA: begin
                if(bit_index == 7 && clk_count == FULLCYCLE - 1) ns = STOP;
                else ns = DATA;
            end
            STOP: begin
                if(clk_count == FULLCYCLE - 1) ns = IDLE;
                else ns = STOP;
            end
        endcase
    end

endmodule