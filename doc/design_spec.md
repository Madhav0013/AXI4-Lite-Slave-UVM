# Design Specification: AXI4-Lite Slave with Register File

## 1. Interface

Complies with ARM AMBA AXI4-Lite protocol specification (IHI 0022E).

### 1.1 Signal List

| Signal | Direction | Width | Description |
|--------|-----------|-------|-------------|
| aclk | input | 1 | Clock |
| aresetn | input | 1 | Active-low synchronous reset |
| s_awaddr | input | ADDR_WIDTH | Write address |
| s_awvalid | input | 1 | Write address valid |
| s_awready | output | 1 | Write address ready |
| s_wdata | input | DATA_WIDTH | Write data |
| s_wstrb | input | DATA_WIDTH/8 | Write byte strobes |
| s_wvalid | input | 1 | Write data valid |
| s_wready | output | 1 | Write data ready |
| s_bresp | output | 2 | Write response |
| s_bvalid | output | 1 | Write response valid |
| s_bready | input | 1 | Write response ready |
| s_araddr | input | ADDR_WIDTH | Read address |
| s_arvalid | input | 1 | Read address valid |
| s_arready | output | 1 | Read address ready |
| s_rdata | output | DATA_WIDTH | Read data |
| s_rresp | output | 2 | Read response |
| s_rvalid | output | 1 | Read data valid |
| s_rready | input | 1 | Read data ready |

### 1.2 Response Encoding

| Value | Name | Meaning |
|-------|------|---------|
| 2'b00 | OKAY | Normal access success |
| 2'b10 | SLVERR | Slave error (unmapped address) |

## 2. Architecture

### 2.1 Write Path FSM

States: W_IDLE → W_ADDR (AW captured) → W_DATA (W captured) → W_RESP (send BRESP)

Note: AW and W channels can be accepted in the same clock cycle.
If both arrive together, skip directly to W_RESP.
If only AW arrives first, go to W_DATA and wait for W.
If only W arrives first, go to W_ADDR and wait for AW.

### 2.2 Read Path FSM

States: R_IDLE → R_RESP (AR captured, data fetched, send RDATA+RRESP)

Simpler than write because there is only one input channel (AR) and one output (R).

### 2.3 Address Decode

reg_index = addr >> 2 (for DATA_WIDTH=32, addresses are word-aligned)
Valid range: reg_index < NUM_REGS
Invalid range: reg_index >= NUM_REGS → SLVERR

### 2.4 Byte Strobe Masking

For each byte lane i (0 to DATA_WIDTH/8 - 1):
  if (wstrb[i]) reg_file[idx][i*8 +: 8] = wdata[i*8 +: 8]
