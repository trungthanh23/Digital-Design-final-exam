module error_diffusion
#(parameter Pixel_DataSize=8)
(
    input                               clk, 
    input                               rst, 
    input                               valid_i,
    input          [Pixel_DataSize-1:0] data_i,
    output  reg                         done,
    output  signed [Pixel_DataSize-1:0] result0,
    output  signed [Pixel_DataSize-1:0] result1,
    output  signed [Pixel_DataSize-1:0] result2,
    output  signed [Pixel_DataSize-1:0] result3,
    output  signed [Pixel_DataSize-1:0] result4
);

localparam CP   = 3'b000;
localparam RP   = 3'b001;
localparam LRP  = 3'b010;
localparam LCP  = 3'b011;
localparam LLP  = 3'b100;
localparam DONE = 3'b101;

reg         [2:0]                    cs, ns;
reg  signed [2*Pixel_DataSize-1:0]   ED;
reg  signed [2*Pixel_DataSize-1:0]   tmp_result1;
reg  signed [2*Pixel_DataSize-1:0]   tmp_result2;
reg  signed [2*Pixel_DataSize-1:0]   tmp_result3;
reg  signed [2*Pixel_DataSize-1:0]   tmp_result4;
reg  signed [2*Pixel_DataSize-1:0]	 ED_RP;
reg  signed [2*Pixel_DataSize-1:0]	 ED_LRP;
reg  signed [2*Pixel_DataSize-1:0]	 ED_LCP;
reg  signed [2*Pixel_DataSize-1:0]	 ED_LLP;


//---------------------------------------------------------------------
//        LOGIC & VARIABLES DECLARATION                            
//---------------------------------------------------------------------
reg signed [Pixel_DataSize-1:0] result [0:4]; // Result registers, do not modify
assign result0 = result[0]; // Register output, do not modify
assign result1 = result[1]; // Register output, do not modify
assign result2 = result[2]; // Register output, do not modify
assign result3 = result[3]; // Register output, do not modify
assign result4 = result[4]; // Register output, do not modify

always @(posedge clk or negedge rst) begin
    if (!rst) begin
        cs <= CP;
    end else begin
        cs <= ns;
    end
end

always @(*) begin
    ns = cs; 
    case (cs)
        CP: begin 
            if (valid_i) ns = RP; 
            else ns = CP; 
        end 
        RP:   ns = LRP;
        LRP:  ns = LCP;
        LCP:  ns = LLP;
        LLP:  ns = DONE;
        DONE: ns = CP; 
        default: ns = CP;
    endcase
end

always @(cs or data_i) begin
    done = 0;
    ED_RP = 0;
    ED_LRP = 0;
    ED_LCP = 0;
    ED_LLP = 0;

    case (cs)
        CP: begin
          if (valid_i) begin
            result[0] = ((data_i[7] == 1) & (|data_i[6:0]) ) ? 16'hFF: 16'h00;
            ED = data_i - result[0];
          end else begin
          end
        end
        RP: begin
          ED_RP = (ED <<2)  + (ED <<1) + ED;
          tmp_result1 = (data_i << 4) + ED_RP;

          if (tmp_result1[15]) begin
            result[1] = 0;
          end else if (tmp_result1[12] && |tmp_result1[11:4]) begin
            result[1] = 255;
          end else begin
            if (tmp_result1[3:0] >= 4'b1000) begin
              result[1] = tmp_result1[11:4] + 1;
            end else if (tmp_result1[3:0] < 4'b1000) begin
              result[1] = tmp_result1[11:4];
            end else begin
              result[1] = tmp_result1[11:4] + tmp_result1[4];
            end
          end
        end
        LRP: begin
          ED_LRP = ED;
          tmp_result2 = (data_i << 4) + ED_LRP;

          if (tmp_result2[15]) begin
            result[2] = 0;
          end else if (tmp_result2[12] && |tmp_result2[11:4]) begin
            result[2] = 255;
          end else begin
            if (tmp_result2[3:0] >= 4'b1000) begin
              result[2] = tmp_result2[11:4] + 1;
            end else if (tmp_result2[3:0] < 4'b1000) begin
              result[2] = tmp_result2[11:4];
            end else begin
              result[2] = tmp_result2[11:4] + tmp_result2[4];
            end
          end
        end
        LCP: begin
          ED_LCP = (ED <<2) + ED;
          tmp_result3 = (data_i << 4) + ED_LCP;

          if (tmp_result3[15]) begin
            result[3] = 0;
          end else if (tmp_result3[12] && |tmp_result3[11:4]) begin
            result[3] = 255;
          end else begin
            if (tmp_result3[3:0] >= 4'b1000) begin
              result[3] = tmp_result3[11:4] + 1;
            end else if (tmp_result3[3:0] < 4'b1000) begin
              result[3] = tmp_result3[11:4];
            end else begin
              result[3] = tmp_result3[11:4] + tmp_result3[4];
            end
          end
        end
        LLP: begin
          ED_LLP = (ED << 1) + ED;
          tmp_result4 = (data_i << 4) + ED_LLP;

          if (tmp_result4[15]) begin
            result[4] = 0;
          end else if (tmp_result4[12] && |tmp_result4[11:4]) begin
            result[4] = 255;
          end else begin
            if (tmp_result4[3:0] >= 4'b1000) begin
              result[4] = tmp_result4[11:4] + 1;
            end else if (tmp_result4[3:0] < 4'b1000) begin
              result[4] = tmp_result4[11:4];
            end else begin
              result[4] = tmp_result4[11:4] + tmp_result4[4];
            end
          end
        end
        DONE: done = 1;
        default: begin
            done = 0;
            ED_RP = 0;
            ED_LRP = 0;
            ED_LCP = 0;
            ED_LLP = 0;
            tmp_result1 = 0;
            tmp_result2 = 0;
            tmp_result3 = 0;
            tmp_result4 = 0;
        end
    endcase

end

endmodule