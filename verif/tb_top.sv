//-----------------------------------------------------------------------------
// Module: tb_top
// Description: Top-level testbench — instantiates DUT, interface, clock/reset,
//              binds assertions, and launches UVM
//-----------------------------------------------------------------------------
`timescale 1ns/1ps

module tb_top;

    import uvm_pkg::*;
    `include "uvm_macros.svh"
    import axi4lite_tb_pkg::*;

    // =========================================================================
    // Clock and Reset
    // =========================================================================
    logic aclk;
    logic aresetn;

    // 100 MHz clock
    initial aclk = 0;
    always #5 aclk = ~aclk;

    // Reset sequence
    initial begin
        aresetn = 1'b0;
        #50;
        aresetn = 1'b1;
    end

    // =========================================================================
    // Interface instantiation
    // =========================================================================
    axi4lite_if #(
        .ADDR_WIDTH(TB_ADDR_WIDTH),
        .DATA_WIDTH(TB_DATA_WIDTH)
    ) vif (
        .aclk(aclk),
        .aresetn(aresetn)
    );

    // =========================================================================
    // DUT instantiation
    // =========================================================================
    axi4lite_slave #(
        .ADDR_WIDTH(TB_ADDR_WIDTH),
        .DATA_WIDTH(TB_DATA_WIDTH),
        .NUM_REGS(TB_NUM_REGS)
    ) dut (
        .aclk       (aclk),
        .aresetn    (aresetn),
        .s_awaddr   (vif.awaddr),
        .s_awvalid  (vif.awvalid),
        .s_awready  (vif.awready),
        .s_wdata    (vif.wdata),
        .s_wstrb    (vif.wstrb),
        .s_wvalid   (vif.wvalid),
        .s_wready   (vif.wready),
        .s_bresp    (vif.bresp),
        .s_bvalid   (vif.bvalid),
        .s_bready   (vif.bready),
        .s_araddr   (vif.araddr),
        .s_arvalid  (vif.arvalid),
        .s_arready  (vif.arready),
        .s_rdata    (vif.rdata),
        .s_rresp    (vif.rresp),
        .s_rvalid   (vif.rvalid),
        .s_rready   (vif.rready)
    );

    // =========================================================================
    // Bind SVA assertions to DUT
    // =========================================================================
    bind axi4lite_slave axi4lite_assertions #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .DATA_WIDTH(DATA_WIDTH)
    ) sva_bind (
        .aclk    (aclk),
        .aresetn (aresetn),
        .awaddr  (s_awaddr),
        .awvalid (s_awvalid),
        .awready (s_awready),
        .wdata   (s_wdata),
        .wstrb   (s_wstrb),
        .wvalid  (s_wvalid),
        .wready  (s_wready),
        .bresp   (s_bresp),
        .bvalid  (s_bvalid),
        .bready  (s_bready),
        .araddr  (s_araddr),
        .arvalid (s_arvalid),
        .arready (s_arready),
        .rdata   (s_rdata),
        .rresp   (s_rresp),
        .rvalid  (s_rvalid),
        .rready  (s_rready)
    );

    // =========================================================================
    // UVM Configuration and Launch
    // =========================================================================
    initial begin
        uvm_config_db#(virtual axi4lite_if)::set(null, "*", "vif", vif);
        run_test();
    end

    // =========================================================================
    // Timeout watchdog
    // =========================================================================
    initial begin
        #1000000;  // 1ms timeout
        `uvm_fatal("TIMEOUT", "Simulation timed out after 1ms")
    end

    // =========================================================================
    // Waveform dump (optional — comment out for faster runs)
    // =========================================================================
    initial begin
        $dumpfile("axi4lite_waves.vcd");
        $dumpvars(0, tb_top);
    end

endmodule : tb_top
