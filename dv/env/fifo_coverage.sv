// Thu thap functional coverage tach rieng khoi scoreboard
class fifo_coverage extends uvm_subscriber #(fifo_seq_item);
  `uvm_component_utils(fifo_coverage)

  fifo_env_cfg cfg;

  protected int unsigned        s_level;
  protected bit                 s_wr;
  protected bit                 s_rd;
  protected bit [DATA_W-1:0]    s_wdata;
  protected bit                 s_af;
  protected bit                 s_ae;
  protected bit                 s_ovf;
  protected bit                 s_unf;

  // Trang thai hoat dong theo muc day
  covergroup cg_ops;
    cp_level: coverpoint s_level {
      bins empty = {0};
      bins one   = {1};
      bins mid[] = {[2:DEPTH-1]};
      bins full  = {DEPTH};
    }
    cp_wr: coverpoint s_wr;
    cp_rd: coverpoint s_rd;
    x_level_wr_rd: cross cp_level, cp_wr, cp_rd;
  endgroup

  // Reset theo tung muc day
  covergroup cg_reset;
    cp_level: coverpoint s_level {
      bins empty = {0};
      bins one   = {1};
      bins mid[] = {[2:DEPTH-1]};
      bins full  = {DEPTH};
    }
    cp_wr: coverpoint s_wr;
    cp_rd: coverpoint s_rd;
    x_reset_level: cross cp_level, cp_wr;
  endgroup

  // Mau du lieu ghi vao FIFO
  covergroup cg_data;
    cp_wdata: coverpoint s_wdata {
      bins zero  = {8'h00};
      bins ones  = {8'hFF};
      bins aa    = {8'hAA};
      bins x55   = {8'h55};
      bins other = {[8'h01:8'h54], [8'h56:8'hA9], [8'hAB:8'hFE]};
    }
  endgroup

  // Co trang thai va overflow/underflow
  covergroup cg_flags;
    cp_af:  coverpoint s_af;
    cp_ae:  coverpoint s_ae;
    cp_ovf: coverpoint s_ovf;
    cp_unf: coverpoint s_unf;
    cp_wr:  coverpoint s_wr;
    cp_rd:  coverpoint s_rd;
    x_ovf_rd: cross cp_ovf, cp_rd;
    x_unf_wr: cross cp_unf, cp_wr;
  endgroup

  function new(string name, uvm_component parent);
    super.new(name, parent);
    cg_ops   = new();
    cg_reset = new();
    cg_data  = new();
    cg_flags = new();
  endfunction

  function void write(fifo_seq_item t);
    s_level = 32'(t.level_pre);
    s_wr    = t.wr_en;
    s_rd    = t.rd_en;
    s_wdata = t.wdata;
    s_af    = t.almost_full_post;
    s_ae    = t.almost_empty_post;
    s_ovf   = t.overflow_post;
    s_unf   = t.underflow_post;

    if (!t.rst_n) begin
      cg_reset.sample();
    end else begin
      cg_ops.sample();
      if (t.wr_en) cg_data.sample();
      cg_flags.sample();
    end
  endfunction

  function void report_phase(uvm_phase phase);
    real total;
    super.report_phase(phase);
    total = (cg_ops.get_inst_coverage() + cg_reset.get_inst_coverage() +
             cg_data.get_inst_coverage() + cg_flags.get_inst_coverage()) / 4.0;
    `uvm_info("FIFO_COV",
      $sformatf("functional coverage: ops=%0.1f%% reset=%0.1f%% data=%0.1f%% flags=%0.1f%% average=%0.1f%%",
                cg_ops.get_inst_coverage(), cg_reset.get_inst_coverage(),
                cg_data.get_inst_coverage(), cg_flags.get_inst_coverage(), total),
      UVM_LOW)
  endfunction
endclass
