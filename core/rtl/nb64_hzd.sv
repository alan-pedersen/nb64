module nb64_hzd import nb64_pkg::*; (
    input  logic [4:0] id_rs1_addr_i,
    input  logic [4:0] id_rs2_addr_i,

    input  logic       ex_valid_i,
    input  gpr_ctrl_t  ex_gpr_ctrl_i,

    input  logic       mem_valid_i,
    input  gpr_ctrl_t  mem_gpr_ctrl_i,

    output fwd_sel_e   fwd_rs1_sel_o,
    output fwd_sel_e   fwd_rs2_sel_o
);
    logic ex_write;
    logic mem_write;

    assign ex_write  = ex_valid_i  && ex_gpr_ctrl_i.we  && (ex_gpr_ctrl_i.waddr  != 5'd0);
    assign mem_write = mem_valid_i && mem_gpr_ctrl_i.we && (mem_gpr_ctrl_i.waddr != 5'd0);

    always_comb begin
        if      (ex_write  && (ex_gpr_ctrl_i.waddr  == id_rs1_addr_i)) fwd_rs1_sel_o = FWD_MEM;
        else if (mem_write && (mem_gpr_ctrl_i.waddr == id_rs1_addr_i)) fwd_rs1_sel_o = FWD_WB;
        else                                                           fwd_rs1_sel_o = FWD_NONE;

        if      (ex_write  && (ex_gpr_ctrl_i.waddr  == id_rs2_addr_i)) fwd_rs2_sel_o = FWD_MEM;
        else if (mem_write && (mem_gpr_ctrl_i.waddr == id_rs2_addr_i)) fwd_rs2_sel_o = FWD_WB;
        else                                                           fwd_rs2_sel_o = FWD_NONE;
    end
endmodule
