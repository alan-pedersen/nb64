module nb64_exu import nb64_pkg::*; (
    input  logic            valid_i,
    input  exu_ctrl_t       ctrl_i,

    input  logic [XLEN-1:0] pc_i,
    input  logic [XLEN-1:0] imm_i,
    input  logic [XLEN-1:0] rs1_data_i,
    input  logic [XLEN-1:0] rs2_data_i,

    input  fwd_sel_e        fwd_rs1_sel_i,
    input  fwd_sel_e        fwd_rs2_sel_i,
    input  logic [XLEN-1:0] fwd_ex_mem_data_i,
    input  logic [XLEN-1:0] fwd_mem_wb_data_i,

    output logic [XLEN-1:0] result_o,
    output logic [XLEN-1:0] pc_target_o,
    output logic            pc_redirect_o
);
    // ================================================================
    // Source Register Forwarding
    // ================================================================

    logic [XLEN-1:0] fwd_rs1;
    logic [XLEN-1:0] fwd_rs2;

    always_comb begin
        unique case (fwd_rs1_sel_i)
            FWD_MEM:   fwd_rs1 = fwd_ex_mem_data_i;
            FWD_WB:    fwd_rs1 = fwd_mem_wb_data_i;
            default:   fwd_rs1 = rs1_data_i;
        endcase

        unique case (fwd_rs2_sel_i)
            FWD_MEM:   fwd_rs2 = fwd_ex_mem_data_i;
            FWD_WB:    fwd_rs2 = fwd_mem_wb_data_i;
            default:   fwd_rs2 = rs2_data_i;
        endcase
    end

    // ================================================================
    // ALU
    // ================================================================

    logic [XLEN-1:0] alu_src_a;
    logic [XLEN-1:0] alu_src_b;
    logic [XLEN-1:0] alu_result;

    assign alu_src_a = fwd_rs1;
    assign alu_src_b = ctrl_i.op2_is_imm ? imm_i : fwd_rs2;

    nb64_exu_alu u_alu (
        .op_i      (ctrl_i.alu_op),
        .is_word_i (ctrl_i.is_word),
        .src_a_i   (alu_src_a),
        .src_b_i   (alu_src_b),
        .result_o  (alu_result)
    );

    // ================================================================
    // Branch Unit
    // ================================================================

    logic [XLEN-1:0] bu_base;
    logic [XLEN-1:0] bu_target;
    logic            bu_taken;
    logic [XLEN-1:0] pc_plus_4;

    assign bu_base   = ctrl_i.is_jalr ? fwd_rs1 : pc_i;
    assign pc_plus_4 = pc_i + XLEN'(4);

    nb64_exu_bu u_bu (
        .is_jump_i   (ctrl_i.is_jump),
        .is_branch_i (ctrl_i.is_branch),
        .br_op_i     (ctrl_i.br_op),
        .cmp_a_i     (fwd_rs1),
        .cmp_b_i     (fwd_rs2),
        .base_i      (bu_base),
        .offset_i    (imm_i),
        .target_o    (bu_target),
        .taken_o     (bu_taken)
    );

    assign pc_target_o   = bu_target;
    assign pc_redirect_o = valid_i && bu_taken;

    // ================================================================
    // Result Select
    // ================================================================

    always_comb begin
        if      (ctrl_i.is_auipc) result_o = bu_target;
        else if (ctrl_i.is_jump)  result_o = pc_plus_4;
        else                      result_o = alu_result;
    end
endmodule
