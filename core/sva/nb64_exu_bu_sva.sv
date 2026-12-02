module nb64_exu_bu_sva import nb64_pkg::*; (
    input logic            is_jump_i,
    input logic            is_branch_i,
    input br_op_e          br_op_i,
    input logic [XLEN-1:0] cmp_a_i,
    input logic [XLEN-1:0] cmp_b_i,
    input logic [XLEN-1:0] base_i,
    input logic [XLEN-1:0] offset_i,
    input logic [XLEN-1:0] target_addr_o,
    input logic            taken_o
);
    // ================================================================
    // Reference Model
    // ================================================================

    logic            is_eq;
    logic            is_ne;
    logic            is_lt;
    logic            is_ge;
    logic            is_ltu;
    logic            is_geu;
    logic [XLEN-1:0] ref_target;

    assign is_eq      = (cmp_a_i == cmp_b_i);
    assign is_ne      = (cmp_a_i != cmp_b_i);
    assign is_lt      = ($signed(cmp_a_i) < $signed(cmp_b_i));
    assign is_ge      = ($signed(cmp_a_i) >= $signed(cmp_b_i));
    assign is_ltu     = (cmp_a_i < cmp_b_i);
    assign is_geu     = (cmp_a_i >= cmp_b_i);
    assign ref_target = (base_i + offset_i) & ~XLEN'(1);

    // ================================================================
    // Valid Control Assumptions
    // ================================================================

    always_comb begin
        asm_jump_branch_mutex: assume final ($onehot0({is_jump_i, is_branch_i}));

        if (is_branch_i) begin
            asm_valid_branch_op: assume final (
                br_op_i inside {
                    BR_EQ,
                    BR_NE,
                    BR_LT,
                    BR_GE,
                    BR_LTU,
                    BR_GEU
                }
            );
        end
    end

    // ================================================================
    // Assertions
    // ================================================================

    always_comb begin
        if (is_jump_i) begin
            a_jump: assert final (taken_o == 1'b1);
        end
        else if (is_branch_i) begin
            unique0 case (br_op_i)
                BR_EQ:  a_br_eq:  assert final (taken_o == is_eq);
                BR_NE:  a_br_ne:  assert final (taken_o == is_ne);
                BR_LT:  a_br_lt:  assert final (taken_o == is_lt);
                BR_GE:  a_br_ge:  assert final (taken_o == is_ge);
                BR_LTU: a_br_ltu: assert final (taken_o == is_ltu);
                BR_GEU: a_br_geu: assert final (taken_o == is_geu);
            endcase
        end
        else begin
            a_none: assert final (taken_o == 1'b0);
        end
    end

    always_comb begin
        a_target_addr: assert final (target_addr_o == ref_target);
    end
endmodule
