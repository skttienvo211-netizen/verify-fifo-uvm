class fifo_env_cfg extends uvm_object;
  int unsigned   depth     = DEPTH;
  int unsigned   af_thresh = AF_THRESH;
  int unsigned   ae_thresh = AE_THRESH;

  bit            has_scoreboard = 1'b1;
  bit            has_coverage   = 1'b1;

  fifo_agent_cfg agent_cfg;

  `uvm_object_utils(fifo_env_cfg)

  function new(string name = "fifo_env_cfg");
    super.new(name);
    agent_cfg = fifo_agent_cfg::type_id::create("agent_cfg");
  endfunction
endclass
