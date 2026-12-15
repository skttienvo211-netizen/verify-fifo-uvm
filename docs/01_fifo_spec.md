# 01 — Đặc tả FIFO đồng bộ (`fifo_sync`)

> Tài liệu tham chiếu chính về hành vi của [`rtl/fifo_sync.sv`](../rtl/fifo_sync.sv). Các mã yêu cầu `F-xx` được truy vết sang test và SVA trong [`03_verification_plan.md`](03_verification_plan.md).

## 1. Tổng quan

`fifo_sync` là bộ đệm First-In-First-Out **một clock**, reset **bất đồng bộ** mức thấp `rst_n`, độ trễ đọc 1 chu kỳ (`rdata` registered).

![Slide 1: FIFO là gì](images/slide_01_fifo_la_gi.png)

**Ngoài phạm vi:** CDC / hai miền clock, show-ahead (FWFT), ECC/parity, flush đồng bộ.

## 2. Tham số

| Tham số | Mặc định | Ý nghĩa | Ràng buộc |
|---|---|---|---|
| `DATA_W` | 8 | Độ rộng dữ liệu | ≥ 1 |
| `DEPTH` | 4 | Số phần tử tối đa | ≥ 2 |
| `AF_THRESH` | `DEPTH-1` | `almost_full = 1` khi `level >= AF_THRESH` | ≤ `DEPTH` |
| `AE_THRESH` | 1 | `almost_empty = 1` khi `level <= AE_THRESH` | ≤ `DEPTH` |

`LEVEL_W = $clog2(DEPTH+1)` là độ rộng của `level` (3 bit với `DEPTH = 4`).

## 3. Cổng

| Cổng | Hướng | Độ rộng | Mô tả |
|---|---|---|---|
| `clk` | in | 1 | Clock, lấy mẫu ở sườn lên |
| `rst_n` | in | 1 | Reset bất đồng bộ, mức thấp |
| `wr_en` | in | 1 | Yêu cầu ghi |
| `wdata` | in | `DATA_W` | Dữ liệu ghi |
| `rd_en` | in | 1 | Yêu cầu đọc |
| `rdata` | out | `DATA_W` | Dữ liệu đọc (registered, trễ 1 chu kỳ; giữ nguyên khi không đọc hợp lệ; bằng 0 sau reset) |
| `full` | out | 1 | `level == DEPTH` |
| `empty` | out | 1 | `level == 0` |
| `almost_full` | out | 1 | `level >= AF_THRESH` |
| `almost_empty` | out | 1 | `level <= AE_THRESH` |
| `level` | out | `LEVEL_W` | Số phần tử đang lưu (`0` … `DEPTH`) |
| `overflow` | out | 1 | Lên 1 một chu kỳ sau khi ghi bị từ chối (`wr_en && full`) |
| `underflow` | out | 1 | Lên 1 một chu kỳ sau khi đọc bị từ chối (`rd_en && empty`) |

![Slide 2: Độ đầy và 4 đèn báo trạng thái](images/slide_02_den_trang_thai.png)

## 4. Quy tắc hoạt động

Tại mỗi sườn lên của `clk` (khi `rst_n = 1`), dùng `full`/`empty` **trước sườn**:

```text
write_accepted = wr_en && !full
read_accepted  = rd_en && !empty
```

| ID | Điều kiện (trước sườn) | `wr_en` | `rd_en` | Kết quả | `level` kế tiếp | Cờ sự kiện |
|---|---|:-:|:-:|---|---|---|
| **F-01** | bất kỳ | 0 | 0 | Không làm gì; `rdata` giữ nguyên | `level` | — |
| **F-02** | `!full` | 1 | 0 | Ghi `wdata` | `level+1` | — |
| **F-03** | `full` | 1 | 0 | Bỏ qua ghi, dữ liệu cũ không đổi | `level` | `overflow`=1 |
| **F-04** | `!empty` | 0 | 1 | `rdata` ← phần tử cũ nhất | `level-1` | — |
| **F-05** | `empty` | 0 | 1 | Bỏ qua đọc, `rdata` giữ nguyên | `level` | `underflow`=1 |
| **F-06** | `0 < level < DEPTH` | 1 | 1 | Chấp nhận cả hai | `level` | — |
| **F-07** | `empty` | 1 | 1 | Chỉ ghi; đọc bị từ chối | `level+1` | `underflow`=1 |
| **F-08** | `full` | 1 | 1 | Chỉ đọc; ghi bị từ chối | `level-1` | `overflow`=1 |
| **F-09** | `rst_n = 0` | x | x | Reset bất đồng bộ (thắng mọi lệnh cùng lúc) | 0 | cả hai = 0 |

- **F-10:** Thứ tự FIFO (ghi trước đọc trước).
- **F-11:** Dữ liệu ghi bị từ chối không bao giờ xuất hiện ở `rdata`.
- Khi `rst_n = 0`: `level = 0`, `empty = 1`, `full = 0`, `almost_empty = (0 <= AE_THRESH)`, `almost_full = 0`, `rdata = 0`, `overflow = underflow = 0`; nội dung mảng nhớ không reset.

![Slide 3: Bảo vệ dữ liệu khi overflow và underflow](images/slide_03_bao_ve_du_lieu.png)

![Slide 4: Đọc/ghi đồng thời và reset](images/slide_04_dong_thoi_va_reset.png)

## 5. Waveform & ví dụ theo chu kỳ

Ảnh sóng dưới đây trích từ bài test ngẫu nhiên `fifo_rand_test` trên GTKWave (minh họa trực quan pha reset, `underflow` khi đọc lúc `empty`, `full`, `overflow` khi ghi lúc đầy, đọc/ghi đồng thời và quay vòng con trỏ):

![Waveform GTKWave](images/waveform.jpg)

<details>
<summary>Bảng trace 19 chu kỳ từ kịch bản directed (<code>tb_fifo_sync_basic.sv +TRACE</code>, chuỗi dữ liệu <code>11..14, EE, EF</code>)</summary>

Giá trị output ghi nhận **ngay sau** sườn lên của mỗi chu kỳ (`DEPTH=4`, `AF_THRESH=3`, `AE_THRESH=1`; đây là kịch bản directed riêng, không phải đoạn sóng ở ảnh `fifo_rand_test` phía trên):

| Chu kỳ | wr | rd | wdata | rdata | level | full | empty | af | ae | ovf | unf | Ghi chú |
|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|:-:|---|
| 1 | 1 | 0 | 11 | 00 | 1 | 0 | 0 | 0 | 1 | 0 | 0 | F-02 |
| 2 | 1 | 0 | 12 | 00 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | |
| 3 | 1 | 0 | 13 | 00 | 3 | 0 | 0 | 1 | 0 | 0 | 0 | `almost_full` |
| 4 | 1 | 0 | 14 | 00 | 4 | 1 | 0 | 1 | 0 | 0 | 0 | `full` |
| 5 | 1 | 0 | EE | 00 | 4 | 1 | 0 | 1 | 0 | **1** | 0 | F-03: `EE` bị bỏ |
| 6 | 1 | 0 | EF | 00 | 4 | 1 | 0 | 1 | 0 | **1** | 0 | cờ lên mỗi chu kỳ bị từ chối |
| 7 | 0 | 1 | – | **11** | 3 | 0 | 0 | 1 | 0 | 0 | 0 | F-04, trả `11` |
| 8 | 0 | 1 | – | 12 | 2 | 0 | 0 | 0 | 0 | 0 | 0 | |
| 9 | 0 | 1 | – | 13 | 1 | 0 | 0 | 0 | 1 | 0 | 0 | |
| 10 | 0 | 1 | – | 14 | 0 | 0 | 1 | 0 | 1 | 0 | 0 | `empty` |
| 11 | 0 | 1 | – | 14 | 0 | 0 | 1 | 0 | 1 | 0 | **1** | F-05: `rdata` giữ `14` |
| 12 | 0 | 0 | – | 14 | 0 | 0 | 1 | 0 | 1 | 0 | 0 | F-01 |
| 13 | 1 | 1 | A5 | 14 | 1 | 0 | 0 | 0 | 1 | 0 | **1** | F-07: rỗng → chỉ ghi |
| 14 | 1 | 1 | 3C | **A5** | 1 | 0 | 0 | 0 | 1 | 0 | 0 | F-06: đọc `A5`, ghi `3C` |
| 15 | 1 | 1 | C3 | **3C** | 1 | 0 | 0 | 0 | 1 | 0 | 0 | F-06 |
| 16–18 | 1 | 0 | 50..52 | 3C | 2→4 | 0→1 | 0 | 0→1 | 0 | 0 | 0 | nạp đầy (còn `C3` ở đầu) |
| 19 | 1 | 1 | 99 | **C3** | 3 | 0 | 0 | 1 | 0 | **1** | 0 | F-08: đầy → chỉ đọc, `99` bị bỏ |

</details>
