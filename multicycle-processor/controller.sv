module controller(
	input  logic       clk,
	input  logic       reset,
	input  logic [6:0] op,
	input  logic [2:0] funct3,
	input  logic       funct7,
	input  logic       zero,

	output logic       PCWrite,
	output logic       AdrSrc,
	output logic       RegWrite,
	output logic       MemWrite,
	output logic       IRWrite,
	output logic [1:0] ResultSrc,
	output logic [2:0] ALUControl,
	output logic [1:0] ALUSrcA,
	output logic [1:0] ALUSrcB,
	output logic [1:0] ImmSrc
);

	logic Branch, PCUpdate;
	logic [1:0] ALUOp;

	main_fsm fsm(
		.clk(clk),
		.reset(reset),
		.op(op),
		.PCUpdate(PCUpdate),
		.RegWrite(RegWrite),
		.MemWrite(MemWrite),
		.IRWrite(IRWrite),
		.AdrSrc(AdrSrc),
		.ResultSrc(ResultSrc),
		.ALUSrcA(ALUSrcA),
		.ALUSrcB(ALUSrcB),
		.ALUOp(ALUOp)
	);


	assign PCWrite = PCUpdate | (Branch & zero);


	alu_decoder ad(
		.op(op),
		.funct3(funct3),
		.funct7(funct7),
		.ALUOp(ALUOp),
		.ALUControl(ALUControl)
	);

endmodule