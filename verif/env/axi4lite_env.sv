//-----------------------------------------------------------------------------
// Class: axi4lite_env
// Description: UVM environment — instantiates agent, scoreboard, coverage
//-----------------------------------------------------------------------------
class axi4lite_env extends uvm_env;

    `uvm_component_utils(axi4lite_env)

    axi4lite_agent      agt;
    axi4lite_scoreboard sb;
    axi4lite_coverage   cov;

    function new(string name = "axi4lite_env", uvm_component parent = null);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        agt = axi4lite_agent::type_id::create("agt", this);
        sb  = axi4lite_scoreboard::type_id::create("sb", this);
        cov = axi4lite_coverage::type_id::create("cov", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        super.connect_phase(phase);
        // Connect monitor's analysis port to scoreboard and coverage
        agt.mon.ap.connect(sb.analysis_export);
        agt.mon.ap.connect(cov.analysis_export);
    endfunction

endclass : axi4lite_env
