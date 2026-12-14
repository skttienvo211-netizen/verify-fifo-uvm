// Sequence co so, moi ham gui 1 giao dich cho 1 chu ky clock
class fifo_base_seq extends uvm_sequence #(fifo_seq_item);
  `uvm_object_utils(fifo_base_seq)

  function new(string name = "fifo_base_seq");
    super.new(name);
  endfunction

  task send(bit wr, bit rd, bit [DATA_W-1:0] data = '0, bit rst = 1'b0);
    fifo_seq_item req;
    req = fifo_seq_item::type_id::create("req");
    start_item(req);
    req.do_reset = rst;
    req.wr_en    = wr;
    req.rd_en    = rd;
    req.wdata    = data;
    finish_item(req);
  endtask

  task drive_wr(bit [DATA_W-1:0] data);
    send(1'b1, 1'b0, data);
  endtask

  task drive_rd();
    send(1'b0, 1'b1);
  endtask

  task drive_wr_rd(bit [DATA_W-1:0] data);
    send(1'b1, 1'b1, data);
  endtask

  task drive_idle();
    send(1'b0, 1'b0);
  endtask

  task drive_reset(int unsigned cycles = 1, bit wr = 1'b0, bit rd = 1'b0);
    repeat (cycles) send(wr, rd, 8'hEE, 1'b1);
  endtask

  task fill(int unsigned n, bit [DATA_W-1:0] base);
    for (int unsigned i = 0; i < n; i++) drive_wr(base + DATA_W'(i));
  endtask

  task drain(int unsigned n);
    repeat (n) drive_rd();
  endtask
endclass
