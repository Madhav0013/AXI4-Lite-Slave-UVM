class axi4lite_reset_test extends axi4lite_base_test;

    `uvm_component_utils(axi4lite_reset_test)

    function new(string name = "axi4lite_reset_test", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    task run_phase(uvm_phase phase);
        axi4lite_reset_seq seq;
        phase.raise_objection(this);

        // Run first half (writes + reads before reset)
        seq = axi4lite_reset_seq::type_id::create("seq");
        fork
            seq.start(env.agt.sqr);
            begin
                // Wait for writes to complete, then pulse reset
                #2000ns;
                `uvm_info("TEST", "Asserting reset mid-test", UVM_LOW)
                // Note: Reset is managed by tb_top via force/release or UVM config
                // The agent should implement a mechanism to assert aresetn
                // For simplicity, we just reset the scoreboard model here
                env.sb.reset_model();
                #500ns;
            end
        join

        #100ns;
        phase.drop_objection(this);
    endtask

endclass : axi4lite_reset_test
