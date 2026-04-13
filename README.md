# AXI4-Lite Slave with Register File
## Design + UVM Verification Project

A parameterized AXI4-Lite slave IP designed from scratch in SystemVerilog and verified with a complete UVM-based verification environment. This project demonstrates end-to-end design and verification skills including RTL development, UVM methodology, SVA assertions, and coverage-driven verification.

## Results Summary

**All 4 tests pass with 0 failures. 100% functional coverage achieved.**

| Test | Transactions | Checks Passed | Coverage | Result |
|------|:---:|:---:|:---:|:---:|
| axi4lite_write_read_test | 16 | 16/16 | 79.34% | ✓ PASS |
| axi4lite_error_test | 9 | 9/9 | 65.69% + 100% seq | ✓ PASS |
| axi4lite_strb_test | 12 | 12/12 | 76.66% | ✓ PASS |
| axi4lite_random_test | 247 | 247/247 | **100.00%** | ✓ PASS |
| **TOTAL** | **284** | **284/284** | **100%** | **✓ PASS** |

### SVA Cover Property Hits (random test, 1001 clock attempts)
- **C1_WRITE_OKAY**: 98 matches
- **C2_WRITE_SLVERR**: 31 matches
- **C3_READ_OKAY**: 93 matches
- **C4_READ_SLVERR**: 25 matches
- **C5_SIMUL_AW_W**: 129 matches (simultaneous AW+W channel acceptance)

## Design Features

- Parameterized: configurable `ADDR_WIDTH`, `DATA_WIDTH`, `NUM_REGS`
- Full AXI4-Lite protocol compliance (5-channel handshake)
- Write byte-lane masking via `WSTRB`
- `SLVERR` response for out-of-range addresses
- Write FSM handles `AW` and `W` channels arriving in any order
- Synchronous active-low reset clears all registers

## Verification Highlights

- **Complete UVM testbench**: Agent (driver + monitor + sequencer), scoreboard with reference model, functional coverage collector
- **Scoreboard reference model**: Mirrors register file with byte-lane mask support; checks every transaction against expected behavior
- **11 SVA protocol assertions**: VALID/READY stability, data stability during handshake, no X/Z on valid signals, valid response encoding
- **5 SVA cover properties**: Verify reachability of key protocol scenarios
- **Directed + random testing**: 4 targeted directed tests plus constrained-random for coverage closure
- **100% functional coverage**: Address × R/W × Response cross coverage, byte strobe combinations, transaction sequences

## Testbench Architecture

```
┌──────────────────────────────────────────────────────┐
│                  axi4lite_random_test                 │
│  ┌────────────────────────────────────────────────┐  │
│  │               axi4lite_env                      │  │
│  │  ┌──────────────────────┐  ┌────────────────┐  │  │
│  │  │   axi4lite_agent     │  │  scoreboard    │  │  │
│  │  │  ┌───────┐ ┌──────┐ │  │  (ref model)   │  │  │
│  │  │  │driver │ │monit.│─┼──┤                │  │  │
│  │  │  └───┬───┘ └──────┘ │  └────────────────┘  │  │
│  │  │      │    sequencer  │  ┌────────────────┐  │  │
│  │  └──────┼───────────────┘  │  coverage      │  │  │
│  │         │                  │  collector     │  │  │
│  │         │                  └────────────────┘  │  │
│  └─────────┼──────────────────────────────────────┘  │
└────────────┼─────────────────────────────────────────┘
             │ virtual interface
┌────────────┴─────────────────────────────────────────┐
│                    tb_top (module)                    │
│  ┌──────────────────┐  ┌─────────────────────┐       │
│  │  axi4lite_if     │──│ axi4lite_slave (DUT) │       │
│  └──────────────────┘  └─────────────────────┘       │
│  clock + reset + SVA assertions instantiated          │
└───────────────────────────────────────────────────────┘
```

## Directory Structure

```
axi4lite_slave/
├── doc/
│   ├── verification_plan.md    # Written BEFORE any RTL
│   ├── design_spec.md
│   └── screenshots/             # Simulation result screenshots
├── rtl/
│   ├── axi4lite_slave_pkg.sv
│   └── axi4lite_slave.sv
├── verif/
│   ├── axi4lite_if.sv
│   ├── axi4lite_tb_pkg.sv
│   ├── tb_top.sv
│   ├── agent/                   # Driver, monitor, sequencer, agent, seq_item
│   ├── env/                     # Scoreboard, coverage, environment
│   ├── seq/                     # Base, write_read, error, strb, reset, random
│   ├── test/                    # Base + 5 specialized tests
│   └── sva/
│       └── axi4lite_assertions.sv
├── sim/
│   └── Makefile
├── README.md
└── ERRORS.md                    # Debug and issue log
```

## Results Screenshots

### Scoreboard Summary — Random Test (247/247 passed)
![Scoreboard](doc/screenshots/screenshot1_scoreboard.png)

### 100% Functional Coverage Achieved
![Coverage](doc/screenshots/screenshot2_coverage.png)

### SVA Cover Properties Hit During Random Test
![SVA Covers](doc/screenshots/screenshot3_sva_covers.png)

### UVM Testbench Topology
![Topology](doc/screenshots/screenshot4_uvm_topology.png)

## How to Run

### EDA Playground (recommended — verified working)
1. Open the linked EDA Playground (see link at top of README)
2. Select simulator: **Synopsys VCS**
3. UVM version: **UVM 1.2**
4. In Run Options, set test name:
   ```
   +UVM_TESTNAME=axi4lite_random_test +UVM_VERBOSITY=UVM_LOW
   ```
5. Click **Run**

### Local (Vivado xsim / Synopsys VCS)
```bash
cd sim/
make all TEST=axi4lite_write_read_test
make regression   # runs all tests
```

## Tools Used

- **Synopsys VCS X-2025.06-SP1** (via EDA Playground) — primary verification
- **UVM 1.2** — verification methodology
- **Git** — version control with commit-per-phase discipline

## Development Methodology

1. Verification plan written BEFORE any RTL (see Git history — first commit after project setup is the verification plan)
2. RTL built incrementally: register file → write FSM → read FSM → SLVERR → WSTRB
3. UVM testbench built bottom-up: interface → seq_item → driver → monitor → agent → scoreboard → coverage → env → tests
4. Each component compiled and tested before moving to the next
5. Directed tests first, then random tests for coverage closure
6. All issues logged in `ERRORS.md` with root cause and resolution

## License

Open for educational use.
