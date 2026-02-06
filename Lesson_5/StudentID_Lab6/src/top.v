
`include "../src/grayscale.v"
`include "../src/error_diffusion.v"

module top (
    input               clk,
    input               rst_n,		// negedge!
    output reg          gray_done,
    output reg          diff_done,

    output reg          rom_en,
    output reg  [17:0]  rom_addr,
    input       [23:0]  rom_data,

    output reg          ram_ren,
    output reg          ram_wen,
    output reg  [17:0]  ram_addr,
    output reg  [7:0]   ram_idata,
    input       [7:0]   ram_odata
);


endmodule
