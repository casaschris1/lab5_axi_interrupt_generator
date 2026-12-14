`timescale 1ns / 1ps

module tb_interrupt_generator;

    reg sys_clk;
    reg sys_rst;
    reg int_en;
    reg int_clr;
    reg sig_in;
    wire int_out;

    interrupt_generator dut (
        .sys_clk(sys_clk),
        .sys_rst(sys_rst),
        .int_en(int_en),
        .int_clr(int_clr),
        .sig_in(sig_in),
        .int_out(int_out)
    );

    // 50 MHz clock
    initial sys_clk = 0;
    always #10 sys_clk = ~sys_clk;

    initial
    begin
        sys_rst = 1;
        int_en = 0;
        int_clr = 0;
        sig_in = 0;

        // Test 1: Reset for 5 clock cycles
        #100;
        sys_rst = 0;

        // Test 2: Interrupt enabled
        #20;
        int_en = 1;
        sig_in = 1;

        #100;
        sig_in = 0;

        // Test 3: Interrupt remains high
        #100;
        int_clr = 1;

        #20;
        int_clr = 0;

        // Test 4: Interrupt disabled
        #20;
        int_en = 0;
        sig_in = 1;

        #100;
        sig_in = 0;

        // Test 5: Clear while input remains high
        #20;
        int_en = 1;
        sig_in = 1;

        #40;
        int_clr = 1;

        #20;
        int_clr = 0;

        #40;
        sig_in = 0;

        #100;
        $finish;
    end

endmodule