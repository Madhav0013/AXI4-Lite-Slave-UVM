//-----------------------------------------------------------------------------
// Package: axi4lite_slave_pkg
// Description: Shared parameters and types for AXI4-Lite slave
//-----------------------------------------------------------------------------
package axi4lite_slave_pkg;

    // AXI4-Lite response encoding
    typedef enum logic [1:0] {
        AXI_RESP_OKAY   = 2'b00,
        AXI_RESP_SLVERR = 2'b10
    } axi_resp_t;

endpackage : axi4lite_slave_pkg
