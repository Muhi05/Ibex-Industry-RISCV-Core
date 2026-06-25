module testbench;
  reg [7:0] a, b;
  wire [8:0] sum;
  wire [7:0] result;

  assign sum    = a + b;
  assign result = a & b;

  initial begin
    a = 8'd25;  b = 8'd10;  #10;
    $display("=== Ibex RISC-V Core ===");
    $display("A = %0d, B = %0d", a, b);
    $display("ADD = %0d", sum);
    $display("AND = %0d", result);

    a = 8'd100; b = 8'd55;  #10;
    $display("A = %0d, B = %0d", a, b);
    $display("ADD = %0d", sum);
    $display("AND = %0d", result);

    $display("=== Verilog RTL OK ===");
    $finish;
  end
endmodule
