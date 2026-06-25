module instr_mem(
  input  [7:0] addr,
  output reg [31:0] instr
);
  reg [31:0] mem [0:15];
  initial begin
    mem[0] = 32'h00000013;
    mem[1] = 32'h00208133;
    mem[2] = 32'h00208133;
    mem[3] = 32'h00000013;
  end
  always @(*) instr = mem[addr[7:2]];
endmodule

module fetch_unit(
  input        clk, reset,
  output [7:0] pc,
  output [31:0] instr
);
  reg [7:0] pc_reg;
  assign pc = pc_reg;
  instr_mem IM(.addr(pc_reg), .instr(instr));
  always @(posedge clk) begin
    if (reset) pc_reg <= 8'd0;
    else       pc_reg <= pc_reg + 8'd4;
  end
endmodule

module testbench;
  reg clk=0, reset;
  wire [7:0]  pc;
  wire [31:0] instr;

  fetch_unit FU(.clk(clk),.reset(reset),
                .pc(pc),.instr(instr));

  always #5 clk = ~clk;

  initial begin
    reset=1; #10; reset=0;
    $display("=== Fetch Unit ===");
    repeat(4) begin
      #10;
      $display("PC=%0d | INSTR=%h", pc, instr);
    end
    $display("=== Fetch OK ===");
    $finish;
  end
endmodule
