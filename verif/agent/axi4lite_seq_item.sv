//-----------------------------------------------------------------------------
// Class: axi4lite_seq_item
// Description: Transaction object for AXI4-Lite operations
//-----------------------------------------------------------------------------
class axi4lite_seq_item extends uvm_sequence_item;

    // Stimulus fields (randomized)
    rand bit [TB_ADDR_WIDTH-1:0]   addr;
    rand bit [TB_DATA_WIDTH-1:0]   data;
    rand bit [TB_BYTE_NUM-1:0]     strb;
    rand bit                       write;   // 1=write, 0=read

    // Response fields (populated by driver/monitor after transaction)
    bit [1:0]                      resp;
    bit [TB_DATA_WIDTH-1:0]        rdata;

    // Constraints
    constraint c_addr_aligned {
        addr[1:0] == 2'b00;   // Word-aligned for 32-bit data
    }

    constraint c_strb_nonzero {
        strb != '0;            // At least one byte lane active on writes
    }

    // Default: mostly valid addresses, some invalid
    constraint c_addr_distribution {
        addr dist {
            [0  : (TB_NUM_REGS*4)-1] :/ 80,   // 80% valid
            [(TB_NUM_REGS*4) : 255]   :/ 20    // 20% invalid (SLVERR)
        };
    }

    `uvm_object_utils_begin(axi4lite_seq_item)
        `uvm_field_int(addr,  UVM_ALL_ON)
        `uvm_field_int(data,  UVM_ALL_ON)
        `uvm_field_int(strb,  UVM_ALL_ON)
        `uvm_field_int(write, UVM_ALL_ON)
        `uvm_field_int(resp,  UVM_ALL_ON)
        `uvm_field_int(rdata, UVM_ALL_ON)
    `uvm_object_utils_end

    function new(string name = "axi4lite_seq_item");
        super.new(name);
    endfunction

    function string convert2string();
        return $sformatf("%s addr=0x%02h data=0x%08h strb=0x%01h resp=%s rdata=0x%08h",
                         write ? "WR" : "RD",
                         addr, data, strb,
                         (resp == 2'b00) ? "OKAY" : "SLVERR",
                         rdata);
    endfunction

endclass : axi4lite_seq_item
