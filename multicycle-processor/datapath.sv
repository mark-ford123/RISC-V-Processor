module datapath(
    input  logic        clk,
    input  logic        reset,
    input  logic        PCUpdate,
    input  logic        AdrSrc,
    input  logic        MemWrite,
    input  logic        IRWrite,
    input  logic        RegWrite,
    input  logic [1:0]  ResultSrc,
    input  logic [1:0]  ALUSrcA,
    input  logic [1:0]  ALUSrcB,
    input  logic [1:0]  ALUOp,
    input  logic [2:0]  ALUControl,
    input  logic [31:0] ReadData,
    input  logic [1:0]  ImmSrc,

    output logic [31:0] Adr,
    output logic [31:0] WriteData,
    output logic [6:0]  op,
    output logic [2:0]  funct3,
    output logic        zero
);

	logic [31:0] PC, PCNext, ALUOut, Result, ALUResult, Data, Instr, A, B, OldPC, ImmExt, RD1, RD2, SrcA, SrcB;

	// PC Address Flip-Flop
	always_ff @(posedge clk)
		if(PCUpdate)
			PC <= PCNext;
	
	assign PCNext = Result;

	// Address Source MUX
	always_comb begin
		case(AdrSrc)
			0: Adr = PC;
			1: Adr = ALUOut;
		endcase
	end

	// ALU Result MUX
	always_comb begin
		case(ResultSrc)
			2'b00: Result = ALUOut;
			2'b01: Result = Data;
			2'b10: Result = ALUResult;
			default: Result = PC;
		endcase
	end

	// ALUOut Flip-Flop
	always_ff @(posedge clk)
		ALUOut <= ALUResult;

	// Data Flip-Flop
	always_ff @(posedge clk)
		Data <= ReadData;

	// ALUSrcB MUX
	always_comb begin
		case(ALUSrcB)
			2'b00: SrcB = B;
			2'b01: SrcB = ImmExt;
			2'b10: SrcB = 32'd4;
			default: SrcB = 32'd0;
		endcase
	end

	assign WriteData = B;

	// ALUSrcA MUX
	always_comb begin
		case(ALUSrcA)
			2'b00: SrcA = PC;
			2'b01: SrcA = OldPC;
			2'b10: SrcA = A;
			default: SrcA = 32'd0;
		endcase
	end

	// A/B Register
	always_ff @(posedge clk) begin
		A <= RD1;
		B <= RD2;
	end

	// Memory Register
	always_ff @(posedge clk)
		if(IRWrite) begin
			Instr <= ReadData;
			OldPC <= PC;
		end

	alu ALU(
		.SrcA(SrcA),
		.SrcB(SrcB),
		.AluControl(ALUControl),
		.AluResult(ALUResult),
		.zero(zero)
	);

	logic [4:0] Rs1, Rs2, Rd;

	assign Rs1 = Instr[19:15];
	assign Rs2 = Instr[24:20];
	assign Rd  = Instr[11:7];

	regfile rf(
		.clk(clk),
		.WE3(RegWrite),
		.A1(Rs1),
		.A2(Rs2),
		.A3(Rd),
		.WD3(Result),
		.RD1(RD1),
		.RD2(RD2)
	);

	imm_ext ie(
		.Instr(Instr),
		.ImmSrc(ImmSrc),
		.ImmExt(ImmExt)
	);

endmodule