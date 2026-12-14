class fifo_env extends uvm_env;
  `uvm_component_utils(fifo_env)

  fifo_env_cfg    cfg;
  fifo_agent      agent;
  fifo_scoreboard sb;
  fifo_coverage   cov;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(fifo_env_cfg)::get(this, "", "cfg", cfg)) begin
      `uvm_info("ENV", "No fifo_env_cfg in config_db, using defaults", UVM_MEDIUM)
      cfg = fifo_env_cfg::type_id::create("cfg");
    end

    agent         = fifo_agent::type_id::create("agent", this);
    agent.cfg     = cfg.agent_cfg;

    if (cfg.has_scoreboard) begin
      sb     = fifo_scoreboard::type_id::create("sb", this);
      sb.cfg = cfg;
    end
    if (cfg.has_coverage) begin
      cov     = fifo_coverage::type_id::create("cov", this);
      cov.cfg = cfg;
    end
  endfunction

  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);
    if (cfg.has_scoreboard) agent.mon.ap.connect(sb.analysis_export);
    if (cfg.has_coverage)   agent.mon.ap.connect(cov.analysis_export);
  endfunction
endclass
