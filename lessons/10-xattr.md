# 10 · Extended attributes

**Thời lượng:** ~4 giờ · **Cần xong trước:** 04

## Mục tiêu
- Phân biệt ba loại xattr: của người dùng, xattr ảo `ltfs.*` (không lưu), và xattr `ltfs.*` có lưu vào index.
- Biết LTFS xử lý tiền tố `user.` trên Linux như thế nào.

## Câu hỏi then chốt
1. `setfattr -n user.ltfs.example` trả về lỗi gì? Vì sao?
2. `ltfs.sync` là xattr kiểu gì? Ghi vào nó thì kích hoạt hàm nào?
3. Những xattr `ltfs.*` nào thực sự xuất hiện trong index XML?

## Đọc
- `src/libltfs/xattr.c`: `xattr_strip_name`, `_xattr_is_virtual`, `_xattr_is_stored_vea`.

## Thực hành
- Thử ba trường hợp: `user.myattr`, `user.ltfs.volumeUUID`, `user.ltfs.hash.sha1sum`. Kiểm tra kết quả trong index.

## Sản phẩm nộp → `notes/10-xattr.md`

## Tiêu chí hoàn thành
- [ ] Dự đoán đúng kết quả cho 5 tên xattr do người khác chọn ngẫu nhiên.
