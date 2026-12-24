package nb64_pkg;
    localparam int XLEN = 64;

    // ================================================================
    // Instruction Opcodes
    // ================================================================

    typedef enum logic [6:0] {
        OP_LOAD     = 7'b0000011,
        OP_STORE    = 7'b0100011,
        OP_MADD     = 7'b1000011,
        OP_BRANCH   = 7'b1100011,
        OP_LOAD_FP  = 7'b0000111,
        OP_STORE_FP = 7'b0100111,
        OP_MSUB     = 7'b1000111,
        OP_JALR     = 7'b1100111,
        OP_CUSTOM0  = 7'b0001011,
        OP_CUSTOM1  = 7'b0101011,
        OP_NMSUB    = 7'b1001011,
        OP_RESERVED = 7'b1101011,
        OP_MISC_MEM = 7'b0001111,
        OP_AMO      = 7'b0101111,
        OP_NMADD    = 7'b1001111,
        OP_JAL      = 7'b1101111,
        OP_IMM      = 7'b0010011,
        OP_REG      = 7'b0110011,
        OP_FP       = 7'b1010011,
        OP_SYSTEM   = 7'b1110011,
        OP_AUIPC    = 7'b0010111,
        OP_LUI      = 7'b0110111,
        OP_V        = 7'b1010111,
        OP_VE       = 7'b1110111,
        OP_IMM_32   = 7'b0011011,
        OP_REG_32   = 7'b0111011,
        OP_CUSTOM2  = 7'b1011011,
        OP_CUSTOM3  = 7'b1111011
    } opcode_e;

    // ================================================================
    // Common Encodings
    // ================================================================

    // Encoding: {is_alt, funct3}
    typedef enum logic [3:0] {
        ALU_ADD  = 4'b0000,
        ALU_SUB  = 4'b1000,
        ALU_SLL  = 4'b0001,
        ALU_SRL  = 4'b0101,
        ALU_SRA  = 4'b1101,
        ALU_SLT  = 4'b0010,
        ALU_SLTU = 4'b0011,
        ALU_AND  = 4'b0111,
        ALU_OR   = 4'b0110,
        ALU_XOR  = 4'b0100
    } alu_op_e;

    // Encoding: {funct3}
    typedef enum logic [2:0] {
        BR_EQ  = 3'b000,
        BR_NE  = 3'b001,
        BR_LT  = 3'b100,
        BR_GE  = 3'b101,
        BR_LTU = 3'b110,
        BR_GEU = 3'b111
    } br_op_e;

    typedef enum logic [1:0] {
        FWD_NONE = 2'b00,
        FWD_MEM  = 2'b01,
        FWD_WB   = 2'b10
    } fwd_sel_e;

    // ================================================================
    // Unit Control
    // ================================================================

    typedef struct packed {
        alu_op_e alu_op;
        logic    is_word;
        logic    op2_is_imm;
        logic    is_auipc;
        logic    is_jump;
        logic    is_jalr;
        logic    is_branch;
        br_op_e  br_op;
    } exu_ctrl_t;

    typedef struct packed {
        logic       we;
        logic [4:0] waddr;
    } gpr_ctrl_t;
endpackage
