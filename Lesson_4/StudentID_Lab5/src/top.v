
`include "/home/thanhtrung/Code/Learn/Verilog/Test_TKS/Lesson_4/StudentID_Lab5/src/grayscale.v"


module top (
    input            clk,
    input            rst_n,		// negedge!
    output           gray_done,
    //output reg          diff_done,

    output           rom_en,
    output   [17:0]  rom_addr,
    input    [23:0]  rom_data,

    output           ram_ren,
    output           ram_wen,
    output   [17:0]  ram_addr,
    output   [7:0]   ram_idata
);

grayscale gray (
    .color(rom_data),
    .gray(ram_idata)
);
controller control (
    .clk(clk),
    .rst_n(rst_n),
    .gray_done(gray_done),
    .rom_en(rom_en),
    .rom_addr(rom_addr),
    .ram_ren(ram_ren),
    .ram_wen(ram_wen),
    .ram_addr(ram_addr)
);



endmodule
