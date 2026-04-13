//-----------------------------------------------------------------------------
// Class: axi4lite_agent
// Description: UVM agent wrapping driver, monitor, and sequencer
//-----------------------------------------------------------------------------
class axi4lite_agent extends uvm_agent;

    `uvm_component_utils(axi4lite_agent)

    axi4lite_driver    drv;
    axi4lite_monitor   mon;
    axi4lite_sequencer sqr;

    function new(string name = "axi4lite_agent", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        mon = axi4lite_monitor::type_id::create("mon", this);
        if (get_is_active() == UVM_ACTIVE) begin
            drv = axi4lite_driver::type_id::create("drv", this);
            sqr = axi4lite_sequencer::type_id::create("sqr", this);
        end
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        if (get_is_active() == UVM_ACTIVE) begin
            drv.seq_item_port.connect(sqr.seq_item_export);
        end
    endfunction

endclass : axi4lite_agent
