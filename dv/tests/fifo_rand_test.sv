// Chay ngau nhien voi seed tuy chon (+verilator+seed=<n>)
class fifo_rand_test extends fifo_base_test;
  `uvm_component_utils(fifo_rand_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task test_body();
    fifo_rand_seq seq;
    seq = fifo_rand_seq::type_id::create("seq");
    seq.n_rounds = 8;
    seq.start(env.agent.seqr);
  endtask
endclass
