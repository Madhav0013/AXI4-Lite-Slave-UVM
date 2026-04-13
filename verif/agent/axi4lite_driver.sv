//-----------------------------------------------------------------------------
// Class: axi4lite_driver
// Description: Drives AXI4-Lite master transactions onto the interface
//-----------------------------------------------------------------------------
class axi4lite_driver extends uvm_driver #(axi4lite_seq_item);

    `uvm_component_utils(axi4lite_driver)

    virtual axi4lite_if vif;

    function new(string name = "axi4lite_driver", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        if (!uvm_config_db#(virtual axi4lite_if)::get(this, "", "vif", vif))
            `uvm_fatal("DRV", "Failed to get virtual interface from config_db")
    endfunction

    task run_phase(uvm_phase phase);
        axi4lite_seq_item txn;

        // Initialize all master-driven signals to idle
        reset_signals();

        forever begin
            seq_item_port.get_next_item(txn);

            if (txn.write)
                drive_write(txn);
            else
                drive_read(txn);

            `uvm_info("DRV", $sformatf("Completed: %s", txn.convert2string()), UVM_HIGH)
            seq_item_port.item_done();
        end
    endtask

    //-------------------------------------------------------------------------
    // Reset all master outputs to idle
    //-------------------------------------------------------------------------
    task reset_signals();
        @(posedge vif.aclk);
        vif.awaddr  <= '0;
        vif.awvalid <= 1'b0;
        vif.wdata   <= '0;
        vif.wstrb   <= '0;
        vif.wvalid  <= 1'b0;
        vif.bready  <= 1'b0;
        vif.araddr  <= '0;
        vif.arvalid <= 1'b0;
        vif.rready  <= 1'b0;
    endtask

    //-------------------------------------------------------------------------
    // Drive a write transaction
    //-------------------------------------------------------------------------
    task drive_write(axi4lite_seq_item txn);
        // Phase 1: Drive AW and W channels simultaneously
        @(posedge vif.aclk);
        vif.awaddr  <= txn.addr;
        vif.awvalid <= 1'b1;
        vif.wdata   <= txn.data;
        vif.wstrb   <= txn.strb;
        vif.wvalid  <= 1'b1;

        // Wait for AW handshake
        fork
            begin : aw_handshake
                forever begin
                    @(posedge vif.aclk);
                    if (vif.awready && vif.awvalid) begin
                        vif.awvalid <= 1'b0;
                        break;
                    end
                end
            end
            begin : w_handshake
                forever begin
                    @(posedge vif.aclk);
                    if (vif.wready && vif.wvalid) begin
                        vif.wvalid <= 1'b0;
                        break;
                    end
                end
            end
        join

        // Phase 2: Wait for B response
        vif.bready <= 1'b1;
        forever begin
            @(posedge vif.aclk);
            if (vif.bvalid && vif.bready) begin
                txn.resp = vif.bresp;
                vif.bready <= 1'b0;
                break;
            end
        end
    endtask

    //-------------------------------------------------------------------------
    // Drive a read transaction
    //-------------------------------------------------------------------------
    task drive_read(axi4lite_seq_item txn);
        // Phase 1: Drive AR channel
        @(posedge vif.aclk);
        vif.araddr  <= txn.addr;
        vif.arvalid <= 1'b1;

        // Wait for AR handshake
        forever begin
            @(posedge vif.aclk);
            if (vif.arready && vif.arvalid) begin
                vif.arvalid <= 1'b0;
                break;
            end
        end

        // Phase 2: Wait for R response
        vif.rready <= 1'b1;
        forever begin
            @(posedge vif.aclk);
            if (vif.rvalid && vif.rready) begin
                txn.resp  = vif.rresp;
                txn.rdata = vif.rdata;
                vif.rready <= 1'b0;
                break;
            end
        end
    endtask

endclass : axi4lite_driver
