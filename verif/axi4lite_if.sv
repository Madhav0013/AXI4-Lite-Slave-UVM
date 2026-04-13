//-----------------------------------------------------------------------------
// Interface: axi4lite_if
// Description: AXI4-Lite interface connecting testbench to DUT
//-----------------------------------------------------------------------------
interface axi4lite_if #(
    parameter int ADDR_WIDTH = 8,
    parameter int DATA_WIDTH = 32
)(
    input logic aclk,
    input logic aresetn
);

    // Write Address Channel
    logic [ADDR_WIDTH-1:0]      awaddr;
    logic                       awvalid;
    logic                       awready;

    // Write Data Channel
    logic [DATA_WIDTH-1:0]      wdata;
    logic [(DATA_WIDTH/8)-1:0]  wstrb;
    logic                       wvalid;
    logic                       wready;

    // Write Response Channel
    logic [1:0]                 bresp;
    logic                       bvalid;
    logic                       bready;

    // Read Address Channel
    logic [ADDR_WIDTH-1:0]      araddr;
    logic                       arvalid;
    logic                       arready;

    // Read Data Channel
    logic [DATA_WIDTH-1:0]      rdata;
    logic [1:0]                 rresp;
    logic                       rvalid;
    logic                       rready;

    //-------------------------------------------------------------------------
    // Modport for driver (master perspective)
    //-------------------------------------------------------------------------
    modport master (
        output awaddr, awvalid, wdata, wstrb, wvalid, bready,
               araddr, arvalid, rready,
        input  awready, wready, bresp, bvalid,
               arready, rdata, rresp, rvalid,
               aclk, aresetn
    );

    //-------------------------------------------------------------------------
    // Modport for monitor (passive, all inputs)
    //-------------------------------------------------------------------------
    modport monitor (
        input  awaddr, awvalid, awready,
               wdata, wstrb, wvalid, wready,
               bresp, bvalid, bready,
               araddr, arvalid, arready,
               rdata, rresp, rvalid, rready,
               aclk, aresetn
    );

endinterface : axi4lite_if
