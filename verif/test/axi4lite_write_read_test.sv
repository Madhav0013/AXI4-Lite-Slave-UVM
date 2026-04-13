class axi4lite_write_read_test extends axi4lite_base_test;

    `uvm_component_utils(axi4lite_write_read_test)

    function new(string name = "axi4lite_write_read_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        axi4lite_write_read_seq seq;
        phase.raise_objection(this);
        seq = axi4lite_write_read_seq::type_id::create("seq");
        seq.start(env.agt.sqr);
        #100ns;
        phase.drop_objection(this);
    endtask

endclass : axi4lite_write_read_test
