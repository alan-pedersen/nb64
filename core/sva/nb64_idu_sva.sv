module nb64_idu_sva import nb64_pkg::*; (
    input logic [31:0]     instr_i,

    input logic [4:0]      rs1_addr_o,
    input logic [4:0]      rs2_addr_o,

    input logic [XLEN-1:0] imm_o,

    input exu_ctrl_t       exu_ctrl_o,
    input gpr_ctrl_t       gpr_ctrl_o,

    input opcode_e         opcode,

    input logic [XLEN-1:0] imm_u_type,

    input logic            illegal_instr
);
    // ================================================================
    // Validating Downstream Assumptions
    // ================================================================

    always_comb begin
        if (!illegal_instr) begin
            if (opcode inside {OP_REG_32, OP_IMM_32})      a_op_word:   assert final (exu_ctrl_o.is_word);
            if (opcode inside {OP_LUI, OP_IMM, OP_IMM_32}) a_op_imm:    assert final (exu_ctrl_o.op2_is_imm);
            if (opcode == OP_AUIPC)                        a_op_auipc:  assert final (exu_ctrl_o.is_auipc);
            if (opcode inside {OP_JAL, OP_JALR})           a_op_jump:   assert final (exu_ctrl_o.is_jump);
            if (opcode == OP_BRANCH)                       a_op_branch: assert final (exu_ctrl_o.is_branch);
        end
    end

    always_comb begin
        a_ex_sel_mutex: assert final ($onehot0({
            exu_ctrl_o.op2_is_imm,
            exu_ctrl_o.is_auipc,
            exu_ctrl_o.is_jump
        }));

        a_ctrl_flow_mutex: assert final ($onehot0({
            exu_ctrl_o.is_jump,
            exu_ctrl_o.is_branch
        }));

        if (exu_ctrl_o.is_jalr) begin
            a_jalr_jump: assert final (exu_ctrl_o.is_jump == 1'b1);
        end

        if (exu_ctrl_o.is_word) begin
            a_alu_word_op_valid: assert final (exu_ctrl_o.alu_op inside {
                ALU_ADD,
                ALU_SUB,
                ALU_SLL,
                ALU_SRL,
                ALU_SRA
            });
        end

        if (exu_ctrl_o.is_branch) begin
            a_bu_op_valid: assert final (exu_ctrl_o.br_op inside {
                BR_EQ,
                BR_NE,
                BR_LT,
                BR_GE,
                BR_LTU,
                BR_GEU
            });
        end

        if (exu_ctrl_o.is_auipc) begin
            a_auipc_imm_aligned: assert final (imm_o[0] == 1'b0);
        end
    end

    // ================================================================
    // Source Register Address Masking
    // ================================================================

    always_comb begin
        if (opcode inside {OP_AUIPC, OP_LUI, OP_JAL}) begin
            a_rs1_mask: assert final (rs1_addr_o == 5'd0);
        end

        if (opcode inside {OP_AUIPC, OP_LUI, OP_IMM, OP_IMM_32, OP_JAL, OP_JALR}) begin
            a_rs2_mask: assert final (rs2_addr_o == 5'd0);
        end
    end

    // ================================================================
    // Special Instructions
    // ================================================================

    always_comb begin
        if (opcode == OP_LUI) begin
            a_lui_rs1:   assert final (rs1_addr_o == 5'd0);
            a_lui_add:   assert final (exu_ctrl_o.alu_op == ALU_ADD);
            a_lui_imm:   assert final (exu_ctrl_o.op2_is_imm == 1'b1);
            a_lui_imm_u: assert final (imm_o == imm_u_type);
        end
    end

    always_comb begin
        if (opcode == OP_BRANCH) begin
            a_branch_no_write: assert final (gpr_ctrl_o.we == 1'b0);
        end
    end

    // ================================================================
    // Illegal Instructions
    // ================================================================

    always_comb begin
        if (illegal_instr) begin
            a_ill_op_rs1:    assert final (rs1_addr_o == 5'd0);
            a_ill_op_rs2:    assert final (rs2_addr_o == 5'd0);
            a_ill_op_gpr_we: assert final (gpr_ctrl_o.we == 1'b0);
            a_ill_op_flow:   assert final ({exu_ctrl_o.is_jump, exu_ctrl_o.is_branch} == 2'b00);
        end
    end
endmodule
