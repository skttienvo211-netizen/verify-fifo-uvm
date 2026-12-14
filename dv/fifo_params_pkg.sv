// Tham so dung chung cho DUT va testbench
package fifo_params_pkg;
  localparam int unsigned DATA_W    = 8;
  localparam int unsigned DEPTH     = 4;
  localparam int unsigned AF_THRESH = DEPTH - 1;
  localparam int unsigned AE_THRESH = 1;
  localparam int unsigned LEVEL_W   = $clog2(DEPTH + 1);
endpackage
