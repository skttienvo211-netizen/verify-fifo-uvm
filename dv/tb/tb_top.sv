module tb_top;
  timeunit 1ns;
  timeprecision 1ps;

  import uvm_pkg::*;
  import fifo_params_pkg::*;
  import fifo_test_pkg::*;

  logic clk = 1'b0;
  always #5ns clk = ~clk;

  fifo_if bus (clk);

  fifo_sync #(
    .DATA_W    (DATA_W),
    .DEPTH     (DEPTH),
    .AF_THRESH (AF_THRESH),
    .AE_THRESH (AE_THRESH)
  ) dut (
    .clk          (clk),
    .rst_n        (bus.rst_n),
    .wr_en        (bus.wr_en),
    .wdata        (bus.wdata),
    .rd_en        (bus.rd_en),
    .rdata        (bus.rdata),
    .full         (bus.full),
    .empty        (bus.empty),
    .almost_full  (bus.almost_full),
    .almost_empty (bus.almost_empty),
    .level        (bus.level),
    .overflow     (bus.overflow),
    .underflow    (bus.underflow)
  );

  fifo_sva #(
    .DATA_W    (DATA_W),
    .DEPTH     (DEPTH),
    .AF_THRESH (AF_THRESH),
    .AE_THRESH (AE_THRESH)
  ) sva (
    .clk          (clk),
    .rst_n        (bus.rst_n),
    .wr_en        (bus.wr_en),
    .wdata        (bus.wdata),
    .rd_en        (bus.rd_en),
    .rdata        (bus.rdata),
    .full         (bus.full),
    .empty        (bus.empty),
    .almost_full  (bus.almost_full),
    .almost_empty (bus.almost_empty),
    .level        (bus.level),
    .overflow     (bus.overflow),
    .underflow    (bus.underflow)
  );

  initial begin
    bus.rst_n = 1'b1;
    bus.wr_en = 1'b0;
    bus.rd_en = 1'b0;
    bus.wdata = '0;

    uvm_config_db #(virtual fifo_if)::set(null, "uvm_test_top*", "vif", bus);
    run_test(); // Chon test qua +UVM_TESTNAME=<ten_test>
  end

`ifdef WAVES
  initial begin
    $dumpfile("fifo.vcd");
    $dumpvars(0, tb_top);
  end
`endif
endmodule
