package fifo_seq_pkg;
  import uvm_pkg::*;
  import fifo_params_pkg::*;
  import fifo_agent_pkg::*;
  `include "uvm_macros.svh"

  `include "fifo_base_seq.sv"
  `include "fifo_smoke_seq.sv"
  `include "fifo_full_empty_seq.sv"
  `include "fifo_simul_rw_seq.sv"
  `include "fifo_reset_seq.sv"
  `include "fifo_rand_seq.sv"
endpackage
