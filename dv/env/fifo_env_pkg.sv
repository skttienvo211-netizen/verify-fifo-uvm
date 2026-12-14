package fifo_env_pkg;
  import uvm_pkg::*;
  import fifo_params_pkg::*;
  import fifo_agent_pkg::*;
  `include "uvm_macros.svh"

  `include "fifo_env_cfg.sv"
  `include "fifo_ref_model.sv"
  `include "fifo_scoreboard.sv"
  `include "fifo_coverage.sv"
  `include "fifo_env.sv"
endpackage
