# 01 · Băng từ & SCSI cơ bản — bài làm

> Đề: [lessons/01-tape-scsi-basics.md](../lessons/01-tape-scsi-basics.md) · Hướng dẫn từng bước: [lessons/01-huong-dan.md](../lessons/01-huong-dan.md) · Bắt đầu: 2026-11-25

## 1. Bảng lệnh SCSI (tối thiểu 12)

Nguồn: `src/tape_drivers/ssc_op_codes.h`, `src/tape_drivers/spc_op_codes.h`, `src/libltfs/tape_ops.h`.
Dòng đầu là mẫu cách điền.

| # | Lệnh SCSI | Opcode | Chuẩn (SSC/SPC) | Hàm trong `tape_ops` | Dùng để làm gì (lời của bạn) |
|---|---|---|---|---|---|
| 1 | LOCATE(16) | 0x92 | SSC | `locate` (tape_ops.h:483) | Đưa đầu đọc tới một partition + block cụ thể |
| 2 | | | | | |
| 3 | | | | | |
| 4 | | | | | |
| 5 | | | | | |
| 6 | | | | | |
| 7 | | | | | |
| 8 | | | | | |
| 9 | | | | | |
| 10 | | | | | |
| 11 | | | | | |
| 12 | | | | | |

Lệnh nào trong file op_codes **không** có hàm tương ứng trong `tape_ops`? Ghi lại vài cái và đoán vì sao:

-

## 2. Câu hỏi then chốt

### Q1. Vì sao ghi vào giữa băng làm mất mọi thứ phía sau điểm ghi?

### Q2. LOCATE khác SPACE thế nào? Khi nào LTFS dùng cái nào?

### Q3. MAM là gì? Nằm ở đâu, có phải trên dải băng không?

### Q4. Vì sao LTO cần hai partition để làm một filesystem?

## 3. Sense key / ASC / ASCQ

Tự tra 3 bộ ba dưới đây (gợi ý: grep trong `src/tape_drivers/`):

| Sense key | ASC | ASCQ | Ý nghĩa |
|---|---|---|---|
| 0x8 | 0x00 | 0x05 | |
| 0x3 | 0x11 | 0x00 | |
| 0x6 | 0x28 | 0x00 | |

## 3b. Nhật ký trace (bước 5 trong hướng dẫn)

Chạy `scripts/trace01.sh`, chọn ~10 dòng và chú thích. Bắt buộc có dòng 15–18 (readattr), 22–23 (space), 33 (locate số lớn), 46–50 (ghi đè IP).

| Dòng | Lệnh | Chú thích của bạn |
|---|---|---|
| | | |

## 4. Giải thích cho người ngoài ngành

Vì sao "xoá một file" trên băng không lấy lại được dung lượng? (3–5 câu, không dùng thuật ngữ)

## 5. Còn chưa hiểu

-
