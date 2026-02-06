module grayscale(
  input      [ 1:0] mode,
  input      [23:0] color,
  output reg [ 7:0] gray
);
  parameter round_up = 2'b00;
  parameter round_down = 2'b01;
  parameter round_to_even = 2'b10;
  
  wire signed [11:0] gray_temp;
  wire [11:0] red_temp, blue_temp, green_temp;
  
  wire [7:0] red, blue, green;
  wire [7:0] gray_integ;
  wire [3:0] gray_point;

  assign gray_integ = gray_temp[11:4];
  assign gray_point = gray_temp[3:0];
  assign red = color[7:0];
  assign blue = color[23:16];
  assign green = color[15:8];

  assign red_temp = (red << 2) + red;
  assign blue_temp = (blue << 1);
  assign green_temp = (green << 3) + green;
  assign gray_temp = red_temp + blue_temp + green_temp;

  always @(*) begin
    case (mode)
      round_up:begin
        gray = (gray_point != 4'b0) ? gray_integ + 1 : gray_integ; 
      end
      round_down:begin
        gray = gray_integ;
      end
      round_to_even:begin
        if (gray_point > 4'b1000) begin
          gray = gray_integ + 1;
        end else if (gray_point < 4'b1000) begin
          gray = gray_integ;
        end else begin
          gray = gray_integ + gray_integ[0];
        end
      end 
      default: gray = gray_integ;
    endcase
  end

endmodule

