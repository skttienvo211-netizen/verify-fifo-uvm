// Giao dich dai dien cho 1 chu ky hoat dong cua FIFO
class fifo_seq_item extends uvm_sequence_item;

  // Truong dieu khien (driver lai)
  rand bit                do_reset; // 1: kich hoat reset bat dong bo
  rand bit                wr_en;
  rand bit                rd_en;
  rand bit [DATA_W-1:0]   wdata;

  // Truong quan sat (monitor thu thap)
  bit                     rst_n;
  bit [LEVEL_W-1:0]       level_pre;
  bit                     full_pre;
  bit                     empty_pre;
  bit [DATA_W-1:0]        rdata_post;
  bit                     full_post;
  bit                     empty_post;
  bit                     almost_full_post;
  bit                     almost_empty_post;
  bit [LEVEL_W-1:0]       level_post;
  bit                     overflow_post;
  bit                     underflow_post;

  `uvm_object_utils(fifo_seq_item)

  function new(string name = "fifo_seq_item");
    super.new(name);
  endfunction

  virtual function string convert2string();
    return $sformatf("rst=%0b wr=%0b rd=%0b wdata=0x%02h | pre: lvl=%0d full=%0b empty=%0b | post: lvl=%0d rdata=0x%02h full=%0b empty=%0b af=%0b ae=%0b ovf=%0b unf=%0b",
                     !rst_n, wr_en, rd_en, wdata, level_pre, full_pre, empty_pre,
                     level_post, rdata_post, full_post, empty_post,
                     almost_full_post, almost_empty_post, overflow_post, underflow_post);
  endfunction

endclass
