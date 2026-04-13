//-----------------------------------------------------------------------------
// Module: axi4lite_slave
// Description: Parameterized AXI4-Lite slave with internal register file.
//              Supports byte-lane masking (WSTRB) and returns SLVERR
//              for out-of-range addresses.
//-----------------------------------------------------------------------------
module axi4lite_slave
    import axi4lite_slave_pkg::*;
#(
    parameter int ADDR_WIDTH = 8,
    parameter int DATA_WIDTH = 32,
    parameter int NUM_REGS   = 8
)(
    // Global signals
    input  logic                      aclk,
    input  logic                      aresetn,

    // Write Address Channel
    input  logic [ADDR_WIDTH-1:0]     s_awaddr,
    input  logic                      s_awvalid,
    output logic                      s_awready,

    // Write Data Channel
    input  logic [DATA_WIDTH-1:0]     s_wdata,
    input  logic [(DATA_WIDTH/8)-1:0] s_wstrb,
    input  logic                      s_wvalid,
    output logic                      s_wready,

    // Write Response Channel
    output logic [1:0]                s_bresp,
    output logic                      s_bvalid,
    input  logic                      s_bready,

    // Read Address Channel
    input  logic [ADDR_WIDTH-1:0]     s_araddr,
    input  logic                      s_arvalid,
    output logic                      s_arready,

    // Read Data Channel
    output logic [DATA_WIDTH-1:0]     s_rdata,
    output logic [1:0]                s_rresp,
    output logic                      s_rvalid,
    input  logic                      s_rready
);

    // =========================================================================
    // Local Parameters
    // =========================================================================
    localparam int BYTE_NUM      = DATA_WIDTH / 8;
    localparam int ADDR_LSB      = $clog2(BYTE_NUM);  // 2 for 32-bit data
    localparam int REG_ADDR_BITS = $clog2(NUM_REGS);

    // =========================================================================
    // Write FSM States
    // =========================================================================
    typedef enum logic [1:0] {
        W_IDLE  = 2'b00,
        W_ADDR  = 2'b01,   // AW received, waiting for W
        W_DATA  = 2'b10,   // W received, waiting for AW
        W_RESP  = 2'b11    // Both received, sending B response
    } w_state_t;

    // =========================================================================
    // Read FSM States
    // =========================================================================
    typedef enum logic [0:0] {
        R_IDLE = 1'b0,
        R_RESP = 1'b1      // AR received, sending R response
    } r_state_t;

    // =========================================================================
    // Internal Signals
    // =========================================================================
    w_state_t                     w_state, w_next;
    r_state_t                     r_state, r_next;

    logic [DATA_WIDTH-1:0]        reg_file [0:NUM_REGS-1];

    // Latched write channel signals
    logic [ADDR_WIDTH-1:0]        aw_addr_reg;
    logic [DATA_WIDTH-1:0]        w_data_reg;
    logic [(DATA_WIDTH/8)-1:0]    w_strb_reg;

    // Latched read channel signals
    logic [ADDR_WIDTH-1:0]        ar_addr_reg;

    // Address decode helpers
    logic [ADDR_WIDTH-1:0]        wr_reg_index;
    logic [ADDR_WIDTH-1:0]        rd_reg_index;
    logic                         wr_addr_valid;
    logic                         rd_addr_valid;

    // =========================================================================
    // Address Decode
    // =========================================================================
    assign wr_reg_index = aw_addr_reg[ADDR_WIDTH-1:ADDR_LSB];
    assign rd_reg_index = ar_addr_reg[ADDR_WIDTH-1:ADDR_LSB];
    assign wr_addr_valid = (wr_reg_index < NUM_REGS);
    assign rd_addr_valid = (rd_reg_index < NUM_REGS);

    // =========================================================================
    // Write FSM — State Register
    // =========================================================================
    always_ff @(posedge aclk) begin
        if (!aresetn)
            w_state <= W_IDLE;
        else
            w_state <= w_next;
    end

    // =========================================================================
    // Write FSM — Next State Logic
    // =========================================================================
    always_comb begin
        w_next = w_state;

        case (w_state)
            W_IDLE: begin
                if (s_awvalid && s_wvalid)
                    w_next = W_RESP;   // Both arrive same cycle
                else if (s_awvalid)
                    w_next = W_ADDR;   // AW arrives first
                else if (s_wvalid)
                    w_next = W_DATA;   // W arrives first
            end

            W_ADDR: begin  // Have AW, waiting for W
                if (s_wvalid)
                    w_next = W_RESP;
            end

            W_DATA: begin  // Have W, waiting for AW
                if (s_awvalid)
                    w_next = W_RESP;
            end

            W_RESP: begin  // Sending B, wait for BREADY
                if (s_bready)
                    w_next = W_IDLE;
            end
        endcase
    end

    // =========================================================================
    // Write FSM — Output Logic & Register File Write
    // =========================================================================
    always_ff @(posedge aclk) begin
        if (!aresetn) begin
            s_awready  <= 1'b0;
            s_wready   <= 1'b0;
            s_bvalid   <= 1'b0;
            s_bresp    <= 2'b00;
            aw_addr_reg <= '0;
            w_data_reg  <= '0;
            w_strb_reg  <= '0;

            // Clear all registers
            for (int i = 0; i < NUM_REGS; i++) begin
                reg_file[i] <= '0;
            end

        end else begin
            // Default: deassert readies (pulsed for one cycle)
            s_awready <= 1'b0;
            s_wready  <= 1'b0;

            case (w_state)
                W_IDLE: begin
                    s_bvalid <= 1'b0;
                    if (s_awvalid && s_wvalid) begin
                        // Accept both simultaneously
                        s_awready   <= 1'b1;
                        s_wready    <= 1'b1;
                        aw_addr_reg <= s_awaddr;
                        w_data_reg  <= s_wdata;
                        w_strb_reg  <= s_wstrb;
                    end else if (s_awvalid) begin
                        // Accept AW only
                        s_awready   <= 1'b1;
                        aw_addr_reg <= s_awaddr;
                    end else if (s_wvalid) begin
                        // Accept W only
                        s_wready   <= 1'b1;
                        w_data_reg <= s_wdata;
                        w_strb_reg <= s_wstrb;
                    end
                end

                W_ADDR: begin  // Already have AW, wait for W
                    if (s_wvalid) begin
                        s_wready   <= 1'b1;
                        w_data_reg <= s_wdata;
                        w_strb_reg <= s_wstrb;
                    end
                end

                W_DATA: begin  // Already have W, wait for AW
                    if (s_awvalid) begin
                        s_awready   <= 1'b1;
                        aw_addr_reg <= s_awaddr;
                    end
                end

                W_RESP: begin
                    // Perform the register write and assert BVALID
                    if (!s_bvalid) begin
                        if (wr_addr_valid) begin
                            // Write with byte-lane masking
                            for (int i = 0; i < BYTE_NUM; i++) begin
                                if (w_strb_reg[i]) begin
                                    reg_file[wr_reg_index[REG_ADDR_BITS-1:0]][i*8 +: 8] <= w_data_reg[i*8 +: 8];
                                end
                            end
                            s_bresp <= AXI_RESP_OKAY;
                        end else begin
                            s_bresp <= AXI_RESP_SLVERR;
                        end
                        s_bvalid <= 1'b1;
                    end

                    // Wait for master to accept response
                    if (s_bvalid && s_bready) begin
                        s_bvalid <= 1'b0;
                    end
                end
            endcase
        end
    end

    // =========================================================================
    // Read FSM — State Register
    // =========================================================================
    always_ff @(posedge aclk) begin
        if (!aresetn)
            r_state <= R_IDLE;
        else
            r_state <= r_next;
    end

    // =========================================================================
    // Read FSM — Next State Logic
    // =========================================================================
    always_comb begin
        r_next = r_state;

        case (r_state)
            R_IDLE: begin
                if (s_arvalid)
                    r_next = R_RESP;
            end

            R_RESP: begin
                if (s_rvalid && s_rready)
                    r_next = R_IDLE;
            end
        endcase
    end

    // =========================================================================
    // Read FSM — Output Logic
    // =========================================================================
    always_ff @(posedge aclk) begin
        if (!aresetn) begin
            s_arready  <= 1'b0;
            s_rvalid   <= 1'b0;
            s_rdata    <= '0;
            s_rresp    <= 2'b00;
            ar_addr_reg <= '0;
        end else begin
            s_arready <= 1'b0;

            case (r_state)
                R_IDLE: begin
                    s_rvalid <= 1'b0;
                    if (s_arvalid) begin
                        s_arready   <= 1'b1;
                        ar_addr_reg <= s_araddr;
                    end
                end

                R_RESP: begin
                    if (!s_rvalid) begin
                        if (rd_addr_valid) begin
                            s_rdata <= reg_file[rd_reg_index[REG_ADDR_BITS-1:0]];
                            s_rresp <= AXI_RESP_OKAY;
                        end else begin
                            s_rdata <= '0;
                            s_rresp <= AXI_RESP_SLVERR;
                        end
                        s_rvalid <= 1'b1;
                    end

                    if (s_rvalid && s_rready) begin
                        s_rvalid <= 1'b0;
                    end
                end
            endcase
        end
    end

endmodule : axi4lite_slave
