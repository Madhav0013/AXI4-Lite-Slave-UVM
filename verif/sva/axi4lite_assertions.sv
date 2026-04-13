//-----------------------------------------------------------------------------
// Module: axi4lite_assertions
// Description: SVA protocol checks for AXI4-Lite compliance.
//              Bound to DUT via bind statement in tb_top.
//-----------------------------------------------------------------------------
module axi4lite_assertions #(
    parameter int ADDR_WIDTH = 8,
    parameter int DATA_WIDTH = 32
)(
    input logic                      aclk,
    input logic                      aresetn,
    // AW
    input logic [ADDR_WIDTH-1:0]     awaddr,
    input logic                      awvalid,
    input logic                      awready,
    // W
    input logic [DATA_WIDTH-1:0]     wdata,
    input logic [(DATA_WIDTH/8)-1:0] wstrb,
    input logic                      wvalid,
    input logic                      wready,
    // B
    input logic [1:0]                bresp,
    input logic                      bvalid,
    input logic                      bready,
    // AR
    input logic [ADDR_WIDTH-1:0]     araddr,
    input logic                      arvalid,
    input logic                      arready,
    // R
    input logic [DATA_WIDTH-1:0]     rdata,
    input logic [1:0]                rresp,
    input logic                      rvalid,
    input logic                      rready
);

    // =========================================================================
    // A1-A5: VALID must remain asserted until READY (AXI protocol rule)
    // =========================================================================
    property p_valid_stable(valid, ready);
        @(posedge aclk) disable iff (!aresetn)
        (valid && !ready) |=> valid;
    endproperty

    A1_AWVALID_STABLE: assert property (p_valid_stable(awvalid, awready))
        else $error("[SVA A1] AWVALID deasserted before AWREADY");

    A2_WVALID_STABLE: assert property (p_valid_stable(wvalid, wready))
        else $error("[SVA A2] WVALID deasserted before WREADY");

    A3_ARVALID_STABLE: assert property (p_valid_stable(arvalid, arready))
        else $error("[SVA A3] ARVALID deasserted before ARREADY");

    A4_BVALID_STABLE: assert property (p_valid_stable(bvalid, bready))
        else $error("[SVA A4] BVALID deasserted before BREADY");

    A5_RVALID_STABLE: assert property (p_valid_stable(rvalid, rready))
        else $error("[SVA A5] RVALID deasserted before RREADY");

    // =========================================================================
    // A6-A8: Data/address must remain stable while VALID && !READY
    // =========================================================================
    property p_data_stable(valid, ready, data);
        @(posedge aclk) disable iff (!aresetn)
        (valid && !ready) |=> $stable(data);
    endproperty

    A6_AWADDR_STABLE: assert property (p_data_stable(awvalid, awready, awaddr))
        else $error("[SVA A6] AWADDR changed while waiting for AWREADY");

    A7_WDATA_STABLE: assert property (p_data_stable(wvalid, wready, wdata))
        else $error("[SVA A7] WDATA changed while waiting for WREADY");

    A7B_WSTRB_STABLE: assert property (p_data_stable(wvalid, wready, wstrb))
        else $error("[SVA A7b] WSTRB changed while waiting for WREADY");

    A8_ARADDR_STABLE: assert property (p_data_stable(arvalid, arready, araddr))
        else $error("[SVA A8] ARADDR changed while waiting for ARREADY");

    // =========================================================================
    // A9: No unknown (X/Z) on control signals when valid is asserted
    // =========================================================================
    A9A_NO_X_AWADDR: assert property (
        @(posedge aclk) disable iff (!aresetn)
        awvalid |-> !$isunknown(awaddr)
    ) else $error("[SVA A9a] X/Z detected on AWADDR while AWVALID");

    A9B_NO_X_WDATA: assert property (
        @(posedge aclk) disable iff (!aresetn)
        wvalid |-> !$isunknown(wdata)
    ) else $error("[SVA A9b] X/Z detected on WDATA while WVALID");

    A9C_NO_X_ARADDR: assert property (
        @(posedge aclk) disable iff (!aresetn)
        arvalid |-> !$isunknown(araddr)
    ) else $error("[SVA A9c] X/Z detected on ARADDR while ARVALID");

    A9D_NO_X_BRESP: assert property (
        @(posedge aclk) disable iff (!aresetn)
        bvalid |-> !$isunknown(bresp)
    ) else $error("[SVA A9d] X/Z detected on BRESP while BVALID");

    A9E_NO_X_RDATA: assert property (
        @(posedge aclk) disable iff (!aresetn)
        rvalid |-> !$isunknown(rdata)
    ) else $error("[SVA A9e] X/Z detected on RDATA while RVALID");

    // =========================================================================
    // A10: BRESP and RRESP can only be OKAY or SLVERR (no EXOKAY/DECERR)
    // =========================================================================
    A10_BRESP_VALID: assert property (
        @(posedge aclk) disable iff (!aresetn)
        bvalid |-> (bresp == 2'b00 || bresp == 2'b10)
    ) else $error("[SVA A10] Invalid BRESP value: %02b", bresp);

    A11_RRESP_VALID: assert property (
        @(posedge aclk) disable iff (!aresetn)
        rvalid |-> (rresp == 2'b00 || rresp == 2'b10)
    ) else $error("[SVA A11] Invalid RRESP value: %02b", rresp);

    // =========================================================================
    // Cover properties — verify reachability of key scenarios
    // =========================================================================
    C1_WRITE_OKAY:   cover property (@(posedge aclk) bvalid && bready && bresp == 2'b00);
    C2_WRITE_SLVERR: cover property (@(posedge aclk) bvalid && bready && bresp == 2'b10);
    C3_READ_OKAY:    cover property (@(posedge aclk) rvalid && rready && rresp == 2'b00);
    C4_READ_SLVERR:  cover property (@(posedge aclk) rvalid && rready && rresp == 2'b10);
    C5_SIMUL_AW_W:   cover property (@(posedge aclk) awvalid && wvalid && awready && wready);

endmodule : axi4lite_assertions
