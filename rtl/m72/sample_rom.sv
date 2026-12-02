module sample_rom #(
    parameter SS_IDX = -1
) (
    input clk,

    input [15:0] sample_addr_in,
    input [1:0] sample_addr_wr,

    output reg [7:0] sample_data,
    input sample_inc,

    // ioctl
    input clk_bram,
    input bram_wr,
    input [7:0] bram_data,
    input [19:0] bram_addr,
    input bram_cs,

    // External 512KB async SRAM interface
    output        sram_ceN,
    output        sram_weN,
    output        sram_oeN,
    output [1:0]  sram_writeMaskN,
    output [17:0] sram_address,
    input  [15:0] sram_dataIn,
    output [15:0] sram_dataOut,
    output        sram_dataDir,

    ssbus_if.slave ssbus
);

reg [17:0] sample_addr = 0;

wire wr_en = bram_cs & bram_wr;
assign sram_ceN        = 1'b0;
assign sram_weN        = ~wr_en;
assign sram_oeN        = wr_en;
assign sram_writeMaskN = wr_en ? (bram_addr[0] ? 2'b01 : 2'b10) : 2'b11;
assign sram_address    = wr_en ? {2'b00, bram_addr[16:1]} : {2'b00, sample_addr[16:1]};
assign sram_dataOut    = {bram_data, bram_data};
assign sram_dataDir    = wr_en;

always_ff @(posedge clk) begin
    if (!wr_en) begin
        sample_data <= sample_addr[0] ? sram_dataIn[15:8] : sram_dataIn[7:0];
    end
end

wire ss_wr = ssbus.access(SS_IDX) & ssbus.write;

always_ff @(posedge clk) begin
    if (sample_inc) sample_addr <= sample_addr + 18'd1;

    if (sample_addr_wr[0]) sample_addr[12:0] <= {sample_addr_in[7:0], 5'd0};
    if (sample_addr_wr[1]) sample_addr[17:13] <= sample_addr_in[12:8];

    if (ss_wr) begin
        if (~ssbus.addr[0]) sample_addr[15:0]  <= ssbus.data[15:0];
        else                sample_addr[17:16] <= ssbus.data[1:0];
    end
end

always_ff @(posedge clk) begin
    ssbus.setup(SS_IDX, 2, 1);

    if (ssbus.access(SS_IDX)) begin
        if (ssbus.write) begin
            ssbus.write_ack(SS_IDX);
        end else if (ssbus.read) begin
            if (~ssbus.addr[0]) ssbus.read_response(SS_IDX, { 48'd0, sample_addr[15:0] });
            else                ssbus.read_response(SS_IDX, { 62'd0, sample_addr[17:16] });
        end
    end
end

endmodule
