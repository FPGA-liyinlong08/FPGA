
// Blackbox declaration for the Reconfigurable Partition
(* black_box *)
module rm_led_v1 (
    input  wire        s_axi_aclk,
    input  wire        s_axi_aresetn,
    input  wire [31:0] s_axi_araddr,
    input  wire        s_axi_arvalid,
    output wire        s_axi_arready,
    output wire [31:0] s_axi_rdata,
    output wire [1:0]  s_axi_rresp,
    output wire        s_axi_rvalid,
    input  wire        s_axi_rready,
    input  wire [31:0] s_axi_awaddr,
    input  wire        s_axi_awvalid,
    output wire        s_axi_awready,
    input  wire [31:0] s_axi_wdata,
    input  wire [3:0]  s_axi_wstrb,
    input  wire        s_axi_wvalid,
    output wire        s_axi_wready,
    output wire [1:0]  s_axi_bresp,
    output wire        s_axi_bvalid,
    input  wire        s_axi_bready,
    output wire [3:0]  led
);
endmodule

module top (
    input  wire        pcie_clk_clk_p,
    input  wire        pcie_clk_clk_n,
    input  wire        sys_rst_n,
    
    // PCIe MGT
    input  wire [7:0]  pcie_mgt_rxp,
    input  wire [7:0]  pcie_mgt_rxn,
    output wire [7:0]  pcie_mgt_txp,
    output wire [7:0]  pcie_mgt_txn,
    
    output wire [3:0]  led
);

    wire aclk;
    wire aresetn;
    
    // AXI-Lite for RP
    wire [31:0] s_axi_rp_awaddr;
    wire        s_axi_rp_awvalid;
    wire        s_axi_rp_awready;
    wire [31:0] s_axi_rp_wdata;
    wire [3:0]  s_axi_rp_wstrb;
    wire        s_axi_rp_wvalid;
    wire        s_axi_rp_wready;
    wire [1:0]  s_axi_rp_bresp;
    wire        s_axi_rp_bvalid;
    wire        s_axi_rp_bready;
    wire [31:0] s_axi_rp_araddr;
    wire        s_axi_rp_arvalid;
    wire        s_axi_rp_arready;
    wire [31:0] s_axi_rp_rdata;
    wire [1:0]  s_axi_rp_rresp;
    wire        s_axi_rp_rvalid;
    wire        s_axi_rp_rready;

    // Static Design (BD Wrapper)
    design_1_wrapper static_inst (
        .pcie_clk_clk_n(pcie_clk_clk_n),
        .pcie_clk_clk_p(pcie_clk_clk_p),
        .pcie_mgt_rxn(pcie_mgt_rxn),
        .pcie_mgt_rxp(pcie_mgt_rxp),
        .pcie_mgt_txn(pcie_mgt_txn),
        .pcie_mgt_txp(pcie_mgt_txp),
        .sys_rst_n(sys_rst_n),
        
        // Output clock/reset for RP
        .axi_aclk(aclk),
        .axi_aresetn(aresetn),
        
        // AXI-Lite Master to RP
        .m_axi_rp_araddr(s_axi_rp_araddr),
        .m_axi_rp_arready(s_axi_rp_arready),
        .m_axi_rp_arvalid(s_axi_rp_arvalid),
        .m_axi_rp_awaddr(s_axi_rp_awaddr),
        .m_axi_rp_awready(s_axi_rp_awready),
        .m_axi_rp_awvalid(s_axi_rp_awvalid),
        .m_axi_rp_bready(s_axi_rp_bready),
        .m_axi_rp_bresp(s_axi_rp_bresp),
        .m_axi_rp_bvalid(s_axi_rp_bvalid),
        .m_axi_rp_rdata(s_axi_rp_rdata),
        .m_axi_rp_rready(s_axi_rp_rready),
        .m_axi_rp_rresp(s_axi_rp_rresp),
        .m_axi_rp_rvalid(s_axi_rp_rvalid),
        .m_axi_rp_wdata(s_axi_rp_wdata),
        .m_axi_rp_wready(s_axi_rp_wready),
        .m_axi_rp_wstrb(s_axi_rp_wstrb),
        .m_axi_rp_wvalid(s_axi_rp_wvalid)
    );

    // Reconfigurable Partition (RP) Instance
    // This will be defined as a blackbox during static synthesis
    rm_led_v1 rp_inst (
        .s_axi_aclk(aclk),
        .s_axi_aresetn(aresetn),
        .s_axi_araddr(s_axi_rp_araddr),
        .s_axi_arready(s_axi_rp_arready),
        .s_axi_arvalid(s_axi_rp_arvalid),
        .s_axi_awaddr(s_axi_rp_awaddr),
        .s_axi_awready(s_axi_rp_awready),
        .s_axi_awvalid(s_axi_rp_awvalid),
        .s_axi_wdata(s_axi_rp_wdata),
        .s_axi_wstrb(s_axi_rp_wstrb),
        .s_axi_wvalid(s_axi_rp_wvalid),
        .s_axi_wready(s_axi_rp_wready),
        .s_axi_bready(s_axi_rp_bready),
        .s_axi_bresp(s_axi_rp_bresp),
        .s_axi_bvalid(s_axi_rp_bvalid),
        .s_axi_rdata(s_axi_rp_rdata),
        .s_axi_rready(s_axi_rp_rready),
        .s_axi_rresp(s_axi_rp_rresp),
        .s_axi_rvalid(s_axi_rp_rvalid),
        .led(led)
    );

endmodule
