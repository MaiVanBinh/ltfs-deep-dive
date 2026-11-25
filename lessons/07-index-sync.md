# 07 · Ghi index & sync

**Thời lượng:** ~8 giờ · **Cần xong trước:** 05

## Mục tiêu
- Giải thích từng bước của `ltfs_write_index`: tăng generation, cập nhật backptr/selfptr, ghi FM, ghi XML, cập nhật MAM, đặt append position.
- Biết ba nguồn kích hoạt việc ghi index: sync định kỳ, `ltfs.sync`, unmount (cùng các `sync_type`).
- Hiểu index criteria, tức là khi nào file nhỏ được ghi lên IP.

## Câu hỏi then chốt
1. Vì sao generation chỉ tăng khi volume đang dirty?
2. Nếu bước ghi XML thất bại giữa chừng, code khôi phục những trường nào về giá trị cũ?
3. Khi nào index ở IP bị ghi đè, khi nào được ghi nối tiếp?
4. `sync_type=time@N` khác `unmount` thế nào về rủi ro mất dữ liệu?

## Đọc
- `ltfs_write_index`, `ltfs_sync_index` trong `src/libltfs/ltfs.c`, `src/libltfs/periodic_sync.c`, `src/libltfs/index_criteria.c`.

## Thực hành
- Mount với `-o sync_type=time@1`, ghi file liên tục, quan sát chuỗi index bằng `dump.sh`.

## Sản phẩm nộp → `notes/07-index-sync.md`

## Tiêu chí hoàn thành
- [ ] Mốc hero 2 (phần 1): giải thích Write → Sync → Unmount ở mức từng block.
