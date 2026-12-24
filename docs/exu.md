# Execution Unit (`nb64_exu`)
`nb64_exu` implements the execution stage of the CPU core using the ALU and the branch unit. Its behavior for each instruction opcode is described below:

| Opcode(s)             | Behavior                                                       |
| :---                  | :---                                                           |
| `OP_AUIPC`            | Computes `pc + imm` via the branch unit                        |
| `OP_LUI`              | Computes `0 + imm` via the ALU                                 |
| `OP_REG`, `OP_REG_32` | Computes `ALU(rs1, rs2)`                                       |
| `OP_IMM`, `OP_IMM_32` | Computes `ALU(rs1, imm)`                                       |
| `OP_JAL`, `OP_JALR`   | Computes the target address and `pc + 4` for writeback         |
| `OP_BRANCH`           | Evaluates the branch condition and computes the target address |

## Interface
| Signal              | Direction | Width        | Description                                      |
| :---                | :---      | :---         | :---                                             |
| `valid_i`           | `input`   | `1`          | Valid flag for the instruction in EX             |
| `ctrl_i`            | `input`   | `exu_ctrl_t` | EXU control packet                               |
| `pc_i`              | `input`   | `XLEN`       | PC of the instruction in EX                      |
| `imm_i`             | `input`   | `XLEN`       | Sign-extended immediate                          |
| `rs1_data_i`        | `input`   | `XLEN`       | Unforwarded `rs1` value from `ID/EX`             |
| `rs2_data_i`        | `input`   | `XLEN`       | Unforwarded `rs2` value from `ID/EX`             |
| `fwd_rs1_sel_i`     | `input`   | `fwd_sel_e`  | Forwarding select for `rs1`                      |
| `fwd_rs2_sel_i`     | `input`   | `fwd_sel_e`  | Forwarding select for `rs2`                      |
| `fwd_ex_mem_data_i` | `input`   | `XLEN`       | Forwarded data from `EX/MEM`                     |
| `fwd_mem_wb_data_i` | `input`   | `XLEN`       | Forwarded data from `MEM/WB`                     |
| `result_o`          | `output`  | `XLEN`       | EXU result (ALU output, `pc + imm`, or `pc + 4`) |
| `pc_target_o`       | `output`  | `XLEN`       | Branch/jump target address                       |
| `pc_redirect_o`     | `output`  | `1`          | PC redirect request, qualified by `valid_i`      |

## Implementation Details
- `rs1` and `rs2` are resolved via `fwd_rs*_sel_i`. `FWD_MEM` selects `fwd_ex_mem_data_i`, `FWD_WB` selects `fwd_mem_wb_data_i`, and the default `FWD_NONE` passes `rs*_data_i`.
- `LUI` computes `0 + imm` via the ALU, relying on `rs1` being driven as `x0` in the decode stage.
- `result_o` is muxed via `ctrl_i.is_auipc` and `ctrl_i.is_jump`. `AUIPC` selects the default branch unit target (`pc + imm`), jumps select `pc + 4`, and all other instructions select the ALU output.
- Because branch and jump evaluations are combinational, `pc_redirect_o` is qualified by `valid_i` so that invalid instructions (such as pipeline bubbles) cannot trigger false redirects.

## Submodules

### ALU (`nb64_exu_alu`)

#### Interface
| Signal      | Direction | Width      | Description           |
| :---        | :---      | :---       | :---                  |
| `op_i`      | `input`   | `alu_op_e` | ALU opcode            |
| `is_word_i` | `input`   | `1`        | 32-bit operation flag |
| `src_a_i`   | `input`   | `XLEN`     | Operand A             |
| `src_b_i`   | `input`   | `XLEN`     | Operand B             |
| `result_o`  | `output`  | `XLEN`     | Computed result       |

#### Implementation Details
- `src_a_i` is driven by forwarded `rs1`, and `src_b_i` selects between forwarded `rs2` and `imm_i`.
- 32-bit operations reuse the 64-bit datapath by sign-extending bits `[31:0]` of the computed result. Because RV64I only mandates word variants for `ADDW`, `SUBW`, `SLLW`, `SRLW`, and `SRAW` (and their immediate forms), addition and subtraction need no input preprocessing since upper bits cannot affect the lower 32 bits. For 32-bit shifts, the shift amount is masked to 5 bits (`src_b_i[4:0]`), and the upper 32 bits of `src_a_i` are sign-extended from `src_a_i[31]` for `SRA` and zero-extended for `SRL` and `SLL`.

### Branch Unit (`nb64_exu_bu`)

#### Interface
| Signal        | Direction | Width     | Description                                |
| :---          | :---      | :---      | :---                                       |
| `is_jump_i`   | `input`   | `1`       | Unconditional jump flag                    |
| `is_branch_i` | `input`   | `1`       | Conditional branch flag                    |
| `br_op_i`     | `input`   | `br_op_e` | Branch comparison type                     |
| `cmp_a_i`     | `input`   | `XLEN`    | Comparison operand A                       |
| `cmp_b_i`     | `input`   | `XLEN`    | Comparison operand B                       |
| `base_i`      | `input`   | `XLEN`    | Target base address                        |
| `offset_i`    | `input`   | `XLEN`    | Sign-extended target offset                |
| `target_o`    | `output`  | `XLEN`    | Computed target address with bit 0 cleared |
| `taken_o`     | `output`  | `1`       | Asserted for jumps or taken branches       |

#### Implementation Details
- `is_jump_i` is asserted for `JAL` and `JALR`, while `is_branch_i` is asserted for `BRANCH`.
- `cmp_a_i` and `cmp_b_i` are driven by forwarded `rs1` and `rs2` respectively.
- `base_i` selects forwarded `rs1` for `JALR`, and `pc_i` otherwise. `offset_i` is always driven by `imm_i`.
- The LSB of `target_o` is unconditionally cleared, as RISC-V always requires 16- or 32-bit aligned addresses.

## Verification
`nb64_exu_alu` and `nb64_exu_bu` are both verified independently against reference models in `core/sva/nb64_exu_alu_sva.sv` and `core/sva/nb64_exu_bu_sva.sv` respectively. As such, `core/sva/nb64_exu_sva.sv` focuses on top-level operand routing, result selection, and PC redirect gating across the following properties:

- The ALU and branch unit receive the properly forwarded and muxed operands.
- `result_o` correctly selects between `pc + imm`, `pc + 4`, and the ALU result.
- `pc_target_o` matches the branch unit target, and `pc_redirect_o` is masked to `0` whenever `valid_i` is deasserted.
