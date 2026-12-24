module testbench();

// reg clk;
// reg clk_1, clk_2;
// reg clk = 0;
// reg clk_1 = 0, clk_2 = 1;
// reg [3:0] count;
// reg [3:0] count_1, count_2;
// reg [3:0] count = 1;
// reg [3:0] count_1 = 1, count_2 = 2;

reg clk = 0;
reg rst = 1;
wire [3:0] count;

always
 #1 clk = ~clk;

 top ai45( .clk(clk), .rst(rst), .count(count));


initial begin

	#1000 $finish;

end



initial begin

	$dumpfile("testbench.vcd");

	$dumpvars(0, testbench);

end

endmodule

