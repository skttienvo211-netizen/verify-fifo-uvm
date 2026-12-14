// Assertion kiem tra giao thuc va co trang thai o muc cong DUT
/* verilator lint_off UNUSEDSIGNAL */
module fifo_sva #(
  parameter int unsigned DATA_W    = 8,
  parameter int unsigned DEPTH     = 4,
  parameter int unsigned AF_THRESH = DEPTH - 1,
  parameter int unsigned AE_THRESH = 1,
  localparam int unsigned LEVEL_W  = $clog2(DEPTH + 1)
) (
  input logic               clk,
  input logic               rst_n,
  input logic               wr_en,
  input logic [DATA_W-1:0]  wdata,
  input logic               rd_en,
  input logic [DATA_W-1:0]  rdata,
  input logic               full,
  input logic               empty,
  input logic               almost_full,
  input logic               almost_empty,
  input logic [LEVEL_W-1:0] level,
  input logic               overflow,
  input logic               underflow
);

  wire wr_accept = wr_en && !full;
  wire rd_accept = rd_en && !empty;

  // Trang thai sau reset
  a_reset_state: assert property (@(posedge clk)
    !rst_n |-> (level == '0 && empty && !full && rdata == '0 && !overflow && !underflow))
    else $error("SVA F-09: outputs are not in reset state while rst_n is low");

  // Dinh nghia cac co trang thai
  a_level_range: assert property (@(posedge clk) disable iff (!rst_n)
    level <= LEVEL_W'(DEPTH))
    else $error("SVA: level exceeds DEPTH");

  a_full_def: assert property (@(posedge clk) disable iff (!rst_n)
    full == (level == LEVEL_W'(DEPTH)))
    else $error("SVA: full flag does not match level");

  a_empty_def: assert property (@(posedge clk) disable iff (!rst_n)
    empty == (level == '0))
    else $error("SVA: empty flag does not match level");

  a_not_full_and_empty: assert property (@(posedge clk) disable iff (!rst_n)
    !(full && empty))
    else $error("SVA: full and empty are both asserted");

  a_af_def: assert property (@(posedge clk) disable iff (!rst_n)
    almost_full == (level >= LEVEL_W'(AF_THRESH)))
    else $error("SVA: almost_full flag does not match level");

  a_ae_def: assert property (@(posedge clk) disable iff (!rst_n)
    almost_empty == (level <= LEVEL_W'(AE_THRESH)))
    else $error("SVA: almost_empty flag does not match level");

  // Cap nhat level theo lenh doc/ghi duoc chap nhan
  a_level_update: assert property (@(posedge clk) disable iff (!rst_n)
    1'b1 |=> (int'(level) == int'($past(level)) + int'($past(wr_accept)) - int'($past(rd_accept))))
    else $error("SVA: level did not follow the accepted write/read operations");

  // Overflow/underflow chi bat dung 1 chu ky khi bi tu choi
  a_overflow_set: assert property (@(posedge clk) disable iff (!rst_n)
    (wr_en && full) |=> overflow)
    else $error("SVA F-03: overflow not flagged after write while full");

  a_overflow_only_then: assert property (@(posedge clk) disable iff (!rst_n)
    !(wr_en && full) |=> !overflow)
    else $error("SVA F-03: overflow asserted without a rejected write");

  a_underflow_set: assert property (@(posedge clk) disable iff (!rst_n)
    (rd_en && empty) |=> underflow)
    else $error("SVA F-05: underflow not flagged after read while empty");

  a_underflow_only_then: assert property (@(posedge clk) disable iff (!rst_n)
    !(rd_en && empty) |=> !underflow)
    else $error("SVA F-05: underflow asserted without a rejected read");

  // rdata giu nguyen khi khong co lenh doc hop le
  a_rdata_hold: assert property (@(posedge clk) disable iff (!rst_n)
    !rd_accept |=> $stable(rdata))
    else $error("SVA F-01/F-05: rdata changed without an accepted read");

  // Khong cho phep co gia tri X/Z tren ngo ra
  a_no_x: assert property (@(posedge clk) disable iff (!rst_n)
    !$isunknown({full, empty, almost_full, almost_empty, level, overflow, underflow, rdata}))
    else $error("SVA: X/Z on a DUT output");

  // Cover cac tinh huong quan trong da duoc kich hoat
  c_overflow:  cover property (@(posedge clk) disable iff (!rst_n) wr_en && full);
  c_underflow: cover property (@(posedge clk) disable iff (!rst_n) rd_en && empty);
  c_full:      cover property (@(posedge clk) disable iff (!rst_n) full);
  c_simul_rw:  cover property (@(posedge clk) disable iff (!rst_n) wr_accept && rd_accept);

endmodule
