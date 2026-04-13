class axi4lite_base_seq extends uvm_sequence #(axi4lite_seq_item);

    `uvm_object_utils(axi4lite_base_seq)

    function new(string name = "axi4lite_base_seq");
        super.new(name);
    endfunction

    // Helper: write to a specific address
    task write_reg(bit [TB_ADDR_WIDTH-1:0] addr,
                   bit [TB_DATA_WIDTH-1:0] data,
                   bit [TB_BYTE_NUM-1:0]   strb = '1);
        axi4lite_seq_item txn = axi4lite_seq_item::type_id::create("wr_txn");
        start_item(txn);
        assert(txn.randomize() with {
            txn.write == 1;
            txn.addr  == addr;
            txn.data  == data;
            txn.strb  == strb;
        }) else `uvm_error("SEQ", "Randomization failed for write")
        finish_item(txn);
    endtask

    // Helper: read from a specific address
    task read_reg(bit [TB_ADDR_WIDTH-1:0] addr);
        axi4lite_seq_item txn = axi4lite_seq_item::type_id::create("rd_txn");
        start_item(txn);
        assert(txn.randomize() with {
            txn.write == 0;
            txn.addr  == addr;
        }) else `uvm_error("SEQ", "Randomization failed for read")
        finish_item(txn);
    endtask

endclass : axi4lite_base_seq
