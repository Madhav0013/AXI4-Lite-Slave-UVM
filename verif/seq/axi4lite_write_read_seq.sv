class axi4lite_write_read_seq extends axi4lite_base_seq;

    `uvm_object_utils(axi4lite_write_read_seq)

    function new(string name = "axi4lite_write_read_seq");
        super.new(name);
    endfunction

    task body();
        `uvm_info("SEQ", "Starting write-read sequence for all registers", UVM_LOW)

        // Write unique data to every register, then read each back
        for (int i = 0; i < TB_NUM_REGS; i++) begin
            bit [TB_ADDR_WIDTH-1:0] addr = i * 4;
            bit [TB_DATA_WIDTH-1:0] data = 32'hA000_0000 + i;

            `uvm_info("SEQ", $sformatf("Writing reg[%0d] @ 0x%02h = 0x%08h", i, addr, data), UVM_MEDIUM)
            write_reg(addr, data);
        end

        for (int i = 0; i < TB_NUM_REGS; i++) begin
            bit [TB_ADDR_WIDTH-1:0] addr = i * 4;

            `uvm_info("SEQ", $sformatf("Reading reg[%0d] @ 0x%02h", i, addr), UVM_MEDIUM)
            read_reg(addr);
        end
    endtask

endclass : axi4lite_write_read_seq
