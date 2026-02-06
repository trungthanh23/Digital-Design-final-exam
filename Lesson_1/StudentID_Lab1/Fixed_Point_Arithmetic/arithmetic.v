module arithmetic
(
	input                    sel,
	input 		signed [7:0] x,
	input 		signed [7:0] x1,
	output 	reg signed [7:0] y,
	output  reg overflow
);
  	reg  [15:0] x_temp; 
  	wire [3:0]  y_point;
  	reg  [8:0]  y_temp;

  	assign y_point = x_temp[3:0];
	
	always @(*) begin
		if (!sel) begin
			y = x + x1;
          	overflow = (!x[7] & !x1[7] & y[7]) | (x[7] & x1[7] & !y[7]);
		end else begin
          x_temp = (x <<< 2) + (x <<< 1) + x;
          y_temp = x_temp >>> 4;
          y = (|y_point) ? y_temp + 1 : y_temp ;
		end
	end
endmodule