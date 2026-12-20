module nb64_idu import nb64_pkg::*; (
    input  logic [31:0]     instr_i,

    output logic [4:0]      rs1_addr_o,
    output logic [4:0]      rs2_addr_o,

    output logic [XLEN-1:0] imm_o,

    output exu_ctrl_t       exu_ctrl_o,
    output gpr_ctrl_t       gpr_ctrl_o
);
    // ================================================================
    // Instruction Fields and Predecode
    // ================================================================

    opcode_e    opcode;
    logic [2:0] funct3;
    logic [6:0] funct7;

    assign opcode = opcode_e'(instr_i[6:0]);
    assign funct3 = instr_i[14:12];
    assign funct7 = instr_i[31:25];

    localparam logic [2:0] F3_ADD = 3'b000; // funct3 for ADD, SUB
    localparam logic [2:0] F3_SLL = 3'b001; // funct3 for SLL
    localparam logic [2:0] F3_SR  = 3'b101; // funct3 for SRL, SRA

    logic is_alt_reg;
    logic is_alt_imm;
    logic f3_word;
    logic f3_add_sr;
    logic f3_shift;
    logic f6_reserved;
    logic f7_reserved;
    logic illegal_alt;

    assign is_alt_reg  = funct7[5];
    assign is_alt_imm  = (funct3 == F3_SR) && funct7[5];
    assign f3_word     = (funct3 inside {F3_ADD, F3_SLL, F3_SR});
    assign f3_add_sr   = (funct3 inside {F3_ADD, F3_SR});
    assign f3_shift    = (funct3 inside {F3_SLL, F3_SR});
    assign f6_reserved = ({funct7[6], funct7[4:1]} == 5'd0);
    assign f7_reserved = f6_reserved && !funct7[0];
    assign illegal_alt = funct7[5] && !f3_add_sr;

    logic [XLEN-1:0] imm_i_type;
    logic [XLEN-1:0] imm_s_type;
    logic [XLEN-1:0] imm_u_type;
    logic [XLEN-1:0] imm_b_type;
    logic [XLEN-1:0] imm_j_type;

	assign imm_i_type = {{(XLEN-12){instr_i[31]}}, instr_i[31:20]};
	assign imm_s_type = {{(XLEN-12){instr_i[31]}}, instr_i[31:25], instr_i[11:7]};
	assign imm_u_type = {{(XLEN-32){instr_i[31]}}, instr_i[31:12], 12'b0};
	assign imm_b_type = {{(XLEN-12){instr_i[31]}}, instr_i[7],     instr_i[30:25], instr_i[11:8],  1'b0};
	assign imm_j_type = {{(XLEN-20){instr_i[31]}}, instr_i[19:12], instr_i[20],    instr_i[30:21], 1'b0};

    // ================================================================
    // Source Register and Control Decode
    // ================================================================

    logic uses_rs1;
    logic uses_rs2;
    logic illegal_instr;

    assign rs1_addr_o = uses_rs1 ? instr_i[19:15] : 5'd0;
    assign rs2_addr_o = uses_rs2 ? instr_i[24:20] : 5'd0;

    always_comb begin
        uses_rs1      = 1'b0;
        uses_rs2      = 1'b0;
        imm_o         = '0;
        exu_ctrl_o    = '0;
        gpr_ctrl_o    = '0;
        illegal_instr = 1'b0;

        unique case (opcode)
            OP_AUIPC: begin
                imm_o               = imm_u_type;
                exu_ctrl_o.is_auipc = 1'b1;
                gpr_ctrl_o.we       = 1'b1;
                gpr_ctrl_o.waddr    = instr_i[11:7];
            end
            OP_LUI: begin
                imm_o                 = imm_u_type;
                exu_ctrl_o.alu_op     = ALU_ADD;
                exu_ctrl_o.op2_is_imm = 1'b1;
                gpr_ctrl_o.we         = 1'b1;
                gpr_ctrl_o.waddr      = instr_i[11:7];
            end
            OP_REG: begin
                uses_rs1          = 1'b1;
                uses_rs2          = 1'b1;
                exu_ctrl_o.alu_op = alu_op_e'({is_alt_reg, funct3});
                gpr_ctrl_o.we     = 1'b1;
                gpr_ctrl_o.waddr  = instr_i[11:7];
                illegal_instr     = !f7_reserved || illegal_alt;
            end
            OP_REG_32: begin
                uses_rs1           = 1'b1;
                uses_rs2           = 1'b1;
                exu_ctrl_o.alu_op  = alu_op_e'({is_alt_reg, funct3});
                exu_ctrl_o.is_word = 1'b1;
                gpr_ctrl_o.we      = 1'b1;
                gpr_ctrl_o.waddr   = instr_i[11:7];
                illegal_instr      = !f3_word || !f7_reserved || illegal_alt;
            end
            OP_IMM: begin
                uses_rs1              = 1'b1;
                imm_o                 = imm_i_type;
                exu_ctrl_o.alu_op     = alu_op_e'({is_alt_imm, funct3});
                exu_ctrl_o.op2_is_imm = 1'b1;
                gpr_ctrl_o.we         = 1'b1;
                gpr_ctrl_o.waddr      = instr_i[11:7];
                illegal_instr         = f3_shift && (!f6_reserved || illegal_alt);
            end
            OP_IMM_32: begin
                uses_rs1              = 1'b1;
                imm_o                 = imm_i_type;
                exu_ctrl_o.alu_op     = alu_op_e'({is_alt_imm, funct3});
                exu_ctrl_o.is_word    = 1'b1;
                exu_ctrl_o.op2_is_imm = 1'b1;
                gpr_ctrl_o.we         = 1'b1;
                gpr_ctrl_o.waddr      = instr_i[11:7];
                illegal_instr         = !f3_word || (f3_shift && (!f7_reserved || illegal_alt));
            end
            OP_JAL: begin
                imm_o              = imm_j_type;
                exu_ctrl_o.is_jump = 1'b1;
                gpr_ctrl_o.we      = 1'b1;
                gpr_ctrl_o.waddr   = instr_i[11:7];
            end
            OP_JALR: begin
                uses_rs1           = 1'b1;
                imm_o              = imm_i_type;
                exu_ctrl_o.is_jump = 1'b1;
                exu_ctrl_o.is_jalr = 1'b1;
                gpr_ctrl_o.we      = 1'b1;
                gpr_ctrl_o.waddr   = instr_i[11:7];
                illegal_instr      = (funct3 != 3'b000);
            end
            OP_BRANCH: begin
                uses_rs1             = 1'b1;
                uses_rs2             = 1'b1;
                imm_o                = imm_b_type;
                exu_ctrl_o.is_branch = 1'b1;
                exu_ctrl_o.br_op     = br_op_e'(funct3);
                illegal_instr        = (funct3 inside {3'b010, 3'b011});
            end
            default: begin
                illegal_instr = 1'b1;
            end
        endcase

        if (illegal_instr) begin
            uses_rs1   = 1'b0;
            uses_rs2   = 1'b0;
            imm_o      = '0;
            exu_ctrl_o = '0;
            gpr_ctrl_o = '0;
        end
    end
endmodule
