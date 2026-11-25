# 16 · Capstone

**Thời lượng:** ~12 giờ · **Cần xong trước:** 15

Chọn **một** trong các đề sau (hoặc tự đề xuất đề khác):

1. **Index diff tool**: đọc hai generation index từ băng hoặc từ thư mục backend `file`, in ra file nào được thêm, xoá hoặc sửa, và extent thay đổi ra sao.
2. **Fault injection suite**: một bộ script tạo N kịch bản hỏng (crash ở từng bước của `ltfs_write_index`, mất MAM, mất EOD...) và tự động kiểm tra kết quả recovery.
3. **Unit test cho `xml_reader` / `pathname`**: thư mục `tests/` của LTFS gần như trống. Viết test, nếu đủ chất lượng thì gửi PR upstream.
4. **Công cụ đối soát cho SFS**: so catalog trong DB của SFS với index trên băng để phát hiện chỗ lệch nhau.

## Sản phẩm nộp
- Code nằm trong `experiments/capstone/` (hoặc một repo riêng).
- `notes/16-capstone.md`: mục tiêu, thiết kế, kết quả và bài học rút ra.

## Tiêu chí hoàn thành
- [ ] Mốc hero 4 hoàn tất.
- [ ] Có người khác (đồng nghiệp hoặc Claude) chạy lại được từ README của capstone.
