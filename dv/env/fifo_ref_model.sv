// Mo hinh chuan dung queue, tu quyet dinh trang thai theo dac ta
class fifo_ref_model;
  int unsigned     depth;
  int unsigned     af_thresh;
  int unsigned     ae_thresh;

  bit [DATA_W-1:0] q[$];
  bit [DATA_W-1:0] rdata;
  bit              overflow;
  bit              underflow;

  bit              last_wr_accepted;
  bit              last_rd_accepted;

  function new(int unsigned depth, int unsigned af_thresh, int unsigned ae_thresh);
    this.depth     = depth;
    this.af_thresh = af_thresh;
    this.ae_thresh = ae_thresh;
    reset();
  endfunction

  function void reset();
    q.delete();
    rdata            = '0;
    overflow         = 1'b0;
    underflow        = 1'b0;
    last_wr_accepted = 1'b0;
    last_rd_accepted = 1'b0;
  endfunction

  function int unsigned level();
    return q.size();
  endfunction

  function bit is_full();
    return (q.size() == depth);
  endfunction

  function bit is_empty();
    return (q.size() == 0);
  endfunction

  function bit is_almost_full();
    return (q.size() >= af_thresh);
  endfunction

  function bit is_almost_empty();
    return (q.size() <= ae_thresh);
  endfunction

  function void step(bit wr, bit rd, bit [DATA_W-1:0] data);
    bit was_full;
    bit was_empty;
    was_full  = is_full();
    was_empty = is_empty();

    last_wr_accepted = wr && !was_full;
    last_rd_accepted = rd && !was_empty;
    overflow         = wr && was_full;
    underflow        = rd && was_empty;

    // Doc truoc de khi doc+ghi dong thoi van lay dung phan tu cu nhat
    if (last_rd_accepted) rdata = q.pop_front();
    if (last_wr_accepted) q.push_back(data);
  endfunction
endclass
