# 09 · Crash & recovery

**Thời lượng:** ~10 giờ · **Cần xong trước:** 08

## Mục tiêu
- Tái hiện mất điện sau khi sync và trước khi sync, rồi giải thích dữ liệu nào còn, dữ liệu nào mất.
- Dùng đúng `ltfsck`: `-f` (full recovery), `-z` (deep, dành cho mất EOD), `-l`, `-r -g N`.
- Hiểu vì sao **thứ tự thao tác** sau crash quyết định dữ liệu có cứu được hay không.

## Câu hỏi then chốt
1. Vì sao chạy `ltfsck -l` trước `ltfsck -f` lại làm mất khả năng cứu dữ liệu chưa sync?
2. File được cứu vào `_ltfs_lostandfound` mất những thông tin gì?
3. Rollback về generation 2 thì dữ liệu của generation 3–4 đi đâu? Có lấy lại được không?
4. Khi nào thì generation bị trùng giữa hai index trên DP?

## Thực hành
- Chạy `scripts/crash.sh`, `scripts/fsck.sh`, `scripts/fsck2.sh`. **Đọc kỹ script trước khi chạy.**
- Viết thêm kịch bản của riêng bạn: crash **trong lúc** đang ghi index (gợi ý: dùng gdb dừng giữa `xml_schema_to_tape` rồi `kill -9`).
- Thử `ltfsck -r -g 2` trên bản sao lưu.

## Sản phẩm nộp → `notes/09-recovery.md`, `diagrams/09-*.png`
- Bảng kịch bản → trạng thái băng → kết quả recovery → dữ liệu mất.
- Một "runbook xử lý băng sau sự cố" dài 1 trang, viết cho người vận hành.

## Tiêu chí hoàn thành
- [ ] Mốc hero 2 hoàn tất.
- [ ] Mốc hero 4 (phần 1): tự tạo và phân tích được một tình huống hỏng.
