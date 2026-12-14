// Giao dien tin hieu giua DUT va UVM
interface fifo_if (input logic clk);
  import fifo_params_pkg::*;

  logic               rst_n;
  logic               wr_en;
  logic [DATA_W-1:0]  wdata;
  logic               rd_en;
  logic [DATA_W-1:0]  rdata;
  logic               full;
  logic               empty;
  logic               almost_full;
  logic               almost_empty;
  logic [LEVEL_W-1:0] level;
  logic               overflow;
  logic               underflow;
endinterface
