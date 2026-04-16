module rm_led_v1 #(
    parameter VERSION = 32'h0000_0001
)(
    input  wire        s_axi_aclk,
    input  wire        s_axi_aresetn,
    
    // AXI-Lite Slave Interface
    input  wire [31:0] s_axi_araddr,
    input  wire        s_axi_arvalid,
    output wire        s_axi_arready,
    output reg  [31:0] s_axi_rdata,
    output wire [1:0]  s_axi_rresp,
    output reg         s_axi_rvalid,
    input  wire        s_axi_rready,
    
    // Unused Write channels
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

    output reg  [3:0]  led
);

    reg aw_en;
    reg w_en;
    reg bvalid_reg;
    reg arready_reg;

    assign s_axi_awready = aw_en;
    assign s_axi_wready  = w_en;
    assign s_axi_bresp   = 2'b00;
    assign s_axi_bvalid  = bvalid_reg;
    assign s_axi_arready = arready_reg;
    assign s_axi_rresp   = 2'b00;

    // AXI-Lite Write Dummy Sink Logic
    always @(posedge s_axi_aclk) begin
        if (!s_axi_aresetn) begin
            aw_en <= 1'b1;
            w_en  <= 1'b1;
            bvalid_reg <= 1'b0;
        end else begin
            if (aw_en && s_axi_awvalid) aw_en <= 1'b0;
            if (w_en && s_axi_wvalid)   w_en <= 1'b0;
            
            if (!aw_en && !w_en && !bvalid_reg) begin
                bvalid_reg <= 1'b1;
            end else if (bvalid_reg && s_axi_bready) begin
                bvalid_reg <= 1'b0;
                aw_en <= 1'b1;
                w_en  <= 1'b1;
            end
        end
    end

    // AXI-Lite Read Logic
    always @(posedge s_axi_aclk) begin
        if (!s_axi_aresetn) begin
            s_axi_rdata  <= 32'h0;
            s_axi_rvalid <= 1'b0;
            arready_reg  <= 1'b1;
        end else begin
            if (arready_reg && s_axi_arvalid) begin
                arready_reg  <= 1'b0;
                s_axi_rvalid <= 1'b1;
                if (s_axi_araddr[11:0] == 12'h0)
                    s_axi_rdata <= VERSION;
                else
                    s_axi_rdata <= 32'hDEADBEEF;
            end else if (s_axi_rvalid && s_axi_rready) begin
                s_axi_rvalid <= 1'b0;
                arready_reg  <= 1'b1;
            end
        end
    end

    // LED Logic: Running Light (RM_A)
    reg [23:0] counter;
    reg [1:0]  shift_reg;
    
    always @(posedge s_axi_aclk) begin
        if (!s_axi_aresetn) begin
            counter   <= 0;
            shift_reg <= 0;
            led       <= 4'b0001;
        end else begin
            counter <= counter + 1;
            if (counter == 24'hFFFFFF) begin
                shift_reg <= shift_reg + 1;
                case (shift_reg)
                    2'b00: led <= 4'b0001;
                    2'b01: led <= 4'b0010;
                    2'b10: led <= 4'b0100;
                    2'b11: led <= 4'b1000;
                endcase
            end
        end
    end

endmodule
