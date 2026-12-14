class fifo_scoreboard extends uvm_scoreboard;
  `uvm_component_utils(fifo_scoreboard)

  uvm_analysis_imp #(fifo_seq_item, fifo_scoreboard) analysis_export;

  fifo_env_cfg   cfg;
  fifo_ref_model model;

  int unsigned cycles_checked;
  int unsigned writes_accepted;
  int unsigned reads_accepted;
  int unsigned overflow_events;
  int unsigned underflow_events;
  int unsigned resets_seen;
  int unsigned mismatches;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    analysis_export = new("analysis_export", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (cfg == null)
      `uvm_fatal("NOCFG", "fifo_scoreboard: cfg was not assigned by the environment")
    model = new(cfg.depth, cfg.af_thresh, cfg.ae_thresh);
  endfunction

  function void write(fifo_seq_item tr);
    cycles_checked++;

    // Reset uu tien cao nhat, bo qua cac lenh trong cung chu ky
    if (!tr.rst_n) begin
      model.reset();
      resets_seen++;
      compare_outputs(tr, "reset");
      return;
    end

    // Kiem tra co truoc suon len vi DUT dung chung de quyet dinh chap nhan lenh
    if (tr.full_pre !== model.is_full())
      report_mismatch("FIFO_FULL_PRE", $sformatf("pre-edge full: DUT=%0b model=%0b (level=%0d)", tr.full_pre, model.is_full(), model.level()));
    if (tr.empty_pre !== model.is_empty())
      report_mismatch("FIFO_EMPTY_PRE", $sformatf("pre-edge empty: DUT=%0b model=%0b (level=%0d)", tr.empty_pre, model.is_empty(), model.level()));

    model.step(tr.wr_en, tr.rd_en, tr.wdata);

    if (model.last_wr_accepted) writes_accepted++;
    if (model.last_rd_accepted) reads_accepted++;
    if (model.overflow)         overflow_events++;
    if (model.underflow)        underflow_events++;

    compare_outputs(tr, "cycle");
  endfunction

  protected function void compare_outputs(fifo_seq_item tr, string ctx);
    if (tr.rdata_post !== model.rdata)
      report_mismatch("FIFO_RDATA", $sformatf("[%s] rdata: DUT=0x%02h expected=0x%02h", ctx, tr.rdata_post, model.rdata));
    if (int'(tr.level_post) != model.level())
      report_mismatch("FIFO_LEVEL", $sformatf("[%s] level: DUT=%0d expected=%0d", ctx, tr.level_post, model.level()));
    if (tr.full_post !== model.is_full())
      report_mismatch("FIFO_FULL", $sformatf("[%s] full: DUT=%0b expected=%0b (level=%0d)", ctx, tr.full_post, model.is_full(), model.level()));
    if (tr.empty_post !== model.is_empty())
      report_mismatch("FIFO_EMPTY", $sformatf("[%s] empty: DUT=%0b expected=%0b (level=%0d)", ctx, tr.empty_post, model.is_empty(), model.level()));
    if (tr.almost_full_post !== model.is_almost_full())
      report_mismatch("FIFO_ALMOST_FULL", $sformatf("[%s] almost_full: DUT=%0b expected=%0b (level=%0d)", ctx, tr.almost_full_post, model.is_almost_full(), model.level()));
    if (tr.almost_empty_post !== model.is_almost_empty())
      report_mismatch("FIFO_ALMOST_EMPTY", $sformatf("[%s] almost_empty: DUT=%0b expected=%0b (level=%0d)", ctx, tr.almost_empty_post, model.is_almost_empty(), model.level()));
    if (tr.overflow_post !== model.overflow)
      report_mismatch("FIFO_OVERFLOW", $sformatf("[%s] overflow: DUT=%0b expected=%0b", ctx, tr.overflow_post, model.overflow));
    if (tr.underflow_post !== model.underflow)
      report_mismatch("FIFO_UNDERFLOW", $sformatf("[%s] underflow: DUT=%0b expected=%0b", ctx, tr.underflow_post, model.underflow));
  endfunction

  protected function void report_mismatch(string id, string msg);
    mismatches++;
    `uvm_error(id, msg)
  endfunction

  function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    `uvm_info("FIFO_SB",
      $sformatf("cycles=%0d writes_accepted=%0d reads_accepted=%0d overflow_events=%0d underflow_events=%0d resets=%0d mismatches=%0d",
                cycles_checked, writes_accepted, reads_accepted, overflow_events, underflow_events, resets_seen, mismatches),
      UVM_LOW)
    if (reads_accepted == 0)
      `uvm_warning("FIFO_SB", "No read was ever accepted: the data check was never exercised")
  endfunction
endclass
