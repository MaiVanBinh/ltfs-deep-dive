# 12 · SCSI backend `sg`

**Thời lượng:** ~10 giờ · **Cần xong trước:** 11

## Mục tiêu
- Lần theo một lệnh, ví dụ READ POSITION hoặc LOCATE(16), từ `tape_ops` qua `sg_tape.c` đến ioctl `SG_IO`.
- Hiểu cách sense data được chuyển thành mã lỗi `EDEV_*` của LTFS.
- Phân tích được cặp commit `d10f449` và `7c01479` ("correct inverted status checks" và bản revert).

## Câu hỏi then chốt
1. Cấu trúc `sg_io_hdr` có những trường nào quan trọng?
2. Vì sao commit `d10f449` bị revert? Hãy đưa ra giả thuyết và bằng chứng từ diff.
3. `vendor_compat.c` xử lý khác biệt giữa IBM, HP và Quantum như thế nào?

## Thực hành
- `git show d10f449` và `git show 7c01479`. Phân tích từng hunk.
- (Tuỳ chọn, nếu có ổ băng thật) Chạy `ltfs -o devname=/dev/sgN` với `-o verbose=6` để xem trace SCSI.

## Sản phẩm nộp → `notes/12-scsi.md`

## Tiêu chí hoàn thành
- [ ] Mốc hero 3: lần theo một lệnh SCSI từ syscall xuống backend.
