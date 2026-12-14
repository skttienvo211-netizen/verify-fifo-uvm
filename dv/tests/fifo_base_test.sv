class fifo_base_test extends uvm_test;
  `uvm_component_utils(fifo_base_test)

  fifo_env        env;
  fifo_env_cfg    cfg;
  virtual fifo_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual fifo_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "fifo_base_test did not receive virtual interface")

    cfg = fifo_env_cfg::type_id::create("cfg");
    uvm_config_db #(fifo_env_cfg)::set(this, "env", "cfg", cfg);
    env = fifo_env::type_id::create("env", this);
  endfunction

  function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    uvm_top.print_topology();
  endfunction

  virtual task test_body();
  endtask

  task run_phase(uvm_phase phase);
    phase.raise_objection(this, "test running");
    test_body();
    // Cho monitor thu thap not cac chu ky cuoi truoc khi ket thuc
    repeat (3) @(posedge vif.clk);
    @(negedge vif.clk);
    phase.drop_objection(this, "test finished");
  endtask

  function void report_phase(uvm_phase phase);
    uvm_report_server svr;
    super.report_phase(phase);
    svr = uvm_report_server::get_server();
    if (svr.get_severity_count(UVM_ERROR) + svr.get_severity_count(UVM_FATAL) == 0)
      `uvm_info("RESULT", $sformatf("*** TEST PASSED: %s ***", get_type_name()), UVM_NONE)
    else
      `uvm_info("RESULT", $sformatf("*** TEST FAILED: %s ***", get_type_name()), UVM_NONE)
  endfunction
endclass
