module core(
    input  logic        clk,
    input  logic        reset,
    
    
    output logic        MemWrite,
    output logic [31:0] Adr,
    output logic [31:0] WriteData,
    input  logic [31:0] ReadData
);

    
    logic        PCWrite, AdrSrc, IRWrite, RegWrite, zero, funct7;
    logic [1:0]  ResultSrc, ALUSrcA, ALUSrcB, ImmSrc;
    logic [2:0]  ALUControl, funct3;
    logic [6:0]  op;


    // Instantiate the Datapath
    datapath dp(
        .clk(clk),
        .reset(reset),
        .PCWrite(PCWrite),
        .AdrSrc(AdrSrc),
        .MemWrite(MemWrite),
        .IRWrite(IRWrite),
        .RegWrite(RegWrite),
        .ResultSrc(ResultSrc),
        .ALUControl(ALUControl),
        .ALUSrcA(ALUSrcA),
        .ALUSrcB(ALUSrcB),
        .ImmSrc(ImmSrc),
        .zero(zero),
        .op(op),
        .funct3(funct3),
        .funct7(funct7),
        .Adr(Adr),
        .WriteData(WriteData),
        .ReadData(ReadData)
    );

    
    controller c(
        .clk(clk),
        .reset(reset),
        .op(op),
        .funct3(funct3),
        .funct7(funct7),
        .zero(zero),
        .PCWrite(PCWrite),
        .AdrSrc(AdrSrc),
        .RegWrite(RegWrite),
        .MemWrite(MemWrite),
        .IRWrite(IRWrite),
        .ResultSrc(ResultSrc),
        .ALUControl(ALUControl),
        .ALUSrcA(ALUSrcA),
        .ALUSrcB(ALUSrcB),
        .ImmSrc(ImmSrc)
    );

endmodule
