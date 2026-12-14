class fifo_agent extends uvm_agent;
  `uvm_component_utils(fifo_agent)

  fifo_agent_cfg cfg;
  fifo_sequencer seqr;
  fifo_driver    drv;
  fifo_monitor   mon;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (cfg == null) begin
      `uvm_info("AGT", "No agent config provided, using defaults (active)", UVM_MEDIUM)
      cfg = fifo_agent_cfg::type_id::create("cfg");
    end
    is_active = cfg.is_active;

    mon = fifo_monitor::type_id::create("mon", this);
    if (is_active == UVM_ACTIVE) begin
      seqr = fifo_sequencer::type_id::create("seqr", this);
      drv  = fifo_driver::type_id::create("drv", this);
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (is_active == UVM_ACTIVE)
      drv.seq_item_port.connect(seqr.seq_item_export);
  endfunction
endclass
