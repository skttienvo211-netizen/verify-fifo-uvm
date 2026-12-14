// FIFO dong bo 1 clock, reset bat dong bo muc thap, rdata tre 1 chu ky
module fifo_sync #(
  parameter int unsigned DATA_W    = 8,
  parameter int unsigned DEPTH     = 4,
  parameter int unsigned AF_THRESH = DEPTH - 1,
  parameter int unsigned AE_THRESH = 1,
  localparam int unsigned PTR_W    = $clog2(DEPTH),
  localparam int unsigned LEVEL_W  = $clog2(DEPTH + 1)
) (
  input  logic               clk,
  input  logic               rst_n,

  input  logic               wr_en,
  input  logic [DATA_W-1:0]  wdata,

  input  logic               rd_en,
  output logic [DATA_W-1:0]  rdata,

  output logic               full,
  output logic               empty,
  output logic               almost_full,
  output logic               almost_empty,
  output logic [LEVEL_W-1:0] level,
  output logic               overflow,
  output logic               underflow
);

  localparam logic [PTR_W-1:0]   LAST_PTR    = PTR_W'(DEPTH - 1);
  localparam logic [LEVEL_W-1:0] DEPTH_LEVEL = LEVEL_W'(DEPTH);
  localparam logic [LEVEL_W-1:0] AF_LEVEL    = LEVEL_W'(AF_THRESH);
  localparam logic [LEVEL_W-1:0] AE_LEVEL    = LEVEL_W'(AE_THRESH);

`ifndef SYNTHESIS
  initial begin
    if (DEPTH < 2)         $fatal(1, "fifo_sync: DEPTH must be >= 2");
    if (AF_THRESH > DEPTH) $fatal(1, "fifo_sync: AF_THRESH must be <= DEPTH");
    if (AE_THRESH > DEPTH) $fatal(1, "fifo_sync: AE_THRESH must be <= DEPTH");
  end
`endif

  logic [DATA_W-1:0] mem [0:DEPTH-1];
  logic [PTR_W-1:0]  wr_ptr;
  logic [PTR_W-1:0]  rd_ptr;

  logic do_write;
  logic do_read;

  assign empty = (level == '0);
  assign full  = (level == DEPTH_LEVEL);

`ifdef FIFO_BUG_AF_OFF_BY_ONE
  assign almost_full = (level >  AF_LEVEL);
`else
  assign almost_full = (level >= AF_LEVEL);
`endif
  assign almost_empty = (level <= AE_LEVEL);

  // Dung co full/empty truoc suon clock de quyet dinh chap nhan lenh
`ifdef FIFO_BUG_WRITE_WHEN_FULL
  assign do_write = wr_en;
`elsif FIFO_BUG_SIMUL_RW_FULL
  assign do_write = wr_en && (!full || rd_en);
`else
  assign do_write = wr_en && !full;
`endif

`ifdef FIFO_BUG_READ_WHEN_EMPTY
  assign do_read = rd_en;
`else
  assign do_read = rd_en && !empty;
`endif

  // Mang nho khong reset de tiet kiem dien tich
  always_ff @(posedge clk) begin
    if (do_write) mem[wr_ptr] <= wdata;
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      wr_ptr    <= '0;
      rd_ptr    <= '0;
      level     <= '0;
      rdata     <= '0;
      overflow  <= 1'b0;
      underflow <= 1'b0;
    end else begin
      // Co bao loi 1 chu ky khi ghi luc day hoac doc luc rong
      overflow  <= wr_en && full;
      underflow <= rd_en && empty;

      if (do_write) begin
        wr_ptr <= (wr_ptr == LAST_PTR) ? '0 : wr_ptr + 1'b1;
      end

`ifdef FIFO_BUG_RDATA_NOT_HELD
      rdata <= mem[rd_ptr];
      if (do_read) begin
        rd_ptr <= (rd_ptr == LAST_PTR) ? '0 : rd_ptr + 1'b1;
      end
`else
      if (do_read) begin
        rdata  <= mem[rd_ptr];
        rd_ptr <= (rd_ptr == LAST_PTR) ? '0 : rd_ptr + 1'b1;
      end
`endif

      case ({do_write, do_read})
        2'b10:   level <= level + 1'b1;
        2'b01:   level <= level - 1'b1;
        default: level <= level; // Nghi hoac doc+ghi dong thoi
      endcase
    end
  end

endmodule
