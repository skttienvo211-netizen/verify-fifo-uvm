# FIFO Đồng Bộ (8-bit × 4) — Thiết Kế RTL & Xác Minh Bằng UVM

Thiết kế RTL FIFO đồng bộ một clock ([`rtl/fifo_sync.sv`](rtl/fifo_sync.sv)) và môi trường xác minh SystemVerilog/UVM phân lớp (`dv/`), chạy trên **Verilator 5.052 + Accellera UVM 1800.2-2020.3.2**.

## Tóm tắt thiết kế

- **Tham số:** `DATA_W = 8`, `DEPTH = 4`, `AF_THRESH = DEPTH - 1`, `AE_THRESH = 1`.
- **Clock & Reset:** một clock `clk` (lấy mẫu ở sườn lên), reset bất đồng bộ mức thấp `rst_n`.
- **Quy tắc đọc/ghi:** dùng `full`/`empty` trước sườn clock (`wr_en && !full`, `rd_en && !empty`). Ngõ ra `rdata` đi qua thanh ghi (độ trễ đọc 1 chu kỳ, giữ giá trị cũ khi không đọc hợp lệ).
- **Đọc + ghi đồng thời:** khi `empty` → chỉ ghi; khi `full` → chỉ đọc; ở mức trung gian → chấp nhận cả hai.
- **Cờ trạng thái & lỗi:** `full`, `empty`, `almost_full`, `almost_empty`, `level`, cùng cờ xung 1 chu kỳ `overflow` / `underflow` không làm hỏng dữ liệu đang lưu.

## Cấu trúc thư mục

![Kiến trúc Testbench UVM](docs/images/uvm_architecture.png)

```text
fifo_uvm_lab/
├── README.md
├── docs/                          # Đặc tả, vi kiến trúc, kế hoạch, báo cáo & ảnh kết quả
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

## Tài liệu

1. [Đặc tả thiết kế](docs/01_fifo_spec.md) — tham số, cổng, bảng hoạt động `F-01`…`F-11`, waveform
2. [Thiết kế vi kiến trúc](docs/02_fifo_microarch.md) — sơ đồ khối và lý do chọn thiết kế
3. [Kế hoạch xác minh](docs/03_verification_plan.md) — kiến trúc UVM, test list, bảng truy vết, coverage & SVA
4. [Báo cáo xác minh](docs/04_verification_report.md) — ảnh chạy thực tế, kết quả regression, độ phủ RTL và mutation

## Cách chạy

Yêu cầu: **Verilator 5.x**, **Accellera UVM 2020.3.x** (`UVM_HOME` trỏ tới thư mục `src/` chứa `uvm_pkg.sv`), `g++` và `make` (tùy chọn: `iverilog` cho `rtl_check`, `gtkwave` để xem sóng).

```bash
export UVM_HOME=/path/to/uvm-2020.3.2/src
cd sim
make lint                        # Kiểm tra lint RTL với Verilator -Wall (0 warning)
make rtl_check                   # Test nhanh RTL không dùng UVM (iverilog)
make sim TEST=fifo_smoke_test    # Chạy một bài test UVM
make regress                     # Chạy toàn bộ directed tests + 8 seed random
make coverage                    # Gộp coverage và annotate riêng RTL
make bug_hunt                    # Tiêm 5 lỗi vào RTL; testbench phải bắt được hết
make waves TEST=fifo_smoke_test  # Xuất fifo.vcd để mở bằng GTKWave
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

### Ảnh chạy thực tế

**Waveform trên GTKWave:**

![Waveform GTKWave](docs/images/waveform.jpg)

**Kết quả `make regress` (13/13 PASS) & `make coverage` (100% covergroup, 4/4 SVA):**

![UVM Regression](docs/images/make_regress.jpg)

![Coverage Summary](docs/images/make_coverage.jpg)

**Kết quả `make bug_hunt` (5/5 mutation bị bắt):**

![Bug Hunt](docs/images/make_bug_hunt.jpg)

Chi tiết xem thêm tại [docs/04_verification_report.md](docs/04_verification_report.md).

## Giới hạn

- FIFO đồng bộ một clock, không dùng cho bài toán khác miền clock (CDC).
- Biên dịch với `+define+UVM_NO_DPI` trên Verilator; chưa chạy chéo trên simulator thương mại (Questa/VCS/Xcelium).
