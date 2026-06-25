module decode_unit(
  input  [31:0] instr,
  output reg [6:0] opcode,
  output reg [4:0] rd, rs1, rs2,
  output reg [2:0] funct3,
  output reg [6:0] funct7,
  output reg [11:0] imm
);
  always @(*) begin
    opcode = instr[6:0];
    rd     = instr[11:7];
    funct3 = instr[14:12];
    rs1    = instr[19:15];
    rs2    = instr[24:20];
    funct7 = instr[31:25];
    imm    = instr[31:20];
  end
endmodule

module testbench;
  reg  [31:0] instr;
  wire [6:0]  opcode, funct7;
  wire [4:0]  rd, rs1, rs2;
  wire [2:0]  funct3;
  wire [11:0] imm;

  decode_unit DU(.instr(instr),.opcode(opcode),
    .rd(rd),.rs1(rs1),.rs2(rs2),
    .funct3(funct3),.funct7(funct7),.imm(imm));

  initial begin
    $display("=== Decode Unit ===");

    instr = 32'b0000000_00011_00010_000_00001_0110011; #10;
    $display("-- ADD Instruction --");
    $display("Opcode = %b", opcode);
    $display("RD=x%0d RS1=x%0d RS2=x%0d", rd, rs1, rs2);
    $display("Funct3=%b Funct7=%b", funct3, funct7);

    instr = 32'b000000000101_00010_000_00001_0010011; #10;
    $display("-- ADDI Instruction --");
    $display("Opcode = %b", opcode);
    $display("RD=x%0d RS1=x%0d IMM=%0d", rd, rs1, imm);

    instr = 32'b000000000000_00010_010_00001_0000011; #10;
    $display("-- LW Instruction --");
    $display("Opcode = %b", opcode);
    $display("RD=x%0d RS1=x%0d IMM=%0d", rd, rs1, imm);

    $display("=== Decode OK ===");
    $finish;
  end
endmodule
