initial begin
    #2 rst = 1;
    #4 start_read = 1;
    ARADDR_user = 32'h0000_0004;
    #25 ARADDR_user = 32'h0000_0008;
    #1000 $finish;
end