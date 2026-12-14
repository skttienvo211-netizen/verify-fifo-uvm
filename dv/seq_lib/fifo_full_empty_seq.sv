// Kiem tra day/rong, overflow/underflow va quay vong con tro
class fifo_full_empty_seq extends fifo_base_seq;
  `uvm_object_utils(fifo_full_empty_seq)

  function new(string name = "fifo_full_empty_seq");
    super.new(name);
  endfunction

  task body();
    fill(DEPTH, 8'h10);
    drive_wr(8'hEE);
    drive_wr(8'hEF);
    drive_idle();

    drain(DEPTH);

    drive_rd();
    drive_rd();
    drive_idle();

    for (int unsigned n = 1; n < DEPTH; n++) begin
      fill(n, 8'h40 + DATA_W'(n * 16));
      drive_idle();
      drain(n);
    end

    for (int unsigned lap = 0; lap < 2 * DEPTH; lap++) begin
      fill(DEPTH, 8'h80 + DATA_W'(lap * 8));
      drain(DEPTH);
    end

    fill(DEPTH, 8'hC0);
    repeat (3) drive_wr(8'hDD);
    drain(DEPTH);
    repeat (3) drive_rd();
    drive_idle();
  endtask
endclass
