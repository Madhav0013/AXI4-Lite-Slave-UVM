//-----------------------------------------------------------------------------
// Package: axi4lite_tb_pkg
// Description: UVM testbench package — imports all components
//-----------------------------------------------------------------------------
package axi4lite_tb_pkg;

    import uvm_pkg::*;
    `include "uvm_macros.svh"

    import axi4lite_slave_pkg::*;

    // Parameters shared across testbench
    parameter int TB_ADDR_WIDTH = 8;
    parameter int TB_DATA_WIDTH = 32;
    parameter int TB_NUM_REGS   = 8;
    parameter int TB_BYTE_NUM   = TB_DATA_WIDTH / 8;

    // Include all testbench components (order matters)
    `include "agent/axi4lite_seq_item.sv"
    `include "agent/axi4lite_sequencer.sv"
    `include "agent/axi4lite_driver.sv"
    `include "agent/axi4lite_monitor.sv"
    `include "agent/axi4lite_agent.sv"
    `include "env/axi4lite_coverage.sv"
    `include "env/axi4lite_scoreboard.sv"
    `include "env/axi4lite_env.sv"
    `include "seq/axi4lite_base_seq.sv"
    `include "seq/axi4lite_write_read_seq.sv"
    `include "seq/axi4lite_error_seq.sv"
    `include "seq/axi4lite_strb_seq.sv"
    `include "seq/axi4lite_reset_seq.sv"
    `include "seq/axi4lite_random_seq.sv"
    `include "test/axi4lite_base_test.sv"
    `include "test/axi4lite_write_read_test.sv"
    `include "test/axi4lite_error_test.sv"
    `include "test/axi4lite_strb_test.sv"
    `include "test/axi4lite_reset_test.sv"
    `include "test/axi4lite_random_test.sv"

endpackage : axi4lite_tb_pkg
