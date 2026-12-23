interface apb4_if #(
    parameter int AW = 32,
    parameter int DW = 32
)(
    input logic pclk,
    input logic presetn
);
    logic [AW-1:0]     paddr;
    logic [2:0]        pprot;
    logic              psel;
    logic              penable;
    logic              pwrite;
    logic [DW-1:0]     pwdata;
    logic [(DW/8)-1:0] pstrb;

    logic              pready;
    logic [DW-1:0]     prdata;
    logic              pslverr;

    modport master (
        input  pclk,
        input  presetn,

        output paddr,
        output pprot,
        output psel,
        output penable,
        output pwrite,
        output pwdata,
        output pstrb,

        input  pready,
        input  prdata,
        input  pslverr
    );

    modport slave (
        input  pclk,
        input  presetn,

        input  paddr,
        input  pprot,
        input  psel,
        input  penable,
        input  pwrite,
        input  pwdata,
        input  pstrb,

        output pready,
        output prdata,
        output pslverr
    );
endinterface
