// Sinh ngau nhien co rang buoc theo 4 pha: can bang, thien ghi, thien doc, co reset
class fifo_rand_seq extends fifo_base_seq;
  `uvm_object_utils(fifo_rand_seq)

  int unsigned n_rounds        = 4;
  int unsigned items_per_phase = 60;

  function new(string name = "fifo_rand_seq");
    super.new(name);
  endfunction

  task body();
    repeat (n_rounds) begin
      for (int unsigned phase = 0; phase < 4; phase++) begin
        repeat (items_per_phase) begin
          fifo_seq_item req;
          req = fifo_seq_item::type_id::create("req");
          start_item(req);
          case (phase)
            0: if (req.randomize() with {
                 do_reset == 0;
                 wr_en dist {1 := 1, 0 := 1};
                 rd_en dist {1 := 1, 0 := 1};
               } == 0) `uvm_fatal("RANDFAIL", "randomize failed (balanced)")
            1: if (req.randomize() with {
                 do_reset == 0;
                 wr_en dist {1 := 8, 0 := 2};
                 rd_en dist {1 := 2, 0 := 8};
               } == 0) `uvm_fatal("RANDFAIL", "randomize failed (write-heavy)")
            2: if (req.randomize() with {
                 do_reset == 0;
                 wr_en dist {1 := 2, 0 := 8};
                 rd_en dist {1 := 8, 0 := 2};
               } == 0) `uvm_fatal("RANDFAIL", "randomize failed (read-heavy)")
            default: if (req.randomize() with {
                 do_reset dist {1 := 1, 0 := 29};
                 wr_en dist {1 := 1, 0 := 1};
                 rd_en dist {1 := 1, 0 := 1};
               } == 0) `uvm_fatal("RANDFAIL", "randomize failed (with reset)")
          endcase
          finish_item(req);
        end
      end
    end
    drive_idle();
  endtask
endclass
