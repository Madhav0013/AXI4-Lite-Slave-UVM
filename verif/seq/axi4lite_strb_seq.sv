class axi4lite_strb_seq extends axi4lite_base_seq;

    `uvm_object_utils(axi4lite_strb_seq)

    function new(string name = "axi4lite_strb_seq");
        super.new(name);
    endfunction

    task body();
        `uvm_info("SEQ", "Starting byte strobe sequence", UVM_LOW)

        // First: write all 0s to register 0
        write_reg(8'h00, 32'h00000000, 4'b1111);

        // Write only byte 0
        write_reg(8'h00, 32'hAABBCCDD, 4'b0001);
        read_reg(8'h00);  // Expect: 0x000000DD

        // Write only byte 1
        write_reg(8'h00, 32'h11223344, 4'b0010);
        read_reg(8'h00);  // Expect: 0x000033DD

        // Write upper halfword
        write_reg(8'h00, 32'hFFEEDDCC, 4'b1100);
        read_reg(8'h00);  // Expect: 0xFFEE33DD

        // Write all bytes (full overwrite)
        write_reg(8'h00, 32'h12345678, 4'b1111);
        read_reg(8'h00);  // Expect: 0x12345678

        // More patterns on register 1
        write_reg(8'h04, 32'hFFFFFFFF, 4'b1111);
        write_reg(8'h04, 32'h00000000, 4'b0101);  // Clear bytes 0 and 2
        read_reg(8'h04);  // Expect: 0xFF00FF00
    endtask

endclass : axi4lite_strb_seq
