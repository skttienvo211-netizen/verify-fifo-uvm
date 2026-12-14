// Lai tin hieu o suon xuong; lenh reset keo rst_n xuong 0 sau suon xuong 1ns
class fifo_driver extends uvm_driver #(fifo_seq_item);
  `uvm_component_utils(fifo_driver)

  virtual fifo_if vif;

  function new(string name, uvm_component parent);
    super.new(name, parent);
  endfunction

  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    if (!uvm_config_db #(virtual fifo_if)::get(this, "", "vif", vif))
      `uvm_fatal("NOVIF", "fifo_driver did not receive virtual interface")
  endfunction

  task run_phase(uvm_phase phase);
    fifo_seq_item req;
    vif.rst_n = 1'b1;
    vif.wr_en = 1'b0;
    vif.rd_en = 1'b0;
    vif.wdata = '0;

    // Reset ban dau ngay khi vao run_phase de run_test() bat dau dung tai t=0
    #1ns;
    vif.rst_n = 1'b0;
    repeat (3) @(negedge vif.clk);
    vif.rst_n = 1'b1;

    forever begin
      seq_item_port.get_next_item(req);
      @(negedge vif.clk);
      vif.wr_en = req.wr_en;
      vif.rd_en = req.rd_en;
      vif.wdata = req.wdata;
      if (req.do_reset) begin
        #1ns;
        vif.rst_n = 1'b0;
      end else begin
        vif.rst_n = 1'b1;
      end
      @(posedge vif.clk);
      seq_item_port.item_done();
    end
  endtask
endclass
