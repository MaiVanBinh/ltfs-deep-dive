# 05 · Luồng ghi

**Thời lượng:** ~8 giờ · **Cần xong trước:** 04

## Mục tiêu
- Lần theo một lệnh `cp` từ `ltfs_fuse_write` cho đến lúc block thật sự được ghi qua `tape_write`, có call stack thật.
- Giải thích được vai trò của iosched `unified` trong việc gom dữ liệu thành block.

## Câu hỏi then chốt
1. Vì sao `cp` đã xong mà `tape_write` vẫn có thể chưa được gọi?
2. Ai quyết định thời điểm dữ liệu thật sự xuống băng?
3. Extent được thêm vào `dentry` khi nào: trước hay sau khi block xuống băng?
4. Thời điểm dữ liệu xuống băng nằm ở đâu so với thời điểm index được ghi?

## Thực hành
- Chạy ltfs dưới `gdb` (`ltfs -f ...`), đặt breakpoint ở `ltfs_fsops_write`, `unified_write`, `tape_write`. Ở mỗi breakpoint chạy `bt`.
- Thử ghi file 10 KB, 600 KB và 5 MB. So sánh số lần `tape_write` được gọi.

## Sản phẩm nộp → `notes/05-write-path.md`, `diagrams/05-write-path.*`
- Call stack thật (dán nguyên văn).
- Sơ đồ sequence của luồng ghi.

## Tiêu chí hoàn thành
- [ ] Trả lời được câu 1–4 mà không cần mở code.
