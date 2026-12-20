interface axi4_if #(
    parameter int AW   = 32,
    parameter int DW   = 32,
    parameter int IDW  = 4,
    parameter int AWUW = 1,
    parameter int WUW  = 1,
    parameter int BUW  = 1,
    parameter int ARUW = 1,
    parameter int RUW  = 1
)(
    input logic aclk,
    input logic aresetn
);
    logic [IDW-1:0]    awid;
    logic [AW-1:0]     awaddr;
    logic [7:0]        awlen;
    logic [2:0]        awsize;
    logic [1:0]        awburst;
    logic              awlock;
    logic [3:0]        awcache;
    logic [2:0]        awprot;
    logic [3:0]        awqos;
    logic [3:0]        awregion;
    logic [AWUW-1:0]   awuser;
    logic              awvalid;
    logic              awready;

    logic [DW-1:0]     wdata;
    logic [(DW/8)-1:0] wstrb;
    logic              wlast;
    logic [WUW-1:0]    wuser;
    logic              wvalid;
    logic              wready;

    logic [IDW-1:0]    bid;
    logic [1:0]        bresp;
    logic [BUW-1:0]    buser;
    logic              bvalid;
    logic              bready;

    logic [IDW-1:0]    arid;
    logic [AW-1:0]     araddr;
    logic [7:0]        arlen;
    logic [2:0]        arsize;
    logic [1:0]        arburst;
    logic              arlock;
    logic [3:0]        arcache;
    logic [2:0]        arprot;
    logic [3:0]        arqos;
    logic [3:0]        arregion;
    logic [ARUW-1:0]   aruser;
    logic              arvalid;
    logic              arready;

    logic [IDW-1:0]    rid;
    logic [DW-1:0]     rdata;
    logic [1:0]        rresp;
    logic              rlast;
    logic [RUW-1:0]    ruser;
    logic              rvalid;
    logic              rready;

    modport master (
        input aclk,
        input aresetn,

        output awid,
        output awaddr,
        output awlen,
        output awsize,
        output awburst,
        output awlock,
        output awcache,
        output awprot,
        output awqos,
        output awregion,
        output awuser,
        output awvalid,
        input  awready,

        output wdata,
        output wstrb,
        output wlast,
        output wuser,
        output wvalid,
        input  wready,

        input  bid,
        input  bresp,
        input  buser,
        input  bvalid,
        output bready,

        output arid,
        output araddr,
        output arlen,
        output arsize,
        output arburst,
        output arlock,
        output arcache,
        output arprot,
        output arqos,
        output arregion,
        output aruser,
        output arvalid,
        input  arready,

        input  rid,
        input  rdata,
        input  rresp,
        input  rlast,
        input  ruser,
        input  rvalid,
        output rready
    );

    modport slave (
        input aclk,
        input aresetn,

        input  awid,
        input  awaddr,
        input  awlen,
        input  awsize,
        input  awburst,
        input  awlock,
        input  awcache,
        input  awprot,
        input  awqos,
        input  awregion,
        input  awuser,
        input  awvalid,
        output awready,

        input  wdata,
        input  wstrb,
        input  wlast,
        input  wuser,
        input  wvalid,
        output wready,

        output bid,
        output bresp,
        output buser,
        output bvalid,
        input  bready,

        input  arid,
        input  araddr,
        input  arlen,
        input  arsize,
        input  arburst,
        input  arlock,
        input  arcache,
        input  arprot,
        input  arqos,
        input  arregion,
        input  aruser,
        input  arvalid,
        output arready,

        output rid,
        output rdata,
        output rresp,
        output rlast,
        output ruser,
        output rvalid,
        input  rready
    );
endinterface
