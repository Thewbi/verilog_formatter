module testbench();

reg [1:0] requests;
wire [1:0] grants;



 top ai45( .requests(requests), .grants(grants));


initial begin

  #10

  requests <= 2'b00;
  #10
  if (grants === 2'b00)
    $display("    Test 1      | PASS  ");
  else
    $display("    Test 1      | FAIL  ");

  requests <= 2'b01;
  #10
  if (grants === 2'b01)
    $display("    Test 2      | PASS  ");
  else
    $display("    Test 2      | FAIL  ");

  requests <= 2'b10;
  #10
  if (grants === 2'b10)
    $display("    Test 3      | PASS  ");
  else
    $display("    Test 3      | FAIL  ");


  requests <= 2'b11;
  #10
  if (grants === 2'b10)
    $display("    Test 4      | PASS  ");
  else
    $display("    Test 4      | FAIL  ");


    #10 $finish;

end



initial begin

	$dumpfile("testbench.vcd");

	$dumpvars(0,testbench);

end



endmodule

