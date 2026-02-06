module error_diffsion
#(parameter Pixel_DataSize=8)
(
    input                           clk,
    input                           rst_n,
    input                           valid_i,
    input   [Pixel_DataSize-1:0]    data_i,
    output                          done,
    output  [Pixel_DataSize-1:0]    result0,
    output  [Pixel_DataSize-1:0]    result1,
    output  [Pixel_DataSize-1:0]    result2,
    output  [Pixel_DataSize-1:0]    result3,
    output  [Pixel_DataSize-1:0]    result4
);

 
endmodule

