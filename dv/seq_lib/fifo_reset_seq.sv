// Kiem tra reset giua chung tai moi muc day (co va khong kem doc/ghi)
class fifo_reset_seq extends fifo_base_seq;
  `uvm_object_utils(fifo_reset_seq)

  function new(string name = "fifo_reset_seq");
    super.new(name);
  endfunction

  task body();
    for (int unsigned pass = 0; pass < 2; pass++) begin
      for (int unsigned n = 0; n <= DEPTH; n++) begin
        fill(3, 8'h01);
        drain(3);
        fill(n, 8'h90 + DATA_W'(n * 16));

        if (pass == 0) drive_reset(1);
        else           drive_reset(1, 1'b1, 1'b1);

        drive_rd();
        drive_wr(8'h5C);
        drive_rd();
        drive_idle();
      end
    end

    fill(DEPTH, 8'h30);
    drive_reset(3);
    drive_idle();
    drive_wr(8'h77);
    drive_rd();
    drive_idle();
  endtask
endclass
