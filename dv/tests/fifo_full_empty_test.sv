class fifo_full_empty_test extends fifo_base_test;
  `uvm_component_utils(fifo_full_empty_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task test_body();
    fifo_full_empty_seq seq;
    seq = fifo_full_empty_seq::type_id::create("seq");
    seq.start(env.agent.seqr);
  endtask
endclass
