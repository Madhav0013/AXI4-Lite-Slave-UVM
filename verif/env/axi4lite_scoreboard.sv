//-----------------------------------------------------------------------------
// Class: axi4lite_scoreboard
// Description: Reference model scoreboard — maintains expected register state
//              and checks every transaction against it
//-----------------------------------------------------------------------------
class axi4lite_scoreboard extends uvm_subscriber #(axi4lite_seq_item);

    `uvm_component_utils(axi4lite_scoreboard)

    // Reference model — mirror of the register file
    logic [TB_DATA_WIDTH-1:0] reg_model [0:TB_NUM_REGS-1];

    // Statistics
    int unsigned write_count = 0;
    int unsigned read_count  = 0;
    int unsigned pass_count  = 0;
    int unsigned fail_count  = 0;
    int unsigned error_count = 0;  // Intentional SLVERR transactions

    function new(string name = "axi4lite_scoreboard", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        // Initialize reference model to reset values
        for (int i = 0; i < TB_NUM_REGS; i++)
            reg_model[i] = '0;
    endfunction

    function void write(axi4lite_seq_item txn);
        int unsigned reg_index;

        reg_index = txn.addr >> 2;

        if (txn.write) begin
            check_write(txn, reg_index);
        end else begin
            check_read(txn, reg_index);
        end
    endfunction

    //-------------------------------------------------------------------------
    // Check write transaction
    //-------------------------------------------------------------------------
    function void check_write(axi4lite_seq_item txn, int unsigned reg_index);
        write_count++;

        if (reg_index < TB_NUM_REGS) begin
            // Valid address — should get OKAY
            if (txn.resp != 2'b00) begin
                `uvm_error("SB", $sformatf(
                    "WRITE RESP MISMATCH @ addr=0x%02h: expected OKAY, got %02b",
                    txn.addr, txn.resp))
                fail_count++;
                return;
            end

            // Update reference model with byte-lane masking
            for (int i = 0; i < TB_BYTE_NUM; i++) begin
                if (txn.strb[i])
                    reg_model[reg_index][i*8 +: 8] = txn.data[i*8 +: 8];
            end

            pass_count++;
            `uvm_info("SB", $sformatf(
                "WRITE OK @ addr=0x%02h data=0x%08h strb=%04b → reg[%0d]=0x%08h",
                txn.addr, txn.data, txn.strb, reg_index, reg_model[reg_index]),
                UVM_HIGH)

        end else begin
            // Invalid address — should get SLVERR
            if (txn.resp != 2'b10) begin
                `uvm_error("SB", $sformatf(
                    "WRITE ERROR RESP MISMATCH @ addr=0x%02h: expected SLVERR, got %02b",
                    txn.addr, txn.resp))
                fail_count++;
            end else begin
                error_count++;
                pass_count++;
                `uvm_info("SB", $sformatf(
                    "WRITE SLVERR OK @ addr=0x%02h (out of range)", txn.addr),
                    UVM_HIGH)
            end
        end
    endfunction

    //-------------------------------------------------------------------------
    // Check read transaction
    //-------------------------------------------------------------------------
    function void check_read(axi4lite_seq_item txn, int unsigned reg_index);
        read_count++;

        if (reg_index < TB_NUM_REGS) begin
            // Valid address — check response
            if (txn.resp != 2'b00) begin
                `uvm_error("SB", $sformatf(
                    "READ RESP MISMATCH @ addr=0x%02h: expected OKAY, got %02b",
                    txn.addr, txn.resp))
                fail_count++;
                return;
            end

            // Check data matches reference model
            if (txn.rdata !== reg_model[reg_index]) begin
                `uvm_error("SB", $sformatf(
                    "READ DATA MISMATCH @ addr=0x%02h: expected=0x%08h actual=0x%08h",
                    txn.addr, reg_model[reg_index], txn.rdata))
                fail_count++;
            end else begin
                pass_count++;
                `uvm_info("SB", $sformatf(
                    "READ OK @ addr=0x%02h data=0x%08h matches ref model",
                    txn.addr, txn.rdata), UVM_HIGH)
            end

        end else begin
            // Invalid address — should get SLVERR
            if (txn.resp != 2'b10) begin
                `uvm_error("SB", $sformatf(
                    "READ ERROR RESP MISMATCH @ addr=0x%02h: expected SLVERR, got %02b",
                    txn.addr, txn.resp))
                fail_count++;
            end else begin
                error_count++;
                pass_count++;
                `uvm_info("SB", $sformatf(
                    "READ SLVERR OK @ addr=0x%02h (out of range)", txn.addr),
                    UVM_HIGH)
            end
        end
    endfunction

    //-------------------------------------------------------------------------
    // Final report
    //-------------------------------------------------------------------------
    function void report_phase(uvm_phase phase);
        `uvm_info("SB", "============================================", UVM_LOW)
        `uvm_info("SB", "       SCOREBOARD SUMMARY REPORT            ", UVM_LOW)
        `uvm_info("SB", "============================================", UVM_LOW)
        `uvm_info("SB", $sformatf("  Total Writes    : %0d", write_count), UVM_LOW)
        `uvm_info("SB", $sformatf("  Total Reads     : %0d", read_count), UVM_LOW)
        `uvm_info("SB", $sformatf("  Checks Passed   : %0d", pass_count), UVM_LOW)
        `uvm_info("SB", $sformatf("  Checks Failed   : %0d", fail_count), UVM_LOW)
        `uvm_info("SB", $sformatf("  SLVERR Expected : %0d", error_count), UVM_LOW)
        `uvm_info("SB", "============================================", UVM_LOW)

        if (fail_count > 0)
            `uvm_error("SB", $sformatf("TEST FAILED — %0d mismatches detected", fail_count))
        else
            `uvm_info("SB", "TEST PASSED — all checks matched", UVM_LOW)
    endfunction

    //-------------------------------------------------------------------------
    // Reset the reference model (called externally for reset tests)
    //-------------------------------------------------------------------------
    function void reset_model();
        for (int i = 0; i < TB_NUM_REGS; i++)
            reg_model[i] = '0;
        `uvm_info("SB", "Reference model reset", UVM_MEDIUM)
    endfunction

endclass : axi4lite_scoreboard
