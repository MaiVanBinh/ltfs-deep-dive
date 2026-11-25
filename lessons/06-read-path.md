# 06 · Luồng đọc

**Thời lượng:** ~5 giờ · **Cần xong trước:** 04

## Mục tiêu
- Lần theo luồng `read()` từ extent → locate → read block → cắt ra đúng phần byte cần trả về.

## Câu hỏi then chốt
1. Đọc một byte nằm giữa một file lớn thì phải locate tới block nào? Tính block đó ra sao?
2. Đọc một file vừa ghi xong nhưng còn nằm trong cache của iosched thì chuyện gì xảy ra?
3. Đọc hai file nằm ở hai đầu băng thì tốn chi phí gì trên ổ băng thật (khác với backend file)?

## Đọc
- `src/libltfs/ltfs_fsops_raw.c`, phần read trong `src/iosched/unified.c`, `tape_seek` trong `src/libltfs/tape.c`.

## Sản phẩm nộp → `notes/06-read-path.md`

## Tiêu chí hoàn thành
- [ ] Tính tay đúng block cần locate cho một offset bất kỳ, rồi xác nhận lại bằng gdb.
