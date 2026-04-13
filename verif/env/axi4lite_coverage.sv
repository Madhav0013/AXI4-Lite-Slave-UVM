//-----------------------------------------------------------------------------
// Class: axi4lite_coverage
// Description: Functional coverage collector
//-----------------------------------------------------------------------------
class axi4lite_coverage extends uvm_subscriber #(axi4lite_seq_item);

    `uvm_component_utils(axi4lite_coverage)

    axi4lite_seq_item txn;

    // Track previous transaction type for sequence coverage
    bit prev_write;
    bit prev_valid = 0;

    covergroup axi4lite_cg;
        // Address coverage — every register hit
        addr_cp: coverpoint txn.addr[4:2] {
            bins reg0 = {0};
            bins reg1 = {1};
            bins reg2 = {2};
            bins reg3 = {3};
            bins reg4 = {4};
            bins reg5 = {5};
            bins reg6 = {6};
            bins reg7 = {7};
            bins invalid = default;
        }

        // Read/Write coverage
        rw_cp: coverpoint txn.write {
            bins read  = {0};
            bins write = {1};
        }

        // Response coverage
        resp_cp: coverpoint txn.resp {
            bins okay   = {2'b00};
            bins slverr = {2'b10};
        }

        // Write strobe coverage (only meaningful for writes)
        strb_cp: coverpoint txn.strb iff (txn.write) {
            bins all_bytes    = {4'b1111};
            bins byte0_only   = {4'b0001};
            bins byte1_only   = {4'b0010};
            bins byte2_only   = {4'b0100};
            bins byte3_only   = {4'b1000};
            bins halfword_low = {4'b0011};
            bins halfword_hi  = {4'b1100};
            bins others[]     = default;
        }

        // Cross coverage
        addr_x_rw: cross addr_cp, rw_cp;
        addr_x_resp: cross addr_cp, resp_cp;
        rw_x_resp: cross rw_cp, resp_cp;
    endgroup

    covergroup axi4lite_seq_cg;
        // Transaction sequence coverage (W→W, W→R, R→W, R→R)
        seq_cp: coverpoint {prev_write, txn.write} {
            bins write_write = {2'b11};
            bins write_read  = {2'b10};
            bins read_write  = {2'b01};
            bins read_read   = {2'b00};
        }
    endgroup

    function new(string name = "axi4lite_coverage", uvm_component parent = null);
        super.new(name, parent);
        axi4lite_cg = new();
        axi4lite_seq_cg = new();
    endfunction

    function void write(axi4lite_seq_item t);
        txn = t;
        axi4lite_cg.sample();
        if (prev_valid)
            axi4lite_seq_cg.sample();
        prev_write = t.write;
        prev_valid = 1;
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("COV", $sformatf(
            "Functional Coverage: main=%0.2f%% sequence=%0.2f%%",
            axi4lite_cg.get_coverage(),
            axi4lite_seq_cg.get_coverage()
        ), UVM_LOW)
    endfunction

endclass : axi4lite_coverage
