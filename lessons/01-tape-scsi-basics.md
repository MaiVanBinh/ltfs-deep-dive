# 01 · Băng từ & SCSI cơ bản

**Thời lượng:** ~6 giờ · **Cần xong trước:** không · **Chưa biết bắt đầu từ đâu?** Làm theo [hướng dẫn từng bước](01-huong-dan.md).

## Mục tiêu
- Giải thích được block, filemark, EOD, partition, locate/space và vì sao băng ghi tuần tự.
- Đọc được tên và mục đích của các lệnh SCSI SSC mà LTFS dùng.
- Hiểu sense key, ASC và ASCQ cho biết điều gì khi lệnh thất bại.

## Câu hỏi then chốt
1. Vì sao ghi vào giữa băng sẽ làm mất mọi thứ phía sau điểm ghi?
2. LOCATE khác SPACE thế nào? Khi nào LTFS dùng cái nào?
3. MAM (Medium Auxiliary Memory) là gì? Nó nằm ở đâu, có phải trên dải băng không?
4. Vì sao LTO cần hai partition để làm một filesystem?

## Đọc
- `src/tape_drivers/ssc_op_codes.h`, `src/tape_drivers/spc_op_codes.h`
- `src/libltfs/tape_ops.h`: chỉ đọc danh sách hàm và comment, chưa cần hiểu cài đặt.
- Tài liệu ngoài: tóm tắt chuẩn SSC-4 (T10), bài giới thiệu LTO của IBM hoặc HPE.

## Thực hành
- Lập bảng: lệnh SCSI → opcode → hàm tương ứng trong `tape_ops`. Tối thiểu 12 lệnh.

## Sản phẩm nộp → `notes/01-tape-scsi.md`
- Bảng lệnh SCSI.
- Trả lời 4 câu hỏi then chốt.

## Tiêu chí hoàn thành
- [ ] Giải thích cho người không biết về băng từ vì sao "xoá một file" trên băng không giải phóng được dung lượng.
- [ ] Nhìn một bộ ba sense key/ASC/ASCQ bất kỳ, tra ra được ý nghĩa.
