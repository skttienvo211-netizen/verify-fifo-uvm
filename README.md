# FIFO Đồng Bộ (8-bit × 4) — Thiết Kế RTL & Xác Minh Bằng UVM

Thiết kế RTL FIFO đồng bộ một clock ([`rtl/fifo_sync.sv`](rtl/fifo_sync.sv)) và môi trường xác minh SystemVerilog/UVM có cấu trúc module hóa theo từng thành phần (`dv/`), chạy trên **Verilator 5.052 + Accellera UVM 1800.2-2020.3.2**.

## Tóm tắt thiết kế

- **Tham số:** `DATA_W = 8`, `DEPTH = 4`, `AF_THRESH = DEPTH - 1`, `AE_THRESH = 1`.
- **Clock & Reset:** một clock `clk` (lấy mẫu ở sườn lên), reset bất đồng bộ mức thấp `rst_n`.
- **Quy tắc đọc/ghi:** dùng `full`/`empty` trước sườn clock (`wr_en && !full`, `rd_en && !empty`). Ngõ ra `rdata` đi qua thanh ghi (độ trễ đọc 1 chu kỳ, giữ giá trị cũ khi không đọc hợp lệ).
- **Đọc + ghi đồng thời:** khi `empty` → chỉ ghi; khi `full` → chỉ đọc; ở mức trung gian → chấp nhận cả hai.
- **Cờ trạng thái & lỗi:** `full`, `empty`, `almost_full`, `almost_empty`, `level`, cùng cờ xung 1 chu kỳ `overflow` / `underflow` không làm hỏng dữ liệu đang lưu.

## Kiến trúc Testbench

![Kiến trúc Testbench UVM](docs/image/uvm_architecture.png)

## Cấu trúc thư mục

```text
fifo_uvm_lab/
├── README.md
├── docs/                          # Tài liệu PDF (đặc tả & thiết kế RTL), kế hoạch & báo cáo xác minh
├── rtl/
│   └── fifo_sync.sv               # Mã nguồn RTL FIFO đồng bộ
├── dv/
│   ├── fifo_params_pkg.sv         # Tham số dùng chung cho DUT và testbench
│   ├── if/fifo_if.sv              # Interface tín hiệu
│   ├── agent/                     # seq_item, cfg, sequencer, driver, monitor, agent
│   ├── env/                       # env_cfg, ref_model, scoreboard, coverage, env
│   ├── seq_lib/                   # base, smoke, full_empty, simul_rw, reset, rand
│   ├── tests/                     # base_test + 6 bài test
│   ├── sva/fifo_sva.sv            # SVA assert & cover property ở cổng DUT
│   ├── tb/tb_top.sv               # Top-level testbench
│   └── rtl_check/                 # Testbench nhanh không dùng UVM (Icarus Verilog)
└── sim/                           # Makefile & danh sách file biên dịch
```



## Cách chạy 

Yêu cầu (Ubuntu/Linux): Verilator >= 5.02x (đã kiểm chứng trên 5.052), Accellera UVM 1800.2-2020.3.2 (UVM_HOME trỏ tới thư mục src/ chứa uvm_pkg.sv), g++, make (tùy chọn: gtkwave để xem sóng).

```bash
cd fifo_uvm_lab/sim
export UVM_HOME=/duong/dan/toi/uvm-2020.3.2/src   # Thay bang duong dan that tren may ban

make lint                        # Kiem tra lint RTL voi Verilator -Wall (0 warning)
make sim TEST=fifo_smoke_test    # Chay mot bai test UVM (tuy chon)
make regress                     # Chay toan bo directed tests + 8 seed random
make coverage                    # Gop coverage va annotate rieng RTL
make bug_hunt                    # Chen 5 loi mau vao RTL de thu kha nang phat hien
make waves TEST=fifo_smoke_test  # Xuat ../fifo.vcd -> xem mô phỏng bằng cách : gtkwave ../fifo.vcd
make clean                       # Dọn cac file build, log va waveform tam
```

## Kết quả xác minh

| Hạng mục | Kết quả |
|---|---|
| RTL Lint (`make lint`) | **0 warning / 0 error** |
| UVM Regression (`make regress`) | **13 / 13 PASS** (`UVM_ERROR=0`, `UVM_FATAL=0`, `mismatches=0`) |
| Functional Coverage (`make coverage`) | **100.0% (73 / 73 bins)** |
| SVA Cover Properties (`fifo_sva`) | **4 / 4 (100.0%)** |
| Độ phủ riêng RTL (`fifo_sync.sv`) | **0 dòng `%00` chưa phủ** (`--annotate-all --annotate-min 1`) |
| Mutation Testing (`make bug_hunt`) | **5 / 5 lỗi bị bắt** (`missed mutations: 0`) |

**Waveform mô phỏng thực tế trên GTKWave** 

![Waveform GTKWave](docs/image/waveform.jpg)

## Giới hạn

- FIFO đồng bộ một clock, không dùng cho bài toán khác miền clock (CDC).
- Biên dịch với `+define+UVM_NO_DPI` trên Verilator; chưa chạy chéo trên simulator thương mại (Questa/VCS/Xcelium).
