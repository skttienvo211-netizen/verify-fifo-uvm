// Testbench SystemVerilog thuan (khong UVM) de kiem tra nhanh RTL
`timescale 1ns/1ps
module tb_fifo_sync_basic;
  localparam int DATA_W = 8;
  localparam int DEPTH  = 4;
  localparam int AF     = DEPTH - 1;
  localparam int AE     = 1;
  localparam int LEVEL_W = $clog2(DEPTH + 1);

  logic              clk = 1'b0;
  logic              rst_n;
  logic              wr_en, rd_en;
  logic [DATA_W-1:0] wdata, rdata;
  logic              full, empty, almost_full, almost_empty, overflow, underflow;
  logic [LEVEL_W-1:0] level;

  always #5 clk = ~clk;

  fifo_sync #(.DATA_W(DATA_W), .DEPTH(DEPTH), .AF_THRESH(AF), .AE_THRESH(AE)) dut (
    .clk, .rst_n, .wr_en, .wdata, .rd_en, .rdata,
    .full, .empty, .almost_full, .almost_empty, .level, .overflow, .underflow
  );

  // Mo hinh tham chieu
  bit [DATA_W-1:0] q [$];
  bit [DATA_W-1:0] exp_rdata;
  bit              exp_ovf, exp_unf;
  int              errors = 0;
  int              checks = 0;
  bit              trace  = 0;
  int              cyc    = 0;

  task automatic model_reset();
    q.delete();
    exp_rdata = '0;
    exp_ovf   = 0;
    exp_unf   = 0;
  endtask

  task automatic model_step(input bit wr, input bit rd, input bit [DATA_W-1:0] d);
    bit was_full, was_empty;
    was_full  = (q.size() == DEPTH);
    was_empty = (q.size() == 0);
    exp_ovf = wr && was_full;
    exp_unf = rd && was_empty;
    if (rd && !was_empty) exp_rdata = q.pop_front();
    if (wr && !was_full)  q.push_back(d);
  endtask

  task automatic check_outputs(input string tag);
    int n;
    n = q.size();
    checks++;
    if (rdata        !== exp_rdata)      begin errors++; $display("[%0t] ERR %s rdata   dut=%02h exp=%02h", $time, tag, rdata, exp_rdata); end
    if (level        !== LEVEL_W'(n))    begin errors++; $display("[%0t] ERR %s level   dut=%0d exp=%0d", $time, tag, level, n); end
    if (full         !== (n == DEPTH))   begin errors++; $display("[%0t] ERR %s full    dut=%0b", $time, tag, full); end
    if (empty        !== (n == 0))       begin errors++; $display("[%0t] ERR %s empty   dut=%0b", $time, tag, empty); end
    if (almost_full  !== (n >= AF))      begin errors++; $display("[%0t] ERR %s a_full  dut=%0b", $time, tag, almost_full); end
    if (almost_empty !== (n <= AE))      begin errors++; $display("[%0t] ERR %s a_empty dut=%0b", $time, tag, almost_empty); end
    if (overflow     !== exp_ovf)        begin errors++; $display("[%0t] ERR %s ovf     dut=%0b exp=%0b", $time, tag, overflow, exp_ovf); end
    if (underflow    !== exp_unf)        begin errors++; $display("[%0t] ERR %s unf     dut=%0b exp=%0b", $time, tag, underflow, exp_unf); end
  endtask

  // Lai tin hieu o suon xuong, kiem tra ngo ra sau suon len
  task automatic cycle(input bit wr, input bit rd, input bit [DATA_W-1:0] d, input string tag = "");
    @(negedge clk);
    wr_en = wr; rd_en = rd; wdata = d;
    model_step(wr, rd, d);
    @(posedge clk);
    #1;
    check_outputs(tag);
    cyc++;
    if (trace)
      $display("%3d | wr=%0b rd=%0b wdata=%02h | rdata=%02h level=%0d full=%0b empty=%0b af=%0b ae=%0b ovf=%0b unf=%0b  %s",
               cyc, wr, rd, d, rdata, level, full, empty, almost_full, almost_empty, overflow, underflow, tag);
  endtask

  task automatic do_reset(input bit wr, input bit rd, input string tag = "reset");
    @(negedge clk);
    wr_en = wr; rd_en = rd; wdata = 8'hEE;
    #1 rst_n = 1'b0;
    model_reset();
    @(posedge clk);
    #1;
    check_outputs(tag);
    cyc++;
    if (trace)
      $display("%3d | wr=%0b rd=%0b wdata=ee | rdata=%02h level=%0d full=%0b empty=%0b af=%0b ae=%0b ovf=%0b unf=%0b  %s",
               cyc, wr, rd, rdata, level, full, empty, almost_full, almost_empty, overflow, underflow, tag);
    @(negedge clk);
    rst_n = 1'b1;
    wr_en = 0; rd_en = 0;
  endtask

  task automatic fill(input int n, input bit [DATA_W-1:0] base);
    for (int i = 0; i < n; i++) cycle(1, 0, base + DATA_W'(i), "fill");
  endtask

  task automatic drain(input int n);
    for (int i = 0; i < n; i++) cycle(0, 1, 8'h00, "drain");
  endtask

  initial begin
    if ($test$plusargs("TRACE")) trace = 1;

    rst_n = 1'b1; wr_en = 0; rd_en = 0; wdata = '0;
    #1 rst_n = 1'b0;
    model_reset();
    repeat (3) @(negedge clk);
    rst_n = 1'b1;
    check_outputs("after_reset");

    // Test day/rong va overflow/underflow
    fill(DEPTH, 8'h11);
    cycle(1, 0, 8'hEE, "overflow");
    cycle(1, 0, 8'hEF, "overflow");
    drain(DEPTH);
    cycle(0, 1, 8'h00, "underflow");
    cycle(0, 0, 8'h00, "idle");

    // Doc/ghi dong thoi tai cac muc
    cycle(1, 1, 8'hA5, "rw@empty");
    cycle(1, 1, 8'h3C, "rw@1");
    cycle(1, 1, 8'hC3, "rw@1");
    fill(DEPTH - 1, 8'h50);
    cycle(1, 1, 8'h99, "rw@full");
    drain(DEPTH);

    // Quay vong con tro nhieu lan
    for (int lap = 0; lap < 6; lap++) begin
      fill(3, 8'(lap * 16));
      drain(2);
      fill(2, 8'(lap * 16 + 8));
      drain(3);
    end

    // Reset giua chung khi co du lieu va lenh tren bus
    fill(3, 8'h70);
    do_reset(1, 1);
    cycle(0, 1, 8'h00, "read_after_reset");
    fill(2, 8'h80);
    drain(2);

    // Ngau nhien
    repeat (2000) begin
      bit wr, rd;
      int unsigned r;
      r  = $urandom_range(0, 99);
      wr = (r < 50);
      rd = ($urandom_range(0, 99) < 50);
      cycle(wr, rd, DATA_W'($urandom));
    end

    @(negedge clk);
    $display("--------------------------------------------------");
    $display("tb_fifo_sync_basic: %0d cycles checked, %0d errors", checks, errors);
    if (errors == 0) $display("TEST PASSED");
    else             $display("TEST FAILED");
    $finish;
  end
endmodule
