# 02 — Thiết kế vi kiến trúc & RTL (`fifo_sync`)

Thiết kế RTL ([`rtl/fifo_sync.sv`](../rtl/fifo_sync.sv)) bám theo đặc tả [`01_fifo_spec.md`](01_fifo_spec.md).

## 1. Sơ đồ khối

```mermaid
flowchart LR
  wr_en --> DW["do_write = wr_en AND NOT full"]
  rd_en --> DR["do_read = rd_en AND NOT empty"]
  DW --> WP["wr_ptr (PTR_W bit)"]
  DR --> RP["rd_ptr (PTR_W bit)"]
  DW --> LV["level (LEVEL_W bit)"]
  DR --> LV
  wdata --> MEM[("mem[0..DEPTH-1]<br/>DATA_W bit, không reset")]
  WP -->|"địa chỉ ghi"| MEM
  DW -->|"write enable"| MEM
  RP -->|"địa chỉ đọc"| MEM
  MEM --> RD["rdata register<br/>(nạp khi do_read)"]
  LV --> FL["full / empty / almost_full / almost_empty"]
  FL -->|"full, empty (pre-edge)"| DW
  FL -->|"full, empty (pre-edge)"| DR
  DW --> OV["overflow / underflow register"]
  DR --> OV
  LV --> level
```

| Khối | Mô tả |
|---|---|
| `mem` | Mảng `DEPTH × DATA_W`, ghi đồng bộ khi `do_write`, không có reset |
| `wr_ptr`, `rd_ptr` | Con trỏ vòng `PTR_W = clog2(DEPTH)` bit, quay về 0 khi chạm `DEPTH - 1` |
| `level` | Thanh ghi đếm số phần tử hiện có (`LEVEL_W = clog2(DEPTH + 1)` bit) |
| Cờ trạng thái | `empty`, `full`, `almost_full`, `almost_empty` suy trực tiếp từ `level` |
| `rdata` | Thanh ghi xuất dữ liệu, chỉ nạp mới khi `do_read` |
| `overflow`, `underflow` | Thanh ghi 1 bit báo sự kiện bị từ chối trong 1 chu kỳ |

## 2. Vì sao chọn thiết kế này

Mình dùng thanh ghi đếm `level` thay vì con trỏ mở rộng thêm 1 bit MSB vì spec cần xuất trực tiếp `level` và các cờ ngưỡng `almost_full`/`almost_empty`, đồng thời giữ được thiết kế gọn với cả những `DEPTH` không phải lũy thừa của 2. Đầu ra `rdata` được đặt qua flip-flop và giữ nguyên khi không đọc để cắt đường tổ hợp từ mảng nhớ ra cổng ngoài, giúp cải thiện timing dù phải đánh đổi độ trễ đọc 1 chu kỳ. Quyết định chấp nhận đọc/ghi dùng giá trị `full`/`empty` trước sườn clock nhằm tránh tạo vòng tổ hợp từ `rd_en` sang `full`, còn mảng nhớ `mem` được tách khỏi khối reset để tiết kiệm diện tích phần cứng vì dữ liệu cũ hoàn toàn không thể đọc ra khi `empty = 1`.

## 3. Kiểm tra tĩnh & Sanity check

- **Lint (`make lint`):** `verilator --lint-only -Wall` đạt 0 warning / 0 error.
- **Sanity check (`make rtl_check`):** [`dv/rtl_check/tb_fifo_sync_basic.sv`](../dv/rtl_check/tb_fifo_sync_basic.sv) kiểm tra nhanh RTL không cần UVM trên Icarus Verilog (2093 chu kỳ, 0 lỗi).
