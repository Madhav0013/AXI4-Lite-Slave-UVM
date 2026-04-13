//-----------------------------------------------------------------------------
// Class: axi4lite_monitor
// Description: Passively observes AXI4-Lite transactions on the interface
//              and sends captured transactions to analysis ports
//-----------------------------------------------------------------------------
class axi4lite_monitor extends uvm_monitor;

    `uvm_component_utils(axi4lite_monitor)

    virtual axi4lite_if vif;

    uvm_analysis_port #(axi4lite_seq_item) ap;

    function new(string name = "axi4lite_monitor", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        ap = new("ap", this);
        if (!uvm_config_db#(virtual axi4lite_if)::get(this, "", "vif", vif))
            `uvm_fatal("MON", "Failed to get virtual interface from config_db")
    endfunction

    task run_phase(uvm_phase phase);
        // Wait for reset to deassert
        @(posedge vif.aresetn);
        @(posedge vif.aclk);

        fork
            monitor_writes();
            monitor_reads();
        join
    endtask

    //-------------------------------------------------------------------------
    // Monitor write transactions
    //-------------------------------------------------------------------------
    task monitor_writes();
        logic [TB_ADDR_WIDTH-1:0] captured_addr;
        logic [TB_DATA_WIDTH-1:0] captured_data;
        logic [TB_BYTE_NUM-1:0]   captured_strb;

        forever begin
            // Capture AW and W handshakes (can happen in any order)
            fork
                begin : capture_aw
                    forever begin
                        @(posedge vif.aclk);
                        if (vif.awvalid && vif.awready) begin
                            captured_addr = vif.awaddr;
                            break;
                        end
                    end
                end
                begin : capture_w
                    forever begin
                        @(posedge vif.aclk);
                        if (vif.wvalid && vif.wready) begin
                            captured_data = vif.wdata;
                            captured_strb = vif.wstrb;
                            break;
                        end
                    end
                end
            join

            // Wait for B handshake
            forever begin
                @(posedge vif.aclk);
                if (vif.bvalid && vif.bready) begin
                    // Assemble complete write transaction
                    axi4lite_seq_item txn = axi4lite_seq_item::type_id::create("mon_wr_txn");
                    txn.write = 1'b1;
                    txn.addr  = captured_addr;
                    txn.data  = captured_data;
                    txn.strb  = captured_strb;
                    txn.resp  = vif.bresp;
                    `uvm_info("MON", $sformatf("Write captured: %s", txn.convert2string()), UVM_HIGH)
                    ap.write(txn);
                    break;
                end
            end
        end
    endtask

    //-------------------------------------------------------------------------
    // Monitor read transactions
    //-------------------------------------------------------------------------
    task monitor_reads();
        forever begin
            logic [TB_ADDR_WIDTH-1:0] captured_addr;

            // Wait for AR handshake
            forever begin
                @(posedge vif.aclk);
                if (vif.arvalid && vif.arready) begin
                    captured_addr = vif.araddr;
                    break;
                end
            end

            // Wait for R handshake
            forever begin
                @(posedge vif.aclk);
                if (vif.rvalid && vif.rready) begin
                    axi4lite_seq_item txn = axi4lite_seq_item::type_id::create("mon_rd_txn");
                    txn.write = 1'b0;
                    txn.addr  = captured_addr;
                    txn.rdata = vif.rdata;
                    txn.resp  = vif.rresp;
                    `uvm_info("MON", $sformatf("Read captured: %s", txn.convert2string()), UVM_HIGH)
                    ap.write(txn);
                    break;
                end
            end
        end
    endtask

endclass : axi4lite_monitor
