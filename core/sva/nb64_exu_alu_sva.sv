module nb64_exu_alu_sva import nb64_pkg::*; (
    input alu_op_e         op_i,
    input logic            is_word_i,
    input logic [XLEN-1:0] src_a_i,
    input logic [XLEN-1:0] src_b_i,
    input logic [XLEN-1:0] result_o
);
    // ================================================================
    // Reference Model
    // ================================================================

    logic [63:0] add_result;
    logic [63:0] sub_result;
    logic [63:0] sll_result;
    logic [63:0] srl_result;
    logic [63:0] sra_result;
    logic [63:0] slt_result;
    logic [63:0] sltu_result;
    logic [63:0] and_result;
    logic [63:0] or_result;
    logic [63:0] xor_result;

    logic [31:0] add_w_result;
    logic [31:0] sub_w_result;
    logic [31:0] sll_w_result;
    logic [31:0] srl_w_result;
    logic [31:0] sra_w_result;

    assign add_result   = src_a_i + src_b_i;
    assign sub_result   = src_a_i - src_b_i;
    assign sll_result   = src_a_i << src_b_i[5:0];
    assign srl_result   = src_a_i >> src_b_i[5:0];
    assign sra_result   = $signed(src_a_i) >>> src_b_i[5:0];
    assign slt_result   = 64'($signed(src_a_i) < $signed(src_b_i));
    assign sltu_result  = 64'(src_a_i < src_b_i);
    assign and_result   = src_a_i & src_b_i;
    assign or_result    = src_a_i | src_b_i;
    assign xor_result   = src_a_i ^ src_b_i;

    assign add_w_result = src_a_i[31:0] + src_b_i[31:0];
    assign sub_w_result = src_a_i[31:0] - src_b_i[31:0];
    assign sll_w_result = src_a_i[31:0] << src_b_i[4:0];
    assign srl_w_result = src_a_i[31:0] >> src_b_i[4:0];
    assign sra_w_result = $signed(src_a_i[31:0]) >>> src_b_i[4:0];

    // ================================================================
    // Valid Opcode Assumptions
    // ================================================================

    always_comb begin
        if (is_word_i) begin
            asm_valid_word_op: assume final (
                op_i inside {
                    ALU_ADD,
                    ALU_SUB,
                    ALU_SLL,
                    ALU_SRL,
                    ALU_SRA
                }
            );
        end
        else begin
            asm_valid_op: assume final (
                op_i inside {
                    ALU_ADD,
                    ALU_SUB,
                    ALU_SLL,
                    ALU_SRL,
                    ALU_SRA,
                    ALU_SLT,
                    ALU_SLTU,
                    ALU_AND,
                    ALU_OR,
                    ALU_XOR
                }
            );
        end
    end

    // ================================================================
    // Result Equivalence Assertions
    // ================================================================

    always_comb begin
        if (is_word_i) begin
            unique0 case (op_i)
                ALU_ADD: a_add_w: assert final (result_o == {{32{add_w_result[31]}}, add_w_result});
                ALU_SUB: a_sub_w: assert final (result_o == {{32{sub_w_result[31]}}, sub_w_result});
                ALU_SLL: a_sll_w: assert final (result_o == {{32{sll_w_result[31]}}, sll_w_result});
                ALU_SRL: a_srl_w: assert final (result_o == {{32{srl_w_result[31]}}, srl_w_result});
                ALU_SRA: a_sra_w: assert final (result_o == {{32{sra_w_result[31]}}, sra_w_result});
            endcase
        end
        else begin
            unique0 case (op_i)
                ALU_ADD:  a_add:  assert final (result_o == add_result);
                ALU_SUB:  a_sub:  assert final (result_o == sub_result);
                ALU_SLL:  a_sll:  assert final (result_o == sll_result);
                ALU_SRL:  a_srl:  assert final (result_o == srl_result);
                ALU_SRA:  a_sra:  assert final (result_o == sra_result);
                ALU_SLT:  a_slt:  assert final (result_o == slt_result);
                ALU_SLTU: a_sltu: assert final (result_o == sltu_result);
                ALU_AND:  a_and:  assert final (result_o == and_result);
                ALU_OR:   a_or:   assert final (result_o == or_result);
                ALU_XOR:  a_xor:  assert final (result_o == xor_result);
            endcase
        end
    end
endmodule
