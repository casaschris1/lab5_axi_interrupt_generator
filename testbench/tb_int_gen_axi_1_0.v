`timescale 1ns / 1ps

module tb_int_gen_axi_v1_0;

    reg clk = 0;
    reg resetn = 0;

    reg [5:0] awaddr = 0;
    reg [2:0] awprot = 0;
    reg awvalid = 0;
    wire awready;

    reg [31:0] wdata = 0;
    reg [3:0] wstrb = 4'hF;
    reg wvalid = 0;
    wire wready;

    wire [1:0] bresp;
    wire bvalid;
    reg bready = 0;

    reg [5:0] araddr = 0;
    reg [2:0] arprot = 0;
    reg arvalid = 0;
    wire arready;

    wire [31:0] rdata;
    wire [1:0] rresp;
    wire rvalid;
    reg rready = 0;

    wire int_out;

    integer errors = 0;

    // 50 MHz clock
    always #10 clk = ~clk;

    // Device under test
    int_gen_axi_v1_0 dut (
        .int_out(int_out),

        .s00_axi_aclk(clk),
        .s00_axi_aresetn(resetn),

        .s00_axi_awaddr(awaddr),
        .s00_axi_awprot(awprot),
        .s00_axi_awvalid(awvalid),
        .s00_axi_awready(awready),

        .s00_axi_wdata(wdata),
        .s00_axi_wstrb(wstrb),
        .s00_axi_wvalid(wvalid),
        .s00_axi_wready(wready),

        .s00_axi_bresp(bresp),
        .s00_axi_bvalid(bvalid),
        .s00_axi_bready(bready),

        .s00_axi_araddr(araddr),
        .s00_axi_arprot(arprot),
        .s00_axi_arvalid(arvalid),
        .s00_axi_arready(arready),

        .s00_axi_rdata(rdata),
        .s00_axi_rresp(rresp),
        .s00_axi_rvalid(rvalid),
        .s00_axi_rready(rready)
    );

    // AXI write task
    task axi_write;
        input [5:0] addr;
        input [31:0] data;

        begin
            @(negedge clk);

            awaddr = addr;
            wdata = data;
            awvalid = 1;
            wvalid = 1;
            bready = 1;

            fork
                begin
                    @(posedge clk);
                    while (!awready)
                        @(posedge clk);

                    @(negedge clk);
                    awvalid = 0;
                end

                begin
                    @(posedge clk);
                    while (!wready)
                        @(posedge clk);

                    @(negedge clk);
                    wvalid = 0;
                end
            join

            @(posedge clk);
            while (!bvalid)
                @(posedge clk);

            if (bresp != 2'b00)
                errors = errors + 1;

            @(negedge clk);
            bready = 0;

            $display("WRITE: Address=%h Data=%h",
                     addr, data);
        end
    endtask

    // AXI read and compare task
    task axi_read;
        input [5:0] addr;
        input [31:0] expected;

        begin
            @(negedge clk);

            araddr = addr;
            arvalid = 1;
            rready = 1;

            @(posedge clk);
            while (!arready)
                @(posedge clk);

            @(negedge clk);
            arvalid = 0;

            @(posedge clk);
            while (!rvalid)
                @(posedge clk);

            $display("READ: Address=%h Data=%h Expected=%h",
                     addr, rdata, expected);

            if ((rdata !== expected) ||
                (rresp !== 2'b00))
            begin
                errors = errors + 1;
                $display("ERROR: Read test failed");
            end

            @(negedge clk);
            rready = 0;
        end
    endtask

    // Test sequence
    initial
    begin
        resetn = 0;
        #100;
        resetn = 1;
        #100;

        // Test 1: FPGA revision
        axi_read(6'h00, 32'h52000004);

        // Test 2: Initial interrupt status
        axi_read(6'h04, 32'h0);
        axi_read(6'h0C, 32'h0);

        // Test 3: Enable interrupts
        axi_write(6'h04, 32'h1);
        axi_read(6'h04, 32'h1);

        // Test 4: Generate interrupt
        axi_write(6'h10, 32'h1);
        #100;
        axi_read(6'h0C, 32'h1);

        // Test 5: Clear interrupt
        axi_write(6'h08, 32'h1);
        #100;
        axi_read(6'h0C, 32'h0);

        // Test 6: Disable interrupts
        axi_write(6'h04, 32'h0);
        axi_read(6'h04, 32'h0);

        // Test 7: Generate while disabled
        axi_write(6'h10, 32'h1);
        #100;
        axi_read(6'h0C, 32'h0);

        // Test 8: Enable and generate again
        axi_write(6'h04, 32'h1);
        axi_write(6'h10, 32'h1);
        #100;
        axi_read(6'h0C, 32'h1);

        // Test 9: Software reset
        axi_write(6'h14, 32'h1);
        #100;
        axi_read(6'h0C, 32'h0);

        if (errors == 0)
            $display("ALL AXI TESTS PASSED");
        else
            $display("TEST FAILED: %0d errors", errors);

        #100;
        $finish;
    end

    // Simulation timeout
    initial
    begin
        #20000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule
