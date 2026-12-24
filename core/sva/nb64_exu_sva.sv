module nb64_exu_sva import nb64_pkg::*; (
    input logic            valid_i,
    input exu_ctrl_t       ctrl_i,

    input logic [XLEN-1:0] pc_i,
    input logic [XLEN-1:0] imm_i,
    input logic [XLEN-1:0] rs1_data_i,
    input logic [XLEN-1:0] rs2_data_i,

    input fwd_sel_e        fwd_rs1_sel_i,
    input fwd_sel_e        fwd_rs2_sel_i,
    input logic [XLEN-1:0] fwd_ex_mem_data_i,
    input logic [XLEN-1:0] fwd_mem_wb_data_i,

    input logic [XLEN-1:0] result_o,
    input logic [XLEN-1:0] pc_target_o,
    input logic            pc_redirect_o,

    input logic [XLEN-1:0] alu_src_a,
    input logic [XLEN-1:0] alu_src_b,
    input logic [XLEN-1:0] alu_result,

    input logic [XLEN-1:0] bu_cmp_a,
    input logic [XLEN-1:0] bu_cmp_b,
    input logic [XLEN-1:0] bu_base,
    input logic [XLEN-1:0] bu_offset,
    input logic [XLEN-1:0] bu_target,
    input logic            bu_taken
);
    // ================================================================
    // Control Assumptions
    // ================================================================

    always_comb begin
        asm_ctrl_mutex: assume final ($onehot0({
            ctrl_i.op2_is_imm, ctrl_i.is_auipc, ctrl_i.is_jump
        }));

        if (ctrl_i.is_auipc) begin
            asm_auipc_aligned: assume final ({pc_i[0], imm_i[0]} == 2'b00);
        end

        if (ctrl_i.is_jalr) begin
            asm_jalr_jump: assume final (ctrl_i.is_jump);
        end
    end

    // ================================================================
    // Expected Forwarded Operands
    // ================================================================

    logic [XLEN-1:0] exp_rs1;
    logic [XLEN-1:0] exp_rs2;

    always_comb begin
        unique case (fwd_rs1_sel_i)
            FWD_MEM:   exp_rs1 = fwd_ex_mem_data_i;
            FWD_WB:    exp_rs1 = fwd_mem_wb_data_i;
            default:   exp_rs1 = rs1_data_i;
        endcase

        unique case (fwd_rs2_sel_i)
            FWD_MEM:   exp_rs2 = fwd_ex_mem_data_i;
            FWD_WB:    exp_rs2 = fwd_mem_wb_data_i;
            default:   exp_rs2 = rs2_data_i;
        endcase
    end

    // ================================================================
    // Operand Routing
    // ================================================================

    always_comb begin
        a_alu_src_a: assert final (alu_src_a == exp_rs1);
        a_alu_src_b: assert final (alu_src_b == (ctrl_i.op2_is_imm ? imm_i : exp_rs2));

        a_bu_cmp_a:  assert final (bu_cmp_a  == exp_rs1);
        a_bu_cmp_b:  assert final (bu_cmp_b  == exp_rs2);
        a_bu_base:   assert final (bu_base   == (ctrl_i.is_jalr ? exp_rs1 : pc_i));
        a_bu_offset: assert final (bu_offset == imm_i);
    end

    // ================================================================
    // Result Selection and Gating
    // ================================================================

    always_comb begin
        if      (ctrl_i.is_auipc) a_result_auipc: assert final (result_o == (pc_i + imm_i));
        else if (ctrl_i.is_jump)  a_result_jump:  assert final (result_o == (pc_i + XLEN'(4)));
        else                      a_result_alu:   assert final (result_o == alu_result);
    end

    always_comb begin
        a_pc_target: assert final (pc_target_o == bu_target);

        if (valid_i) a_redirect_valid:   assert final (pc_redirect_o == bu_taken);
        else         a_redirect_invalid: assert final (pc_redirect_o == 1'b0);
    end
endmodule
