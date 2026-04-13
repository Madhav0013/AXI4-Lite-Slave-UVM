# Verification Plan: AXI4-Lite Slave with Register File

## 1. Design Under Test (DUT)

### 1.1 Description
Parameterized AXI4-Lite slave with an internal register file supporting
configurable address width, data width, and number of registers.

### 1.2 Parameters
| Parameter | Default | Description |
|-----------|---------|-------------|
| ADDR_WIDTH | 8 | Address bus width |
| DATA_WIDTH | 32 | Data bus width |
| NUM_REGS | 8 | Number of R/W registers |

### 1.3 Register Map
| Address | Register | Access | Reset Value |
|---------|----------|--------|-------------|
| 0x00 | REG0 | R/W | 0x00000000 |
| 0x04 | REG1 | R/W | 0x00000000 |
| 0x08 | REG2 | R/W | 0x00000000 |
| 0x0C | REG3 | R/W | 0x00000000 |
| 0x10 | REG4 | R/W | 0x00000000 |
| 0x14 | REG5 | R/W | 0x00000000 |
| 0x18 | REG6 | R/W | 0x00000000 |
| 0x1C | REG7 | R/W | 0x00000000 |
| ≥0x20 | — | — | Returns SLVERR |

## 2. Verification Features

| ID | Feature | Priority | Description |
|----|---------|----------|-------------|
| F1 | Single write | High | Write to valid register and verify acceptance |
| F2 | Single read | High | Read from valid register and verify data |
| F3 | Write-then-read | High | Write data, read it back, confirm match |
| F4 | Back-to-back writes | Medium | Consecutive writes without idle |
| F5 | Back-to-back reads | Medium | Consecutive reads without idle |
| F6 | All registers | High | Access every register in the map |
| F7 | Error response | High | Access unmapped address, confirm SLVERR |
| F8 | Byte strobes | Medium | Partial writes using WSTRB, verify byte masking |
| F9 | Reset behavior | High | Assert reset after writes, verify registers clear |
| F10 | Address alignment | Low | Word-aligned vs unaligned address handling |

## 3. Testbench Architecture

```
 ┌──────────────────────────────────────────────────────┐
 │                  axi4lite_base_test                   │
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
 │                    tb_top (module)                     │
 │  ┌──────────────────┐  ┌─────────────────────┐       │
 │  │  axi4lite_if     │──│ axi4lite_slave (DUT) │       │
 │  └──────────────────┘  └─────────────────────┘       │
 │  clock gen + reset gen + SVA assertions (bind)        │
 └───────────────────────────────────────────────────────┘
```

## 4. Functional Coverage Plan

### 4.1 Covergroups

| Covergroup | Coverpoints | Cross | Target |
|------------|-------------|-------|--------|
| addr_cg | addr[4:2] bins for each reg + invalid | addr × rw | 100% |
| rw_cg | write/read | rw × resp | 100% |
| resp_cg | OKAY / SLVERR | addr × resp | 100% |
| strb_cg | Each WSTRB combination | — | >90% |
| sequence_cg | W→W, W→R, R→W, R→R | — | 100% |

### 4.2 Code Coverage Targets
| Metric | Target |
|--------|--------|
| Statement coverage | >95% |
| Branch coverage | >90% |
| FSM state coverage | 100% |
| FSM transition coverage | >90% |

## 5. SVA Assertion Plan

| ID | Property | Type |
|----|----------|------|
| A1 | AWVALID stable until AWREADY | Safety |
| A2 | WVALID stable until WREADY | Safety |
| A3 | ARVALID stable until ARREADY | Safety |
| A4 | BVALID stable until BREADY | Safety |
| A5 | RVALID stable until RREADY | Safety |
| A6 | AWADDR stable while AWVALID && !AWREADY | Stability |
| A7 | WDATA stable while WVALID && !WREADY | Stability |
| A8 | ARADDR stable while ARVALID && !ARREADY | Stability |
| A9 | No X/Z on control signals when valid asserted | Data integrity |
| A10 | BRESP valid only after complete write handshake | Protocol |
| A11 | RRESP valid only after complete read handshake | Protocol |
| A12 | Correct RESP for valid addresses (OKAY) | Functional |
| A13 | Correct RESP for invalid addresses (SLVERR) | Functional |

## 6. Test Plan

| Test Name | Type | Description | Features Covered |
|-----------|------|-------------|------------------|
| axi4lite_single_write_test | Directed | Write to one register, verify | F1 |
| axi4lite_single_read_test | Directed | Read from one register | F2 |
| axi4lite_write_read_test | Directed | Write then readback all regs | F3, F6 |
| axi4lite_b2b_test | Directed | Back-to-back transactions | F4, F5 |
| axi4lite_error_test | Directed | Access invalid addresses | F7 |
| axi4lite_strb_test | Directed | Partial writes with WSTRB | F8 |
| axi4lite_reset_test | Directed | Reset after writes | F9 |
| axi4lite_random_test | Random | 500+ random R/W transactions | All |
| axi4lite_stress_test | Random | 1000+ mixed for coverage | All |
