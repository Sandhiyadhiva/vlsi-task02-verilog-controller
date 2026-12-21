`timescale 1ns/1ps
module tb_powerup;
    reg clk = 0, reset = 0, enable = 0, input_a = 0, input_b = 0;
    wire q;
    controller dut (.clk(clk), .reset(reset), .enable(enable), .input_a(input_a), .input_b(input_b), .q(q));
    initial begin
        #1;
        $display("TEST,V2,Missing reset at power-up (before first edge),X,%b,%0s", q, (q === 1'bx) ? "PASS" : "FAIL");
        reset = 1; #5 clk = 1; #1;
        $display("TEST,V2b,After one reset edge,0,%b,%0s", q, (q === 1'b0) ? "PASS" : "FAIL");
        $finish;
    end
endmodule
