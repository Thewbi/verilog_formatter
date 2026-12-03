module FullAdder (A, B, Cin, Sum, Cout);

//input  A, B, Cin;
output Sum, Cout;
wire Carry_1, Carry_2, Sum_1;
//
//assign Sum_1 = A ^ B;
//assign Carry_1 = A & B;
//
//assign Sum = Cin ^ Sum_1;
//assign Carry_2 = Cin & Sum_1;

or (Cout, Carry_1, Carry_2, Carry_3, Carry_4);

endmodule