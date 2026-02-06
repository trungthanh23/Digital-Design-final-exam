///////////////////////////////////////////////////                   
//   Author: LPHP Lab                            // 
//   Project: Simple image processor testbench   //
///////////////////////////////////////////////////


`timescale 1ns/10ps
`define CYCLE 9               // modify the clock period if needed
`define MAX_CYCLE  75000000   // modify the maximum number of clock cycle if needed

`include "../src/ROM.v"
`include "../src/RAM.v"
`include "../src/top.v"


module testfixture();

logic        clk = 0;
logic        rst_n = 0;
logic        gray_DONE;
logic        diff_DONE;
logic        rom_en;
logic [17:0] rom_addr;
logic [23:0] rom_data;
logic        ram_ren;
logic        ram_wen;
logic [17:0] ram_addr;
logic [7:0]  ram_idata;
logic [7:0]  ram_odata;

typedef enum logic [2:0] {
    RST_state, GRAY_state, DIFF_state, CHECK_state
}fsm;
fsm state = RST_state;

always begin #(`CYCLE/2) clk = ~clk; end

top i_TOP(
    .clk          (clk      ),
    .rst_n        (rst_n    ),
    .gray_done    (gray_DONE),
    //.diff_done    (diff_DONE),

    // rom port
    .rom_en       (rom_en   ),
    .rom_addr     (rom_addr ),
    .rom_data     (rom_data ),
    
    // ram port
    .ram_ren      (ram_ren  ),
    .ram_wen      (ram_wen  ),
    .ram_addr     (ram_addr ),
    .ram_idata    (ram_idata)
    //.ram_odata    (ram_odata)
);

ROM i_ROM (
    .CLK  (clk),
    .REN  (rom_en),
    .A    (rom_addr),
    .Q    (rom_data)
);

RAM i_RAM (
    .CLK  (clk),
    .REN  (ram_ren),
    .WEN  (ram_wen),
    .A    (ram_addr),
    .D    (ram_idata),
    .Q    (ram_odata)
);


// pattern definition
// tux image
    // string pattern_name     = "../sim/image/Tux.bmp";
    // string gray_name        = "../sim/image/gray_Tux.bmp";
    // //string dot_name         = "../sim/image/dot_Tux.bmp";

    // string gray_golden_name = "../sim/golden/G1/gray_Tux_Golden.dat";
    // //string dot_golden_name  = "../sim/golden/G1/dot_Tux_Golden.dat";
    // //string deb_golden_name  = "../sim/golden/G1/debug_file_Tux.dat"; // golden of error diffusion without saturation
    // integer verify_design   = 1;

// little mole
    string pattern_name     = "/home/thanhtrung/Code/Learn/Verilog/Test_TKS/Lesson_4/StudentID_Lab5/sim/image/Little-Mole.bmp";
    string gray_name        = "/home/thanhtrung/Code/Learn/Verilog/Test_TKS/Lesson_4/StudentID_Lab5/sim/image/gray_Little-Mole.bmp";
    //string dot_name         = "../sim/image/dot_Little-Mole.bmp";

    string gray_golden_name = "/home/thanhtrung/Code/Learn/Verilog/Test_TKS/Lesson_4/StudentID_Lab5/sim/golden/G2/gray_LM_Golden.dat";
    //string dot_golden_name  = "../sim/golden/G2/dot_LM_Golden.dat";
    //string deb_golden_name  = "../sim/golden/G2/debug_file_LM.dat"; // golden of error diffusion without saturation
    integer verify_design   = 1;



integer gray_error = -1;
//integer dot_error = -1;
integer fp;
integer tmp;
logic [127:0] pat;
logic [7:0]   header      [53:0];
logic [7:0]   read_img;
logic [7:0]   gray_golden [512*512-1 : 0];
//logic [7:0]   dot_golden  [512*512-1 : 0];
//logic [7:0]   deb_golden  [512*512-1 : 0];
//logic [7:0] img [512*512*3-1 : 0];

// read bmp image as pattern, and diffusion golden
initial begin
    fp = $fopen(pattern_name, "rb");
    if (!fp) begin
        $display("Error: cannot open file: %s !", pattern_name);
        $finish;
    end
    // read header
    for (int i=0; i<54; i=i+1)begin
        header[i] = $fgetc(fp);
    end
    // read rgb image
    for (int i=0; i<512*512*3; i=i+1)begin
        read_img = $fgetc(fp);
        
        case (i%3)
            0: i_ROM.mem[i/3][23:16] = read_img; // Blue
            1: i_ROM.mem[i/3][15: 8] = read_img; // Green
            2: i_ROM.mem[i/3][ 7: 0] = read_img; // Rad
            default: $display("Error: cannot reach this sentance! (i mod 3)");
        endcase
        
    end
    $fclose(fp);

    if (verify_design) begin
        $readmemh(gray_golden_name, gray_golden);
        //$readmemh(dot_golden_name,  dot_golden);
        //$readmemh(deb_golden_name,  deb_golden);
    end
end


always @(posedge clk) begin
    case (state)
        RST_state: begin
            #(`CYCLE/2) state <= GRAY_state;
            #(`CYCLE/2) rst_n <= 1;
        end
        GRAY_state: begin
            //if (diff_DONE === 1)      state <= CHECK_state;
            if (gray_DONE === 1) state <= CHECK_state;
            else                      state <= GRAY_state;

            if (gray_DONE === 1) begin
                plot_gray();
                if (verify_design) compare(0);
            end
        end
        CHECK_state: begin
            state <= RST_state;
            
        end
        default: begin
            state <= RST_state;
        end
    endcase
end





// out of simulation time
initial begin
    # (`MAX_CYCLE);
    $display("\n");
    $display("\n");
	$display("        ****************************               ");
	$display("        **       Lab6 - RTL       **               ");
    $display("        ****************************               ");
    $display("        **                        **       |\__||  ");
    $display("        **  OOPS!!                **      / X,X  | ");
    $display("        **                        **    /_____   | ");
    $display("        **  Simulation Failed!!   **   /^ ^ ^ \\  |");
    $display("        **                        **  |^ ^ ^ ^ |w| ");
    $display("        ****************************   \\m___m__|_|");
    $display("\n");
    $display("!!! Reach maximum cycle number !!!");
    //plot_dot();

    // need to print some score
    if (gray_error == -1) $display("Error: Without comparing grayscale with golden, please assert the gray_done signal.");
    //if (dot_error == -1)  $display("Error: Without comparing error diffusion with golden");
    $finish;
end

task compare;
    input [1:0] mode; // 0: grayscale, 1: diffusion after saturation, 2: diffusion before saturation
    
    if (mode == 0) begin
        gray_error = 0;
        for (int i=0; i<$size(gray_golden); i=i+1) begin
            if (gray_golden[i] !== i_RAM.mem[i]) begin
                if (gray_error <= 10) $display("RAM mem[%d] = %h, golden is %h", i, i_RAM.mem[i], gray_golden[i]);
                gray_error ++;
            end
        end

        if (gray_error > 10) $display("Error: Grayscale is more then 10 error");
        if (gray_error == 0)  $display("Grayscale is OK");
    end

	

    if (gray_error == 0) begin
        $display("\n");
        $display("\n");
		$display("        ****************************               ");
		$display("        **       Lab6 - RTL       **               ");
        $display("        ****************************               ");
        $display("        **                        **       |\__||  ");
        $display("        **  Congratulations !!    **      / O.O  | ");
        $display("        **                        **    /_____   | ");
        $display("        **  Simulation PASS!!     **   /^ ^ ^ \\  |");
        $display("        **                        **  |^ ^ ^ ^ |w| ");
        $display("        ****************************   \\m___m__|_|");
        $display("\n");
        $finish;
    end

    else begin
        $display("\n");
        $display("\n");
		$display("        ****************************               ");
		$display("        **       Lab6 - RTL       **               ");
        $display("        ****************************               ");
        $display("        **                        **       |\__||  ");
        $display("        **  OOPS!!                **      / X,X  | ");
        $display("        **                        **    /_____   | ");
        $display("        **  Simulation Failed!!   **   /^ ^ ^ \\  |");
        $display("        **                        **  |^ ^ ^ ^ |w| ");
        $display("        ****************************   \\m___m__|_|");
        $display("\n");
        
        // need to print some score
        if (gray_error == -1)     $display("Without comparing grayscale with golden");
        else if (gray_error != 0) $display("There are %d errors in Grayscale.", gray_error);
        

        $finish;
    end
endtask



task plot_gray;
    integer obmp;

    $display("Plot grayscale image ...");

    obmp = $fopen(gray_name, "wb");
    // write header
    for(int i=0; i<54; i=i+1) begin
        $fwrite(obmp, "%c", header[i]);
    end

    // write image pixel
    for(int i=0; i<512*512; i=i+1) begin
        $fwrite(obmp, "%c", i_RAM.mem[i]);
        $fwrite(obmp, "%c", i_RAM.mem[i]);
        $fwrite(obmp, "%c", i_RAM.mem[i]);
    end

    $display("The grayscale image had been generated in the path \"%s\" \n\n", gray_name);
    $fclose(obmp);

    if (!verify_design) begin
        $display("Your own image \"%s\" had been successfully convert.\n\n", pattern_name);
        $finish;
    end
endtask


endmodule