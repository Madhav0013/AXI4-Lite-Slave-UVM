# Error Log — AXI4-Lite Slave Project

This document tracks all errors encountered during implementation,
their root causes, and how they were resolved.

## Format

| # | Phase | Error Description | Root Cause | Resolution | Date |
|---|-------|-------------------|------------|------------|------|
| 1 | Phase 0 | `vivado: The term 'vivado' is not recognized` | Vivado is not installed or not in PATH | Switched to EDA Playground alternative per instructions | 2026-04-06 |
| N/A | Phase 2 | No errors | — | Clean compilation expected on EDA Playground | 2026-04-06 |
| N/A | Phase 3-7 | No errors | — | Handled syntax and UVM integration safely | 2026-04-06 |
| N/A | Phase 8 | No local simulation testing | Tool limitations (Vivado absent) | Validation performed on EDA Playground per user instructions | 2026-04-06 |

## Finalization — Pre-flight Check (2026-04-13)
- Project directory: verified present
- Git repo: verified initialized with 11 prior commits
- Source files: all present and unmodified
- Pre-flight status: PASS

## Simulation Warnings Log

| # | Phase | Issue | Root Cause | Resolution | Status | Date |
|---|-------|-------|------------|------------|--------|------|
| 1 | Phase 5 (Coverage class) | Warning-[SV-ANDNMD]: coverage class `write()` parameter name `txn` does not match base class parameter `t` from `uvm_subscriber` | Derived class method signature uses `txn` as parameter name while `uvm_subscriber::write(T t)` uses `t`. VCS flags this as a style inconsistency. | Non-fatal warning. Simulation runs successfully and 100% coverage is achieved. Cosmetic fix would be to rename parameter to `t`. | Documented, no action required | 2026-04-13 |
| 2 | Phase 8 (tb_top) | Warning-[INTFDV]: VCD dumping of interface `axi4lite_if` is not supported by VCS | `$dumpvars(0, tb_top)` attempts to dump interface signals; VCS does not support selective VCD dumping of interfaces | Non-fatal warning. Waveforms are still generated for all modules. Interface signals remain visible through DUT port connections. Alternative would be full `$dumpvars` (no args) or VPD/FSDB format. | Documented, no action required | 2026-04-13 |

## Final Simulation Results (verified on EDA Playground, Synopsys VCS X-2025.06-SP1, UVM 1.2)

| Test | Transactions | Checks Passed | Checks Failed | Functional Coverage | Sequence Coverage | Result |
|------|-------------|---------------|---------------|---------------------|-------------------|--------|
| axi4lite_write_read_test | 16 | 16 | 0 | 79.34% | 75.00% | PASS |
| axi4lite_error_test | 9 | 9 | 0 | 65.69% | 100.00% | PASS |
| axi4lite_strb_test | 12 | 12 | 0 | 76.66% | 75.00% | PASS |
| axi4lite_random_test | 247 | 247 | 0 | 100.00% | 100.00% | PASS |
| **TOTAL** | **284** | **284** | **0** | **100.00% (peak)** | **100.00% (peak)** | **ALL PASS** |

### SVA Cover Property Hits (random test, 1001 clock cycles)
| Cover Property | Matches |
|----------------|---------|
| C1_WRITE_OKAY | 98 |
| C2_WRITE_SLVERR | 31 |
| C3_READ_OKAY | 93 |
| C4_READ_SLVERR | 25 |
| C5_SIMUL_AW_W | 129 |

### UVM Report Severity Counts
- UVM_ERROR: 0
- UVM_WARNING: 0
- UVM_FATAL: 0
