class axi4lite_random_seq extends axi4lite_base_seq;

    `uvm_object_utils(axi4lite_random_seq)

    rand int unsigned num_txns;

    constraint c_num_txns {
        num_txns inside {[200:500]};
    }

    function new(string name = "axi4lite_random_seq");
        super.new(name);
    endfunction

    task body();
        `uvm_info("SEQ", $sformatf("Starting random sequence with %0d transactions", num_txns), UVM_LOW)

        for (int i = 0; i < num_txns; i++) begin
            axi4lite_seq_item txn = axi4lite_seq_item::type_id::create("rand_txn");
            start_item(txn);
            assert(txn.randomize()) else `uvm_error("SEQ", "Randomization failed")
            finish_item(txn);
        end
    endtask

endclass : axi4lite_random_seq
