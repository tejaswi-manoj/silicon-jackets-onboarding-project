module controller import calculator_pkg::*;(
  	input  logic              clk_i,
    input  logic              rst_i,
  
  	// Memory Access
    input  logic [ADDR_W-1:0] read_start_addr,
    input  logic [ADDR_W-1:0] read_end_addr,
    input  logic [ADDR_W-1:0] write_start_addr,
    input  logic [ADDR_W-1:0] write_end_addr,
  
  	// Control
    output logic write,
    output logic [ADDR_W-1:0] w_addr,
    output logic [MEM_WORD_SIZE-1:0] w_data,

    output logic read,
    output logic [ADDR_W-1:0] r_addr,
    input  logic [MEM_WORD_SIZE-1:0] r_data,

  	// Buffer Control (1 = upper, 0, = lower)
    output logic              buffer_control,
  
  	// These go into adder
  	output logic [DATA_W-1:0]       op_a,
    output logic [DATA_W-1:0]       op_b,
    input  logic [MEM_WORD_SIZE-1:0]       buff_result
  
); 
	//TODO: Write your controller state machine as you see fit. 
	//HINT: See "6.2 Two Always BLock FSM coding style" from refmaterials/1_fsm_in_systemVerilog.pdf
	// This serves as a good starting point, but you might find it more intuitive to add more than two always blocks.

  	state_t state, next;

    // Internal pointers 
    logic [ADDR_W-1:0] read_ptr, write_ptr;

    always_ff @(posedge clk_i) begin
        if (rst_i) begin
            state         <= S_IDLE;
            read_ptr      <= read_start_addr;
            write_ptr     <= write_start_addr;
            buffer_control <= 0;
        end else begin
            state <= next;

            case (state)
                S_READ: begin
                    read_ptr <= read_ptr + 1;
                end

                S_ADD: begin
                if (read_ptr < read_end_addr) begin  // More data coming
                    if (buffer_control == 0) begin
                        buffer_control <= 1;
                    end else begin
                        buffer_control <= 0;
                    end
                end

                if (read_ptr == read_end_addr && buffer_control == 0) begin
                    buffer_control <= 1; // force upper half for the last addition
                end

                end

                S_WRITE: begin
                    // after writing, increment write pointer
                    write_ptr <= write_ptr + 1;
                end

                default: begin
                end
            endcase
        end
    end

    always_comb begin
        // default assignments
        next = state;
        write = 0;
        read = 0;
        r_addr = read_ptr;
        w_addr = write_ptr;
        w_data = buff_result;
        op_a = '0;  
        op_b = '0;  

        case (state)

            S_IDLE: begin
                next=S_READ;
            end

            S_READ: begin
                read = 1; //controller asserts the read signal, transitions from IDLE
                r_addr = read_ptr;
                next = S_ADD;
            end

            S_ADD: begin
                // split  64-bit data into two 32-bit operands
                op_a = r_data[31:0];   // lower 32 bits
                op_b = r_data[63:32];  // upper 32 bits


                // determine next state based on buffer status
                if (buffer_control == 0) begin
                    // just filled lower half, need another read for upper half
                    if (read_ptr > read_end_addr) begin
                        // no more data to read, but need to write what we have
                        next = S_WRITE;
                    end else begin
                        next = S_READ;
                    end
                end else begin
                    // just filled upper half, buffer is full
                    next = S_WRITE;
                end

            end

            S_WRITE: begin

                write = 1;
                w_addr = write_ptr;
                w_data = buff_result;

                if (write_ptr>=write_end_addr || read_ptr>=read_end_addr)
                    next = S_END;
                else
                    next = S_READ;
            end

            S_END: begin
                next = S_END;
            end
        endcase
    end

endmodule
