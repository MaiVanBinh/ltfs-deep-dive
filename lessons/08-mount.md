# 08 · Mount & chọn index

**Thời lượng:** ~6 giờ · **Cần xong trước:** 07

## Mục tiêu
- Phân biệt ba đường mount: nhất quán, đi tắt qua MAM, và kiểm tra toàn bộ (`ltfs_check_medium`).
- Giải thích các nhánh của `_ltfs_check_pointers`.

## Câu hỏi then chốt
1. MAM lưu những gì cho mỗi partition? Vì sao nó giúp mount nhanh hơn?
2. Trong hoàn cảnh nào mount bỏ qua MAM và quét toàn bộ băng?
3. Nếu IP có generation cao hơn DP nhưng backptr không khớp thì chuyện gì xảy ra?

## Đọc
- `ltfs_mount` trong `src/libltfs/ltfs.c`, `_ltfs_check_pointers` và `ltfs_check_medium` trong `src/libltfs/ltfs_internal.c`.

## Thực hành
- Dùng `experiments/` để tạo ra **từng nhánh** của `_ltfs_check_pointers`, bằng cách sửa hoặc xoá các file `*_R`/`attr_*` trong băng giả. Nhớ sao lưu trước khi sửa.

## Sản phẩm nộp → `notes/08-mount.md`
- Bảng: nhánh nào → cách tạo ra nhánh đó → log message quan sát được.

## Tiêu chí hoàn thành
- [ ] Kích hoạt được ít nhất 3 nhánh khác nhau.
