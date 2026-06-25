module instr_mem(
  input  [7:0] addr,
  output reg [31:0] instr
);
  reg [31:0] mem [0:15];
  initial begin
    mem[0] = 32'b0000000_00010_00001_000_00011_0110011;
    mem[1] = 32'b0100000_00010_00011_000_00100_0110011;
    mem[2] = 32'b0000000_00010_00001_111_00101_0110011;
    mem[3] = 32'b0000000_00010_00001_110_00110_0110011;
  end
  always @(*) instr = mem[addr[7:2]];
endmodule

module register_file(
  input        clk, write_en,
  input  [4:0] write_addr, read_addr1, read_addr2,
  input  [31:0] write_data,
  output [31:0] read_data1, read_data2
);
  reg [31:0] regs [0:31];
  assign read_data1 = regs[read_addr1];
  assign read_data2 = regs[read_addr2];
  always @(posedge clk)
    if (write_en) regs[write_addr] <= write_data;
endmodule

module decode_unit(
  input  [31:0] instr,
  output [6:0] opcode, funct7,
  output [4:0] rd, rs1, rs2,
  output [2:0] funct3
);
  assign opcode = instr[6:0];
  assign rd     = instr[11:7];
  assign funct3 = instr[14:12];
  assign rs1    = instr[19:15];
  assign rs2    = instr[24:20];
  assign funct7 = instr[31:25];
endmodule

module execute_unit(
  input  [31:0] rs1_data, rs2_data,
  input  [2:0]  funct3,
  input  [6:0]  funct7,
  output reg [31:0] alu_result
);
  always @(*) begin
    case(funct3)
      3'b000: alu_result = (funct7==7'b0100000) ?
               rs1_data - rs2_data : rs1_data + rs2_data;
      3'b111: alu_result = rs1_data & rs2_data;
      3'b110: alu_result = rs1_data | rs2_data;
      3'b100: alu_result = rs1_data ^ rs2_data;
      default: alu_result = 32'd0;
    endcase
  end
endmodule

module ibex_cpu(
  input clk, reset
);
  reg [7:0] pc;
  always @(posedge clk) begin
    if (reset) pc <= 8'd0;
    else       pc <= pc + 8'd4;
  end

  wire [31:0] instr;
  instr_mem IM(.addr(pc), .instr(instr));

  wire [6:0] opcode, funct7;
  wire [4:0] rd, rs1, rs2;
  wire [2:0] funct3;
  decode_unit DU(.instr(instr),.opcode(opcode),
    .rd(rd),.rs1(rs1),.rs2(rs2),
    .funct3(funct3),.funct7(funct7));

  wire [31:0] rs1_data, rs2_data;
  wire        write_en = (opcode == 7'b0110011);
  wire [31:0] alu_result;
  register_file RF(.clk(clk),.write_en(write_en),
    .write_addr(rd),.read_addr1(rs1),.read_addr2(rs2),
    .write_data(alu_result),
    .read_data1(rs1_data),.read_data2(rs2_data));

  execute_unit EU(.rs1_data(rs1_data),.rs2_data(rs2_data),
    .funct3(funct3),.funct7(funct7),.alu_result(alu_result));
endmodule

module testbench;
  reg clk=0, reset;
  always #5 clk = ~clk;

  ibex_cpu CPU(.clk(clk),.reset(reset));

  wire [7:0]  pc      = testbench.CPU.pc;
  wire [31:0] instr   = testbench.CPU.instr;
  wire [4:0]  rd      = testbench.CPU.rd;
  wire [31:0] alu_out = testbench.CPU.alu_result;

  initial begin
    reset=1;
    testbench.CPU.RF.regs[1] = 32'd20;
    testbench.CPU.RF.regs[2] = 32'd10;
    #10; reset=0;

    $display("=== Ibex CPU SIMULATION ===");
    $display("x1=20, x2=10 loaded");

    #10; $display("\n-- Cycle 1 --");
    $display("PC=%0d INSTR=%h", pc, instr);
    $display("ADD x3 = x1+x2 = %0d", alu_out);

    #10; $display("\n-- Cycle 2 --");
    $display("PC=%0d INSTR=%h", pc, instr);
    $display("SUB x4 = x3-x2 = %0d", alu_out);

    #10; $display("\n-- Cycle 3 --");
    $display("PC=%0d INSTR=%h", pc, instr);
    $display("AND x5 = x1&x2 = %0d", alu_out);

    #10; $display("\n-- Cycle 4 --");
    $display("PC=%0d INSTR=%h", pc, instr);
    $display("OR  x6 = x1|x2 = %0d", alu_out);

    $display("\n=== Ibex CPU COMPLETE ===");
    $finish;
  end
endmodule
