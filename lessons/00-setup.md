# 00 · Môi trường thực hành

**Thời lượng:** ~2 giờ · **Cần xong trước:** không

## Mục tiêu
- Tự build LTFS từ source trong WSL `Rhel9Test`, không nhìn lại lịch sử chat.
- Tạo, mount, ghi và unmount một volume LTFS trên backend `file`.
- Hiểu vì sao phải build trong Linux và vì sao phải clone bằng LF.

## Câu hỏi then chốt
1. Vì sao `./configure` hỏng khi copy repo trực tiếp từ ổ D:? (Gợi ý: xem file `VERSION` bằng `cat -A`.)
2. Submodule `uthash` dùng để làm gì trong LTFS?
3. Backend `file` lưu một "block băng" thành cái gì trên đĩa?

## Thực hành
1. Đọc và chạy [`scripts/build.sh`](../scripts/build.sh). Ghi lại từng bước mà script làm.
2. Chạy [`scripts/exp.sh`](../scripts/exp.sh), sau đó mở `/tmp/ltfs/tape/*/` bằng `ls -l`.
3. Tự mount bằng tay (không dùng script), copy một file vào, rồi unmount.
4. Đọc `ltfs --help` và `mkltfs --help`. Chọn ra 5 tuỳ chọn bạn thấy quan trọng nhất.

## Sản phẩm nộp → `notes/00-setup.md`
- Các lệnh bạn đã chạy và lỗi đã gặp (nếu có).
- Trả lời 3 câu hỏi then chốt.
- 5 tuỳ chọn đã chọn, mỗi cái một dòng giải thích.

## Tiêu chí hoàn thành
- [ ] Build lại được từ đầu chỉ bằng ghi chú của chính bạn.
- [ ] Giải thích được tên file `1_9_R` trong thư mục băng giả.
