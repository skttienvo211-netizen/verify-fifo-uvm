# 03 — Kế hoạch xác minh (Verification Plan)

Phạm vi: xác minh `fifo_sync` (`DATA_W=8`, `DEPTH=4`, `AF_THRESH=3`, `AE_THRESH=1`) theo [`01_fifo_spec.md`](01_fifo_spec.md).

## 1. Kiến trúc testbench

```mermaid
flowchart LR
  subgraph TEST["fifo_*_test (extends fifo_base_test)"]
    SEQ["sequences (seq_lib)"]
    subgraph ENV["fifo_env"]
      subgraph AGT["fifo_agent"]
        SQR[fifo_sequencer] --> DRV[fifo_driver]
        MON[fifo_monitor]
      end
      MON -- "analysis port" --> SB["fifo_scoreboard + fifo_ref_model"]
      MON -- "analysis port" --> COV["fifo_coverage (uvm_subscriber)"]
    end
    SEQ --> SQR
  end
  DRV --> IF["fifo_if"] --> DUT["fifo_sync (RTL)"]
  DUT --> IF --> MON
  SVA["fifo_sva (port-level)"] -.-> DUT
```

- **Quy ước thời gian:** `fifo_driver` đặt lệnh ở **sườn xuống** (lệnh reset kéo `rst_n = 0` sau sườn xuống 1 ns), `fifo_monitor` lấy yêu cầu + cờ `pre` ở **sườn lên** và output `post` ở **sườn xuống kế tiếp** để tránh race.
- **Reference model (`fifo_ref_model`):** hàng đợi độc lập theo spec, không dùng cờ của DUT để dự đoán hành vi; `fifo_scoreboard` đối chiếu toàn bộ 8 đầu ra mỗi chu kỳ.

## 2. Test list

| Test | Sequence | Mục tiêu |
|---|---|---|
| `fifo_smoke_test` | `fifo_smoke_seq` | Ghi/đọc đơn, thứ tự FIFO, dữ liệu biên (`00`, `FF`, `AA`, `55`) |
| `fifo_full_empty_test` | `fifo_full_empty_seq` | Đầy, rỗng, overflow/underflow nhiều chu kỳ, wrap con trỏ |
| `fifo_simul_rw_test` | `fifo_simul_rw_seq` | Đọc+ghi đồng thời tại rỗng / trung gian / đầy |
| `fifo_reset_test` | `fifo_reset_seq` | Reset giữa chừng ở mọi mức đầy, có/không kèm traffic |
| `fifo_rand_test` | `fifo_rand_seq` | Ngẫu nhiên 4 pha (cân bằng / thiên ghi / thiên đọc / có reset) trên nhiều seed |
| `fifo_all_test` | tất cả | Chạy nối tiếp toàn bộ sequence để đóng coverage và chạy `bug_hunt` |

## 3. Bảng truy vết: đặc tả → kiểm tra → coverage

| Spec | Nội dung | Test chính | Cơ chế kiểm tra | Coverage |
|---|---|---|---|---|
| F-01 | Idle, `rdata` giữ | smoke | scoreboard, SVA `a_rdata_hold` | `cg_ops` (`wr=0, rd=0`) |
| F-02 | Ghi bình thường | smoke, full_empty | scoreboard, SVA `a_level_update` | `cg_ops` (`wr=1, rd=0`) |
| F-03 | Ghi khi đầy → overflow | full_empty | scoreboard, SVA `a_overflow_*` | `cg_flags.cp_ovf`, `cg_ops` |
| F-04 | Đọc bình thường | smoke, full_empty | scoreboard, SVA | `cg_ops` (`wr=0, rd=1`) |
| F-05 | Đọc khi rỗng → underflow | full_empty | scoreboard, SVA `a_underflow_*` | `cg_flags.cp_unf`, `cg_ops` |
| F-06 | Đọc+ghi mức trung gian | simul_rw | scoreboard | `cg_ops` (`1..3 × 1 × 1`) |
| F-07 | Đọc+ghi khi rỗng | simul_rw | scoreboard, SVA | `cg_ops` (`0 × 1 × 1`), `x_unf_wr` |
| F-08 | Đọc+ghi khi đầy | simul_rw | scoreboard, SVA | `cg_ops` (`4 × 1 × 1`), `x_ovf_rd` |
| F-09 | Reset bất đồng bộ | reset | scoreboard, SVA `a_reset_state` | `cg_reset` (`0..4 × wr`) |
| F-10, F-11 | Thứ tự FIFO, lọc dữ liệu lỗi | mọi test | scoreboard (`rdata` vs queue) | `cg_data` |

## 4. Functional coverage & SVA

- **Covergroups (`fifo_coverage`):** `cg_ops` (20 cross + 9 bin đơn cho mọi mức `0..4`), `cg_reset` (10 cross + 9 bin đơn), `cg_data` (`00`, `FF`, `AA`, `55`, `other`), `cg_flags` (`almost_full`, `almost_empty`, `overflow`, `underflow` và cross với `wr/rd`).
- **SVA (`fifo_sva`):** 14 `assert property` (reset, giới hạn `level`, định nghĩa cờ, cập nhật `level`, xung `overflow`/`underflow` 1 chu kỳ, `rdata` giữ khi không đọc, no-X) và 4 `cover property`.
- **Đóng coverage:** đạt 100% functional coverage, 4/4 SVA cover property, 0 dòng `%00` trong `sim/coverage_annotated/fifo_sync.sv` và bắt 5/5 mutation ở `make bug_hunt`.
