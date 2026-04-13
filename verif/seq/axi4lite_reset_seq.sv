class axi4lite_reset_seq extends axi4lite_base_seq;

    `uvm_object_utils(axi4lite_reset_seq)

    function new(string name = "axi4lite_reset_seq");
        super.new(name);
    endfunction

    task body();
        `uvm_info("SEQ", "Starting reset sequence — write data then verify reset clears", UVM_LOW)

        // Write data to all registers
        for (int i = 0; i < TB_NUM_REGS; i++)
            write_reg(i * 4, 32'hFFFF_0000 + i);

        // Read back to confirm writes succeeded
        for (int i = 0; i < TB_NUM_REGS; i++)
            read_reg(i * 4);

        `uvm_info("SEQ", "Pre-reset writes complete. Test should assert reset externally.", UVM_LOW)

        // After reset (managed by test), read all and expect 0
        for (int i = 0; i < TB_NUM_REGS; i++)
            read_reg(i * 4);
    endtask

endclass : axi4lite_reset_seq
