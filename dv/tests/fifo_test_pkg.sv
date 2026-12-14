package fifo_test_pkg;
  import uvm_pkg::*;
  import fifo_params_pkg::*;
  import fifo_agent_pkg::*;
  import fifo_env_pkg::*;
  import fifo_seq_pkg::*;
  `include "uvm_macros.svh"

  `include "fifo_base_test.sv"
  `include "fifo_smoke_test.sv"
  `include "fifo_full_empty_test.sv"
  `include "fifo_simul_rw_test.sv"
  `include "fifo_reset_test.sv"
  `include "fifo_rand_test.sv"
  `include "fifo_all_test.sv"
endpackage
