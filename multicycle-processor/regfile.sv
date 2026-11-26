module regfile(
	input logic 	    clk,
	input logic	    WE3, 	// Write Enable
	input logic [4:0]   A1, A2,	// Read Address Port 1 & 2
	input logic [4:0]   A3,		// Write Address Port 3
	input logic [31:0]  WD3,	// Write Data Input

	output logic [31:0] RD1, RD2	// Read Data Ports 1 & 2
);

	logic [31:0] rf [31:0];
	// three ported register file
	// read two ports combinationally (A1/RD1, A2/RD2)
	// write third port on rising edge of clock (A3/WD3/WE3)
	// register 0 hardwired to 0

	always_ff @(posedge clk)
		if (WE3 && (A3 != 5'b0))
			rf[A3] <= WD3;

	assign RD1 = (A1 != 0) ? rf[A1] : 0;
	assign RD2 = (A2 != 0) ? rf[A2] : 0;

endmodule