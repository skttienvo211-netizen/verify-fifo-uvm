// Chay lan luot tat ca sequence de dong coverage
class fifo_all_test extends fifo_base_test;
  `uvm_component_utils(fifo_all_test)

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  virtual task test_body();
    fifo_smoke_seq      smoke;
    fifo_full_empty_seq full_empty;
    fifo_simul_rw_seq   simul_rw;
    fifo_reset_seq      reset_seq;
    fifo_rand_seq       rand_seq;

    smoke      = fifo_smoke_seq::type_id::create("smoke");
    full_empty = fifo_full_empty_seq::type_id::create("full_empty");
    simul_rw   = fifo_simul_rw_seq::type_id::create("simul_rw");
    reset_seq  = fifo_reset_seq::type_id::create("reset_seq");
    rand_seq   = fifo_rand_seq::type_id::create("rand_seq");
    rand_seq.n_rounds = 8;

    smoke.start(env.agent.seqr);
    full_empty.start(env.agent.seqr);
    simul_rw.start(env.agent.seqr);
    reset_seq.start(env.agent.seqr);
    rand_seq.start(env.agent.seqr);
  endtask
endclass
