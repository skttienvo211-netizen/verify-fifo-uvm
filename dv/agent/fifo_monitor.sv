// Lay mau lenh co truoc ck len, ket qua sau ck len o suon xuong ke tiep
class fifo_monitor extends uvm_monitor;
  `uvm_component_utils(fifo_monitor)

  virtual fifo_if vif;
  uvm_analysis_port #(fifo_seq_item) ap;

  function new(string name, uvm_component parent);
    super.new(name, parent);
    ap = new("ap", this);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual fifo_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "fifo_monitor did not receive virtual interface")
  endfunction

  task run_phase(uvm_phase phase);
    fifo_seq_item     tr;
    bit [LEVEL_W-1:0] last_level;
    last_level = '0;
    forever begin
      @(posedge vif.clk);
      tr = fifo_seq_item::type_id::create("tr");
      tr.rst_n     = vif.rst_n;
      tr.wr_en     = vif.wr_en;
      tr.rd_en     = vif.rd_en;
      tr.wdata     = vif.wdata;
      tr.full_pre  = vif.full;
      tr.empty_pre = vif.empty;
      // Luc reset DUT da xoa level ve 0 nen giu level chu ky truoc de do coverage
      tr.level_pre = vif.rst_n ? vif.level : last_level;

      @(negedge vif.clk);
      tr.rdata_post         = vif.rdata;
      tr.full_post          = vif.full;
      tr.empty_post         = vif.empty;
      tr.almost_full_post   = vif.almost_full;
      tr.almost_empty_post  = vif.almost_empty;
      tr.level_post         = vif.level;
      tr.overflow_post      = vif.overflow;
      tr.underflow_post     = vif.underflow;
      last_level            = vif.level;

      `uvm_info("MON", tr.convert2string(), UVM_HIGH)
      ap.write(tr);
    end
  endtask
endclass
