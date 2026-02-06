module controller(
	input 		      clk,
	input 		      rst_n,

	output reg        rom_en,
	output reg [17:0] rom_addr,
	output reg        ram_ren,
	output reg        ram_wen,
	output reg [17:0] ram_addr,
	output reg	      gray_done
);

    reg [1:0]  cs, ns;
    reg [17:0] addr;

    always @(posedge clk) begin
        if (!rst_n) begin
            cs <= 2'b00;
        end else begin
            cs <= ns;
        end
    end

    always @(*) begin
        case (cs)
            2'b00   : ns = 2'b01;
            2'b01   : ns = 2'b10;
            2'b10   : ns = (addr == 18'd262143) ? 2'b11 : 2'b01;
            2'b11   : ns = 2'b00;
            default : ns = 2'b00;
        endcase
    end

    always @(cs or addr) begin
        case (cs)
            2'b00: begin
                rom_en    = 1'b0;
                rom_addr  = addr;
                ram_ren   = 1'b0;
                ram_wen   = 1'b0;
                ram_addr  = addr;
                gray_done = 1'b0;
            end
            2'b01: begin
                rom_en    = 1'b1;
                rom_addr  = addr;
                ram_ren   = 1'b0;
                ram_wen   = 1'b0;
                ram_addr  = addr;
                gray_done = 1'b0;
            end
            2'b10: begin
                rom_en    = 1'b0;
                rom_addr  = addr;
                ram_ren   = 1'b0;
                ram_wen   = 1'b1;
                ram_addr  = addr;
                gray_done = 1'b0;
            end
            2'b11: begin
                rom_en    = 1'b0;
                rom_addr  = addr;
                ram_ren   = 1'b0;
                ram_wen   = 1'b0;
                ram_addr  = addr;
                gray_done = 1'b1;
            end
            default: begin
                rom_en    = 1'b0;
                rom_addr  = 18'b0;
                ram_ren   = 1'b0;
                ram_wen   = 1'b0;
                ram_addr  = 18'b0;
                gray_done = 1'b0;
            end
        endcase
    end

    always @(posedge clk) begin
        if (!rst_n) begin
            addr <= 18'b0;
        end else begin
            addr <= (cs == 2'b10) ? addr + 1: addr;
        end
    end

endmodule