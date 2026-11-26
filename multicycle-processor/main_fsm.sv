module main_fsm(
	input  logic	   clk,
	input  logic 	   reset,
	input  logic [6:0] op,

	output logic 	   Branch,
	output logic 	   PCUpdate,
	output logic 	   RegWrite,
	output logic 	   MemWrite,
	output logic 	   IRWrite,
	output logic 	   AdrSrc,
	output logic [1:0] ResultSrc,
	output logic [1:0] ALUSrcA,
	output logic [1:0] ALUSrcB,
	output logic [1:0] ALUOp
);

	typedef enum logic [3:0]{
		FETCH,
		DECODE,
		MEMADR,
		MEMREAD,
		MEMWB,
		MEMWRITE,
		EXECUTER,
		ALUWB,
		EXECUTEI,
		JAL,
		BEQ
	} statetype;

	statetype current_state, next_state;


	always_ff @(posedge clk or posedge reset)
		if (reset)
			current_state <= FETCH;
		else
			current_state <= next_state;

	
	always_comb begin
		ALUSrcA = 2'b00;
		ALUSrcB = 2'b00;
		ALUOp = 2'b00;
		ResultSrc = 2'b00;
		AdrSrc = 0;
		IRWrite = 0;
		PCUpdate = 0;
		Branch = 0;
		RegWrite = 0;
		MemWrite = 0;

		case(current_state)
			FETCH: begin
			next_state = DECODE;
			ALUSrcA = 2'b00;
			ALUSrcB = 2'b00;
			ALUOp = 2'b00;
			ResultSrc = 2'b10;
			AdrSrc = 0;
			IRWrite = 1;
			PCUpdate = 1;
			end
			
			DECODE: begin
				case(op)
					7'b0000011: next_state = MEMADR; // lw
					7'b0100011: next_state = MEMADR; // sw
					7'b0110011: next_state = EXECUTER; // R-type instruction
					7'b0010011: next_state = EXECUTEI; // I-type ALU instruction
					7'b1101111: next_state = JAL;
					7'b1100011: next_state = BEQ;
					default: next_state = current_state;
				endcase

			ALUSrcA = 2'b01;
			ALUSrcB = 2'b01;
			ALUOp = 2'b00;
			end

			MEMADR: begin
				case(op)
					7'b0000011: next_state = MEMREAD; // lw
					7'b0100011: next_state = MEMWRITE; // sw
					default: next_state = current_state;
				endcase
			ALUSrcA = 2'b10;
			ALUSrcB = 2'b01;
			ALUOp = 2'b00;
			end

			MEMREAD: begin
			next_state = MEMWB;
			ResultSrc = 2'b00;
			AdrSrc = 1;
			end

			MEMWB: begin
			next_state = FETCH;
			ResultSrc = 2'b01;
			RegWrite = 1;
			end

			MEMWRITE: begin
			next_state = FETCH;
			ResultSrc = 2'b00;
			AdrSrc = 1;
			MemWrite = 1;
			end
			
			EXECUTER: begin
			next_state = ALUWB;
			ALUSrcA = 2'b10;
			ALUSrcB = 2'b00;
			ALUOp = 2'b10;
			end

			ALUWB: begin
			next_state = FETCH;
			ResultSrc = 2'b00;
			RegWrite = 1;
			end

			EXECUTEI: begin
			next_state = ALUWB;
			ALUSrcA = 2'b10;
			ALUSrcB = 2'b01;
			ALUOp = 2'b10;
			end
			
			JAL: begin
			next_state = ALUWB;
			ALUSrcA = 2'b01;
			ALUSrcB = 2'b10;
			ALUOp = 2'b00;
			ResultSrc = 2'b00;
			PCUpdate = 1;
			end

			BEQ: begin
			next_state = FETCH;
			ALUSrcA = 2'b10;
			ALUSrcB = 2'b00;
			ALUOp = 2'b01;
			ResultSrc = 2'b00;
			Branch = 1;
			end

			default: next_state = FETCH;

		endcase
	end
endmodule