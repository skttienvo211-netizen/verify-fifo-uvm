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

- **Dùng bộ đếm `level` thay vì con trỏ thêm bit MSB:** hỗ trợ xuất trực tiếp `level`, `almost_full`, `almost_empty` mà không cần bộ trừ và hoạt động gọn với mọi giá trị `DEPTH` (kể cả không phải lũy thừa của 2).
- **Thanh ghi ở ngõ ra `rdata`:** cắt đường tổ hợp từ mảng nhớ ra cổng ngoài để cải thiện timing (đánh đổi độ trễ đọc 1 chu kỳ) và tự động giữ nguyên giá trị cũ khi không có lệnh đọc hợp lệ.
- **Kiểm tra `full`/`empty` trước sườn clock:** tránh tạo đường tổ hợp từ `rd_en` sang `full` (không đọc để mở chỗ ghi trong cùng một chu kỳ).
- **Không reset mảng nhớ `mem`:** chỉ reset con trỏ và `level` về 0 là đủ vì dữ liệu cũ không thể đọc ra khi `empty = 1`, giúp tiết kiệm diện tích phần cứng.
