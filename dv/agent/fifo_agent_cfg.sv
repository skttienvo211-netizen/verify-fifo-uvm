class fifo_agent_cfg extends uvm_object;
  uvm_active_passive_enum is_active = UVM_ACTIVE;

  `uvm_object_utils(fifo_agent_cfg)

  function new(string name = "fifo_agent_cfg");
    super.new(name);
  endfunction
endclass
