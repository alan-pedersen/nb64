# Instruction Decode Unit (`nb64_idu`)
`nb64_idu` implements the instruction decode stage of the CPU core. From the raw instruction, it produces the following:

- Source register 1 and 2 addresses routed to the GPR
- The sign-extended immediate used by various instructions
- Control packets for the core's functional units

## Interface
| Signal       | Direction | Width        | Description               |
| :---         | :---      | :---         | :---                      |
| `instr_i`    | `input`   | `32`         | Raw instruction           |
| `rs1_addr_o` | `output`  | `5`          | Source register 1 address |
| `rs2_addr_o` | `output`  | `5`          | Source register 2 address |
| `exu_ctrl_o` | `output`  | `exu_ctrl_t` | EXU control packet        |
| `gpr_ctrl_o` | `output`  | `gpr_ctrl_t` | GPR control packet        |
| `imm_o`      | `output`  | `XLEN`       | Sign-extended immediate   |

## Implementation Details
- The ALU opcode is encoded as `{is_alt, funct3}`, where `is_alt` represents alternating between `ADD`/`SUB` and `SRL`/`SRA` for the same `funct3`.
- The branch comparison opcode is encoded as `{funct3}`.
- All decoded fields default to zero and are considered invalid when unused by the instruction.
- Illegal instructions produce completely null payloads (i.e., all outputs are zero).

### Illegal Instruction Detection
| Opcode(s)                      | Instruction Legality                                                                               |
| :---                           | :---                                                                                                   |
| `OP_AUIPC`, `OP_LUI`, `OP_JAL` | Always legal                                                                                           |
| `OP_REG`                       | `funct7 == 7'b0000000` (`7'b0100000` for `SUB`, `SRA`)                                                 |
| `OP_REG_32`                    | `ADDW`/`SUBW` and shifts; `funct7 == 7'b0000000` (`7'b0100000` for `SUBW`, `SRAW`)                     |
| `OP_IMM`                       | For shifts, `funct7[6:1] == 6'b000000` (`6'b010000` for `SRAI`; `funct7[0]` is `shamt[5]`)             |
| `OP_IMM_32`                    | `ADDIW` and shifts; for shifts, `funct7 == 7'b0000000` (`7'b0100000` for `SRAIW`)                      |
| `OP_JALR`                      | `funct3 == 3'b000`                                                                                     |
| `OP_BRANCH`                    | `funct3` not in `{3'b010, 3'b011}`                                                                     |

## Verification
`nb64_idu` is formally verified using `core/sva/nb64_idu_sva.sv` across the following properties:

- Instructions assert the `is_*` control flags required by their opcode, such as `is_word`, `is_auipc`, and `is_branch`. Additionally, conditions on mutual exclusivity are asserted.
- `is_jalr` implies `is_jump`.
- `is_word` constrains `alu_op` to valid 32-bit operations.
- `is_branch` constrains `br_op` to valid branch comparisons.
- `is_auipc` requires that the LSB of the immediate `imm_o` be `0` to ensure that `pc + imm` matches the output of the branch unit, from which it is resolved.
- `rs1_addr_o` and `rs2_addr_o` are masked to `x0` when unused.
- `LUI` forces `rs1_addr_o` to `x0`, selects `ALU_ADD` with `op2_is_imm`, and chooses the U-type immediate, effectively computing `0 + imm` in the EXU.
- Branches do not write the register file.
- Illegal instructions squash all IDU outputs, thus delivering a null payload.
