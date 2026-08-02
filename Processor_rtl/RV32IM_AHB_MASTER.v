

`timescale 1ns/1ps

module RV32IM_AHB_MASTER(
    input  wire        HCLK,
    input  wire        HRESETn,

    output wire [31:0] HADDR,
    output wire [1:0]  HTRANS,
    output wire        HWRITE,
    output wire [2:0]  HSIZE,
    output wire [31:0] HWDATA,

    input  wire [31:0] HRDATA,
    input  wire        HREADY,
    input  wire        HRESP,
    input  wire        EXT_IRQ
);

// ── CPU internal signals ──────────────────────────────────────────
wire [31:0] INST_MEM_ADDRESS;
wire        INST_MEM_READ;
wire [31:0] DATA_MEM_ADDRESS;
wire [31:0] DATA_MEM_WRITEDATA;
wire        DATA_MEM_READ;
wire        DATA_MEM_WRITE;

// wire data_access = DATA_MEM_READ || DATA_MEM_WRITE;
wire data_access = (DATA_MEM_READ === 1'b1) || (DATA_MEM_WRITE === 1'b1);

// ── Bus Phase FSM ─────────────────────────────────────────────────
//  BUS_IFETCH : Normal instruction fetch on the bus
//  BUS_DATA   : Data access (load/store) on the bus
//  BUS_REFETCH: Re-fetch instruction after data access completed
localparam [1:0] BUS_IFETCH  = 2'd0,
                 BUS_DATA    = 2'd1,
                 BUS_REFETCH = 2'd2;

reg [1:0] bus_phase;

// Latched data access request (captured when data_access pulses)
reg        req_read;
reg        req_write;
reg [31:0] req_addr;
reg [31:0] req_wdata;
reg [31:0] saved_rdata;    // Load result saved here
reg        refetch_active; // True once the refetch MC operation has started

always @(posedge HCLK or negedge HRESETn) begin
    if (!HRESETn) begin
        bus_phase      <= BUS_IFETCH;
        req_read       <= 1'b0;
        req_write      <= 1'b0;
        req_addr       <= 32'd0;
        req_wdata      <= 32'd0;
        saved_rdata    <= 32'd0;
        refetch_active <= 1'b0;
    end else begin
        case (bus_phase)

            BUS_IFETCH: begin
                refetch_active <= 1'b0;
                // When a data access appears in stage 3, latch it
                // and switch to data phase
                if (data_access) begin
                    req_read  <= DATA_MEM_READ;
                    req_write <= DATA_MEM_WRITE;
                    req_addr  <= DATA_MEM_ADDRESS;
                    req_wdata <= DATA_MEM_WRITEDATA;
                    bus_phase <= BUS_DATA;
                end
            end

            BUS_DATA: begin
                if (HREADY) begin
                    // Data access complete
                    if (req_read)
                        saved_rdata <= HRDATA;
                    bus_phase      <= BUS_REFETCH;
                    refetch_active <= 1'b0;
                end
            end

            BUS_REFETCH: begin
                // Wait for MC to start processing the refetch (HREADY drops to 0)
                // then wait for it to complete (HREADY returns to 1)
                if (!refetch_active) begin
                    if (!HREADY)
                        refetch_active <= 1'b1; // MC started the refetch
                end else begin
                    if (HREADY)
                        bus_phase <= BUS_IFETCH; // Refetch done
                end
            end

        endcase
    end
end

// ── CPU stall logic ───────────────────────────────────────────────
// Stall the CPU:
//  IFETCH  : when HREADY=0 (fetch in progress) OR data_access pending
//  DATA    : always (data access in progress)
//  REFETCH : always until refetch completes
reg stall_reg;
always @(*) begin
    if (bus_phase == BUS_IFETCH) begin
        if (HREADY == 1'b0 || data_access == 1'b1)
            stall_reg = 1'b1;
        else
            stall_reg = 1'b0;
    end
    else if (bus_phase == BUS_DATA) begin
        stall_reg = 1'b1;
    end
    else if (bus_phase == BUS_REFETCH) begin
        if (refetch_active == 1'b1 && HREADY == 1'b1)
            stall_reg = 1'b0;
        else
            stall_reg = 1'b1;
    end
    else begin
        stall_reg = 1'b1;
    end
end
wire cpu_stall = stall_reg;

// ── Data to CPU ───────────────────────────────────────────────────
// Instruction data: valid when the bus is doing an instruction fetch and HREADY=1
wire [31:0] inst_to_cpu =  ((bus_phase == BUS_IFETCH && data_access == 1'b0) ||
                             bus_phase == BUS_REFETCH) ? HRDATA : 32'd0;
// Load data: from saved register
wire [31:0] data_to_cpu = req_read ? saved_rdata : 32'd0;

// ── CPU instance ──────────────────────────────────────────────────
RV32IM_top_module cpu (
    .RESET(~HRESETn),
    .CLK(HCLK),
    .BUSY_WAIT(cpu_stall),
    .EXT_IRQ(EXT_IRQ),

    .INST_MEM_READDATA(inst_to_cpu),
    .INST_MEM_ADDRESS(INST_MEM_ADDRESS),
    .INST_MEM_READ(INST_MEM_READ),

    .DATA_MEM_READDATA(data_to_cpu),
    .DATA_MEM_WRITEDATA(DATA_MEM_WRITEDATA),
    .DATA_MEM_ADDRESS(DATA_MEM_ADDRESS),
    .DATA_MEM_READ(DATA_MEM_READ),
    .DATA_MEM_WRITE(DATA_MEM_WRITE)
);

// ── Bus signal muxing ─────────────────────────────────────────────
reg [31:0] haddr_reg;
reg        hwrite_reg;
reg [31:0] hwdata_reg;

always @(*) begin
    if (bus_phase == BUS_DATA) begin
        haddr_reg  = req_addr;
        hwrite_reg = req_write;
        hwdata_reg = req_wdata;
    end else begin
        haddr_reg  = INST_MEM_ADDRESS;
        hwrite_reg = 1'b0;
        hwdata_reg = 32'd0;
    end
end

assign HADDR  = haddr_reg;
assign HWRITE = hwrite_reg;
assign HWDATA = hwdata_reg;
assign HSIZE  = 3'b010;

reg [1:0] htrans_reg;
always @(*) begin
    if (bus_phase == BUS_DATA)
        htrans_reg = 2'b10;
    else if (bus_phase == BUS_REFETCH && refetch_active == 1'b0)
        htrans_reg = 2'b10;
    else if (bus_phase == BUS_IFETCH && INST_MEM_READ == 1'b1 && data_access == 1'b0)
        htrans_reg = 2'b10;
    else
        htrans_reg = 2'b00;
end
assign HTRANS = htrans_reg;



endmodule