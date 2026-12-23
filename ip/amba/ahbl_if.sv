interface ahbl_if #(
    parameter int DW = 32
)(
    input logic hclk,
    input logic hresetn
);
    logic [31:0]   haddr;
    logic [2:0]    hburst;
    logic          hmastlock;
    logic [3:0]    hprot;
    logic [2:0]    hsize;
    logic [1:0]    htrans;
    logic [DW-1:0] hwdata;
    logic          hwrite;
    logic          hsel;      // Driven by Decoder

    logic [DW-1:0] hrdata;    // Driven by Slave and Multiplexor
    logic          hready;    // Driven by Slave and Multiplexor
    logic          hresp;     // Driven by Slave and Multiplexor
    logic          hreadyout; // Driven by Slave

    modport master (
        input  hclk,
        input  hresetn,

        output haddr,
        output hburst,
        output hmastlock,
        output hprot,
        output hsize,
        output htrans,
        output hwdata,
        output hwrite,

        input  hrdata,
        input  hready,
        input  hresp
    );

    modport slave (
        input  hclk,
        input  hresetn,

        input  hsel,
        input  haddr,
        input  hburst,
        input  hmastlock,
        input  hprot,
        input  hsize,
        input  htrans,
        input  hwdata,
        input  hwrite,
        input  hready,

        output hrdata,
        output hreadyout,
        output hresp
    );
endinterface
