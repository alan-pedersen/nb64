module nb64_exu_alu import nb64_pkg::*; (
    input  alu_op_e         op_i,
    input  logic            is_word_i,
    input  logic [XLEN-1:0] src_a_i,
    input  logic [XLEN-1:0] src_b_i,
    output logic [XLEN-1:0] result_o
);
    logic [XLEN-1:0] raw_result;
    logic [XLEN-1:0] shift_src;
    logic [5:0]      shamt;
    logic            is_sra;

    assign is_sra = (op_i == ALU_SRA);

    always_comb begin
        shift_src = src_a_i;
        shamt     = src_b_i[5:0];

        if (is_word_i) begin
            shift_src[63:32] = {32{src_a_i[31] & is_sra}};
            shamt[5]         = 1'b0;
        end
    end

    always_comb begin
        unique case (op_i)
            ALU_ADD:  raw_result = src_a_i + src_b_i;
            ALU_SUB:  raw_result = src_a_i - src_b_i;
            ALU_SLL:  raw_result = shift_src << shamt;
            ALU_SRL:  raw_result = shift_src >> shamt;
            ALU_SRA:  raw_result = $signed(shift_src) >>> shamt;
            ALU_SLT:  raw_result = XLEN'($signed(src_a_i) < $signed(src_b_i));
            ALU_SLTU: raw_result = XLEN'(src_a_i < src_b_i);
            ALU_AND:  raw_result = src_a_i & src_b_i;
            ALU_OR:   raw_result = src_a_i | src_b_i;
            ALU_XOR:  raw_result = src_a_i ^ src_b_i;
            default:  raw_result = '0;
        endcase
    end

    always_comb begin
        if (is_word_i) result_o = {{32{raw_result[31]}}, raw_result[31:0]};
        else           result_o = raw_result;
    end
endmodule
