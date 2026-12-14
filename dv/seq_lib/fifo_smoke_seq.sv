// Kiem tra ghi/doc co ban, thu tu FIFO va du lieu bien
class fifo_smoke_seq extends fifo_base_seq;
  `uvm_object_utils(fifo_smoke_seq)

  function new(string name = "fifo_smoke_seq");
    super.new(name);
  endfunction

  task body();
    repeat (2) drive_idle();

    drive_wr(8'hA5);
    drive_idle();
    drive_rd();
    drive_idle();

    drive_wr(8'h11);
    drive_wr(8'h22);
    drive_wr(8'h33);
    drive_rd();
    drive_rd();
    drive_rd();

    drive_wr(8'h00);
    drive_wr(8'hFF);
    drive_wr(8'hAA);
    drive_wr(8'h55);
    drain(DEPTH);

    drive_idle();
  endtask
endclass
