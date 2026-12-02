module nb64_exu_bu import nb64_pkg::*; (
    input  logic            is_jump_i,
    input  logic            is_branch_i,
    input  br_op_e          br_op_i,
    input  logic [XLEN-1:0] cmp_a_i,
    input  logic [XLEN-1:0] cmp_b_i,
    input  logic [XLEN-1:0] base_i,
    input  logic [XLEN-1:0] offset_i,
    output logic [XLEN-1:0] target_addr_o,
    output logic            taken_o
);
    logic is_eq;
    logic is_lt;
    logic is_ltu;
    logic branch_cond;

    assign is_eq  = (cmp_a_i == cmp_b_i);
    assign is_lt  = ($signed(cmp_a_i) < $signed(cmp_b_i));
    assign is_ltu = (cmp_a_i < cmp_b_i);

    always_comb begin
        unique case (br_op_i)
            BR_EQ:   branch_cond = is_eq;
            BR_NE:   branch_cond = !is_eq;
            BR_LT:   branch_cond = is_lt;
            BR_GE:   branch_cond = !is_lt;
            BR_LTU:  branch_cond = is_ltu;
            BR_GEU:  branch_cond = !is_ltu;
            default: branch_cond = 1'b0;
        endcase
    end

    assign taken_o       = is_jump_i || (is_branch_i && branch_cond);
    assign target_addr_o = (base_i + offset_i) & ~XLEN'(1);
endmodule
