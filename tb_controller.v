`timescale 1ns/1ps
module tb_controller;
    reg clk = 0, reset, enable, input_a, input_b;
    wire q;
    controller dut (.clk(clk), .reset(reset), .enable(enable),
                    .input_a(input_a), .input_b(input_b), .q(q));
    always #5 clk = ~clk;                     // 100 MHz

    reg [4:0] vec [0:15];
    integer i, pass, fail;
    reg exp;

    task tick; begin @(posedge clk); #1; end endtask

    task report(input [7:0] id, input [255:0] name, input [7:0] expv, input [7:0] obs);
        begin
            $display("TEST,V%0d,%0s,%0s,%0s,%0s", id, name,
                     expv, obs, (expv === obs) ? "PASS" : "FAIL");
        end
    endtask

    initial begin
        $dumpfile("waveform.vcd"); $dumpvars(0, tb_controller);
        pass = 0; fail = 0;
        $readmemb("vectors.mem", vec);

        // ---- Part 1: all 16 practice-data.csv rows ----
        for (i = 0; i < 16; i = i + 1) begin
            {reset, enable, input_a, input_b, exp} = vec[i];
            tick;
            if (q === exp) pass = pass + 1; else fail = fail + 1;
            $display("ROW,%0d,reset=%b enable=%b a=%b b=%b,expected=%b,observed=%b,%0s",
                     i+1, reset, enable, input_a, input_b, exp, q, (q === exp) ? "PASS" : "FAIL");
        end
        $display("SUMMARY,practice rows passed %0d/16", pass);

        // ---- Part 2: directed validation (separate fresh start below) ----
        // V1 normal case
        reset = 0; enable = 1; input_a = 1; input_b = 1; tick;
        $display("TEST,V1,Normal input (0 1 1 1),1,%b,%0s", q, (q === 1'b1) ? "PASS" : "FAIL");
        // V4 reset priority: all inputs 1 but reset=1
        reset = 1; tick;
        $display("TEST,V4,Reset priority (1 1 1 1),0,%b,%0s", q, (q === 1'b0) ? "PASS" : "FAIL");
        // V3 constraint violation: input_b driven X while others allow 1
        reset = 0; input_b = 1'bx; tick;
        $display("TEST,V3,Constraint violation (input_b = X),X,%b,%0s", q, (q === 1'bx) ? "PASS" : "FAIL");
        $finish;
    end
endmodule
