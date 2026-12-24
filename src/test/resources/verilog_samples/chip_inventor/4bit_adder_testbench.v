`timescale 1ns / 1ps
module testbench();

reg a0 = 0;
reg b0 = 0;
reg cin = 0;
wire sum0;
wire sum1;
reg a1 = 0;
reg b1 = 0;
reg a2 = 0;
reg b2 = 0;
reg a3 = 0;
reg b3 = 0;
wire sum2;
wire sum3;
wire cout;



 top ai45( .a0(a0), .b0(b0), .cin(cin), .sum0(sum0), .sum1(sum1), .a1(a1), .b1(b1), .a2(a2), .b2(b2), .a3(a3), .b3(b3), .sum2(sum2), .sum3(sum3), .cout(cout));


initial begin

    $sdf_annotate("top.sdf", ai45);

  #1 // Initial delay
  // First addition: 4'b0101 + 4'b0011 = 4'b1000
  {a3,a2,a1,a0} = 4'b0101;
  {b3,b2,b1,b0} = 4'b0011;
  cin = 0;
  #10; // Wait

  // Second addition: 4'b1110 + 4'b0001 = 4'b1111
  {a3,a2,a1,a0} = 4'b1110;
  {b3,b2,b1,b0} = 4'b0001;
  cin = 0;
  #10; // Wait


  	#10 $finish;

end



initial begin

	$dumpfile("testbench.vcd");

	$dumpvars(0,testbench);

end



endmodule