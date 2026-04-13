class axi4lite_base_test extends uvm_test;

    `uvm_component_utils(axi4lite_base_test)

    axi4lite_env env;

    function new(string name = "axi4lite_base_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        env = axi4lite_env::type_id::create("env", this);
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction

    task run_phase(uvm_phase phase);
        phase.raise_objection(this);
        `uvm_info("TEST", "Base test — no sequences", UVM_LOW)
        #100ns;
        phase.drop_objection(this);
    endtask

endclass : axi4lite_base_test
