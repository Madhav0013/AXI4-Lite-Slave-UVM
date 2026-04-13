class axi4lite_error_seq extends axi4lite_base_seq;

    `uvm_object_utils(axi4lite_error_seq)

    function new(string name = "axi4lite_error_seq");
        super.new(name);
    endfunction

    task body();
        `uvm_info("SEQ", "Starting error response sequence — accessing invalid addresses", UVM_LOW)

        // Write to invalid addresses
        write_reg(8'h20, 32'hDEADBEEF);   // Just past the valid range
        write_reg(8'h40, 32'hCAFEBABE);   // Well past the valid range
        write_reg(8'hFC, 32'h12345678);   // Near the top of address space

        // Read from invalid addresses
        read_reg(8'h20);
        read_reg(8'h80);
        read_reg(8'hFC);

        // Interleave valid and invalid
        write_reg(8'h00, 32'hAAAAAAAA);   // Valid
        write_reg(8'hFF & 8'hFC, 32'hBBBBBBBB);  // May be invalid depending on alignment
        read_reg(8'h00);                   // Valid — should return 0xAAAAAAAA
    endtask

endclass : axi4lite_error_seq
