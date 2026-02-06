`timescale 1ns/10ps
`define INTERVAL 20
`define CYCLE 20
`define ADDITION_TEST 1
`define MULTIPLICATION_TEST 1
`include "arithmetic.v"
module tb;
	reg signed [7:0] pattern [0:4];
	reg signed [7:0] golden [0:4];
	reg signed [7:0] answer;
	integer err;
	reg overflow_ans;
	reg [1:0] patternX, patternX1;

	reg sel;
	reg signed [7:0] x;
	reg signed [7:0] x1;
	wire signed [7:0] y;
	wire overflow;
	
	integer i, j;
	arithmetic dut(
		.sel(sel),
		.x(x),
		.x1(x1),
		.y(y),
		.overflow(overflow)
	);
	
	// Start simulation
`ifdef ADDITION_TEST
	initial begin
    	err = 0; answer = 0; patternX = 2'b0; patternX1 = 2'b0; overflow_ans = 1'b0;
    	sel = 1'b0;
    	# (`CYCLE);

    for (i = 0; i < 4; i=i+1) begin
        for (j = 0; j < 4; j=j+1) begin
            // feed input
            x = {4{patternX}};
            x1 = {4{patternX1}};
            # (`CYCLE/2);

            // check answer
            answer = x + x1;
            if (x[7] == x1[7] && x[7] != answer[7]) overflow_ans = 1'b1;
            else overflow_ans = 1'b0;
            
            if(answer === y && overflow_ans === overflow) begin
                // do nothing!
            end
            else begin
                err = err + 1;
                $display("The correct answer is A+B = %b.%b + %b.%b = %b.%b, overflow = %b", x[7:4],x[3:0], x1[7:4],x1[3:0], answer[7:4],answer[3:0], overflow_ans);
                $display("Error: Your answer is A+B = %b.%b + %b.%b = %b.%b, overflow = %b,",x[7:4],x[3:0], x1[7:4],x1[3:0], y[7:4],y[3:0], overflow);
                $display("---------------------------------------------------------------------------------\n");
            end
            # (`CYCLE/2);
            patternX1 = patternX1 + 1;
        end
        patternX = patternX + 1;
    end
    
    # (`CYCLE/2);
    x = 8'hFF;
    x1 = 114;
    answer = x + x1;
    if (x[7] == x1[7] && x[7] != answer[7]) overflow_ans = 1'b1;
    else overflow_ans = 1'b0;
    # (`CYCLE/2);
    if(answer === y && overflow_ans === overflow) begin
        // do nothing!
    end
    else begin
        err = err + 1;
		$display("The correct answer is A+B = %b.%b + %b.%b = %b.%b, overflow = %b", x[7:4],x[3:0], x1[7:4],x1[3:0], answer[7:4],answer[3:0], overflow_ans);
        $display("Error: Your answer is A+B = %b.%b + %b.%b = %b.%b, overflow = %b,",x[7:4],x[3:0], x1[7:4],x1[3:0], y[7:4],y[3:0], overflow);
        $display("---------------------------------------------------------------------------------\n");
    end
		
		if(err===0)begin
			$display("        ****************************               ");
			$display("        **                        **       |\__||  ");
			$display("        **  Congratulations !!    **      / O.O  | ");
			$display("        **  ADDITION              **    /_____   | ");
			$display("        **  SIMULATION PASS !!    **   /^ ^ ^ \\  |");
			$display("        **                        **  |^ ^ ^ ^ |w| ");
			$display("        ****************************   \\m___m__|_|");
			$display("\n");
		end
		else begin
			$display("        ****************************               ");
			$display("        **                        **       |\__||  ");
			$display("        **  OOPS!!                **      / X,X  | ");
			$display("        **  ADDITION              **    /_____   | ");
			$display("        **  SIMULATION Failed!!   **   /^ ^ ^ \\  |");
			$display("        **                        **  |^ ^ ^ ^ |w| ");
			$display("        ****************************   \\m___m__|_|");
			$display("         Totally has %d errors                     ", err); 
			$display("\n");
		end
		$finish;
	end
`endif

`ifdef MULTIPLICATION_TEST
	// mem initialization
	initial begin
		$readmemh("pattern.hex", pattern);
		$readmemh("golden.hex", golden);
	end
	initial begin
    	sel = 1'b1;
		err = 0;
		x = 0;
		for(i=0;i<5;i=i+1)begin
			x = pattern[i];
			#`INTERVAL;
			$display("------------- Pattern %d: %d -------------", i+1, x);
			if(y===golden[i])
				$display("Round-up is correct, y = %d.", y);
			else begin
				$display("Round-up is wrong. Your result is %d, but %d is expected.", y, golden[i]);
				err = err + 1;
			end

		end
		
		if(err===0)begin
			$display("        ****************************               ");
			$display("        **                        **       |\__||  ");
			$display("        **  Congratulations !!    **      / O.O  | ");
			$display("        **  MULTIPLICATION        **    /_____   | ");
			$display("        **  SIMULATION PASS !!    **   /^ ^ ^ \\  |");
			$display("        **                        **  |^ ^ ^ ^ |w| ");
			$display("        ****************************   \\m___m__|_|");
			$display("\n");
		end
		else begin
			$display("        ****************************               ");
			$display("        **                        **       |\__||  ");
			$display("        **  OOPS!!                **      / X,X  | ");
			$display("        **  MULTIPLICATION        **    /_____   | ");
			$display("        **  SIMULATION Failed!!   **   /^ ^ ^ \\  |");
			$display("        **                        **  |^ ^ ^ ^ |w| ");
			$display("        ****************************   \\m___m__|_|");
			$display("         Totally has %d errors                     ", err); 
			$display("\n");
		end
		$finish;
	end
`endif
	`ifdef FSDB
    initial begin
        $dumpfile("wave.vcd");
        $dumpvars(0, tb);
    end
`endif

	
endmodule