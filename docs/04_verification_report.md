# 04 — Báo cáo xác minh

## 1. Môi trường & RTL Lint

- **Simulator UVM:** Verilator 5.052 + Accellera UVM `1800.2-2020.3.2` (`UVM_NO_DPI`)
- **Sanity check không UVM:** `make rtl_check` (Icarus Verilog 12.0) → **PASS** (2093 chu kỳ, 0 lỗi)
- **RTL Lint (`make lint`):** `verilator --lint-only -Wall` → **0 warning / 0 error**

![make lint](images/make_lint.jpg)

## 2. UVM Regression (`make regress`)

Toàn bộ **13/13** lần chạy đều **PASS**, `UVM_ERROR = 0`, `UVM_FATAL = 0`, `mismatches = 0`:

| Test | Seed | Số chu kỳ | Lượt đọc kiểm tra | Kết quả |
|---|---:|---:|---:|---|
| `fifo_smoke_test` | 1 | 28 | 8 | **PASS** |
| `fifo_full_empty_test` | 1 | 115 | 46 | **PASS** |
| `fifo_simul_rw_test` | 1 | 55 | 28 | **PASS** |
| `fifo_reset_test` | 1 | 148 | 41 | **PASS** |
| `fifo_all_test` | 1 | 2246 | 780 | **PASS** |
| `fifo_rand_test` | 1–8 (8 seed) | 1928 / seed | 634–686 / seed | **PASS (8/8)** |

![make regress](images/make_regress.jpg)

## 3. Độ phủ (Coverage)

| Chỉ số | Kết quả |
|---|---|
| Functional coverage (`cg_ops`, `cg_reset`, `cg_data`, `cg_flags`) | **100.0% (73 / 73 bins)** |
| SVA cover properties (`fifo_sva`) | **100.0% (4 / 4)** |
| Toggle coverage | **100.0% (256 / 256)** |
| Độ phủ riêng RTL (`sim/coverage_annotated/fifo_sync.sv`, `--annotate-all --annotate-min 1`) | **0 dòng `%00` chưa phủ** — mọi nhánh `if/else`, `case` (`4,400` / `3,569` / `7,813`), reset (`3,369`) và mọi cổng RTL đều đã chạy qua |

![make coverage](images/make_coverage.jpg)

## 4. Mutation Testing (`make bug_hunt`)

Cả **5/5** lỗi cố ý tiêm vào RTL đều bị phát hiện (`missed mutations: 0`):

| Mutation | Bị bắt bởi Scoreboard | Bị bắt bởi SVA (dừng mô phỏng) |
|---|---|---|
| `FIFO_BUG_WRITE_WHEN_FULL` | `[FIFO_LEVEL]`, `[FIFO_FULL]` | `sva.a_level_range` @ 305 ns |
| `FIFO_BUG_READ_WHEN_EMPTY` | `[FIFO_RDATA]`, `[FIFO_LEVEL]`, `[FIFO_EMPTY]`, `[FIFO_ALMOST_*]` | `sva.a_level_range` @ 375 ns |
| `FIFO_BUG_SIMUL_RW_FULL` | `[FIFO_LEVEL]`, `[FIFO_FULL]` | `sva.a_level_update` @ 1605 ns |
| `FIFO_BUG_AF_OFF_BY_ONE` | `[FIFO_ALMOST_FULL]` | `sva.a_af_def` @ 135 ns |
| `FIFO_BUG_RDATA_NOT_HELD` | `[FIFO_RDATA]` | `sva.a_rdata_hold` @ 45 ns |

![make bug_hunt](images/make_bug_hunt.jpg)

## 5. Waveform (`make waves`)

![Waveform GTKWave](images/waveform.jpg)

## 6. Hạn chế

- Verilator chạy với `+define+UVM_NO_DPI` nên còn 2 UVM runtime warning (`NO_DPI_USED`, `NO_VISIT_CHECK`).
- Chưa chạy kiểm tra chéo trên simulator thương mại (Questa, VCS hoặc Xcelium).
