module memory(
	input  logic        clk,
	input  logic [31:0] Adr,
	input  logic        MemWrite,
	input  logic [31:0] WriteData,

	output logic [31:0] ReadData
);

	// Declare a 256-word (1024-byte) memory array
    	logic [31:0] RAM [0:255];

    	
    	always_ff @(posedge clk) begin
        	if (MemWrite) begin
            		RAM[Adr[31:2]] <= WriteData;
        	end
    	end

    	// Losing the bottom 2 bits turns it into bytes
    	assign ReadData = RAM[Adr[31:2]];

endmodule