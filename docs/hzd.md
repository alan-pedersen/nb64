# Hazard Unit (`nb64_hzd`)
`nb64_hzd` implements the hazard unit for the CPU core. This unit controls EXU forwarding and distributes stall, flush, and kill signals to the pipeline registers and functional units.

## Interface
| Signal           | Direction | Width        | Description                                         |
| :---             | :---      | :---         | :---                                                |
| `id_rs1_addr_i`  | `input`   | `5`          | Source register 1 address for the instruction in ID |
| `id_rs2_addr_i`  | `input`   | `5`          | Source register 1 address for the instruction in ID |
| `ex_valid_i`     | `input`   | `1`          | Valid flag for the instruction in EX                |
| `ex_gpr_ctrl_i`  | `input`   | `gpr_ctrl_t` | GPR control packet for the instruction in EX        |
| `mem_valid_i`    | `input`   | `1`          | Valid flag for the instruction in MEM               |
| `mem_gpr_ctrl_i` | `input`   | `gpr_ctrl_t` | GPR control packet for the instruction in MEM       |
| `fwd_rs1_sel_o`  | `output`  | `2`          | Forwarding select for `rs1`                         |
| `fwd_rs2_sel_o`  | `output`  | `2`          | Forwarding select for `rs2`                         |

## Implementation Details
- Unlike typical textbook designs which compute forwarding signals in the EX stage, `nb64_hzd` computes them in the ID stage and registers them in `ID/EX`. This eliminates register comparisons from the EX stage and reduces the critical path, as forwarded data can be muxed directly from a flop.
- Forwarding works naturally with stalls and bubbles, assuming that `MEM/WB` is stalled and writeback is bubbled during multi-cycle EXU and LSU operations. Although this delays the producing instruction's retirement, dependent instructions retire after the same number of clock cycles. Thus, extra logic to avoid this behavior would provide no performance benefit.
