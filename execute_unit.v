module execute_unit(
  input  [31:0] rs1_data, rs2_data,
  input  [11:0] imm,
  input  [2:0]  funct3,
  input  [6:0]  funct7, opcode,
  output reg [31:0] alu_result
);
  always @(*) begin
    case(opcode)
      7'b0110011: begin
        case(funct3)
          3'b000: alu_result = (funct7==7'b0100000) ?
                   rs1_data - rs2_data : rs1_data + rs2_data;
          3'b111: alu_result = rs1_data & rs2_data;
          3'b110: alu_result = rs1_data | rs2_data;
          3'b100: alu_result = rs1_data ^ rs2_data;
          3'b001: alu_result = rs1_data << rs2_data[4:0];
          3'b101: alu_result = rs1_data >> rs2_data[4:0];
          default: alu_result = 32'd0;
        endcase
      end
      7'b0010011: begin
        alu_result = rs1_data + {{20{imm[11]}}, imm};
      end
      default: alu_result = 32'd0;
    endcase
  end
endmodule

module testbench;
  reg [31:0] rs1, rs2;
  reg [11:0] imm;
  reg [2:0]  funct3;
  reg [6:0]  funct7, opcode;
  wire [31:0] result;

  execute_unit EU(.rs1_data(rs1),.rs2_data(rs2),
    .imm(imm),.funct3(funct3),.funct7(funct7),
    .opcode(opcode),.alu_result(result));

  initial begin
    $display("=== Execute Unit ===");

    rs1=32'd20; rs2=32'd10;
    opcode=7'b0110011; funct3=3'b000; funct7=7'b0000000; #10;
    $display("ADD  20+10  = %0d", result);

    funct7=7'b0100000; #10;
    $display("SUB  20-10  = %0d", result);

    funct7=7'b0000000; funct3=3'b111; #10;
    $display("AND  20&10  = %0d", result);

    funct3=3'b110; #10;
    $display("OR   20|10  = %0d", result);

    funct3=3'b100; #10;
    $display("XOR  20^10  = %0d", result);

    opcode=7'b0010011; funct3=3'b000;
    rs1=32'd20; imm=12'd5; #10;
    $display("ADDI 20+5   = %0d", result);

    $display("=== Execute OK ===");
    $finish;
  end
endmodule
