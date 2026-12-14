// Kiem tra doc + ghi dong thoi o trang thai rong, trung gian va day
class fifo_simul_rw_seq extends fifo_base_seq;
  `uvm_object_utils(fifo_simul_rw_seq)

  function new(string name = "fifo_simul_rw_seq");
    super.new(name);
  endfunction

  task body();
    drive_wr_rd(8'hA5);
    drive_rd();
    drive_idle();

    drive_wr(8'h3C);
    drive_wr_rd(8'hC3);
    drive_wr_rd(8'h5A);
    drive_rd();
    drive_idle();

    for (int unsigned n = 2; n < DEPTH; n++) begin
      fill(n, 8'h20 + DATA_W'(n * 16));
      drive_wr_rd(8'hB0 + DATA_W'(n));
      drive_wr_rd(8'hB8 + DATA_W'(n));
      drain(n);
    end

    fill(DEPTH, 8'h60);
    drive_wr_rd(8'h99);
    drive_wr_rd(8'h98);
    drain(DEPTH);
    drive_idle();

    fill(DEPTH / 2, 8'hD0);
    repeat (2 * DEPTH) drive_wr_rd(DATA_W'($urandom));
    drain(DEPTH);
    drive_idle();
  endtask
endclass
