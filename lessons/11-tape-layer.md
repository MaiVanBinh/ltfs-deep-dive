# 11 · Lớp tape & backend file

**Thời lượng:** ~6 giờ · **Cần xong trước:** 05, 01

## Mục tiêu
- Hiểu hợp đồng `struct tape_ops` và cách `tape.c` bọc nó: append position, theo dõi position, xử lý lỗi.
- Đọc hết backend `file` (`filedebug_tc.c`) và biết nó **không** mô phỏng được những gì.

## Câu hỏi then chốt
1. `tape_seek_append_position` làm gì khi `append_pos == 0`?
2. Backend `file` giả lập MAM và EOD như thế nào?
3. Ba thứ mà backend `file` không mô phỏng được nhưng ổ băng thật có là gì?

## Thực hành
- Dùng `docs/filedebug_tc_conf.xml` (trong repo ltfs) để giả lập lỗi đọc hoặc ghi. Quan sát LTFS phản ứng ra sao.

## Sản phẩm nộp → `notes/11-tape-layer.md`

## Tiêu chí hoàn thành
- [ ] Tạo ra được ít nhất một lỗi giả và lần theo được nó lên đến FUSE.
