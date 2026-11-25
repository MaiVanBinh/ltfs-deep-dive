# 15 · So sánh SFS và LTFS

**Thời lượng:** ~12 giờ · **Cần xong trước:** 09, 12, 13

## Mục tiêu
Viết tài liệu kiến trúc SFS, đối chiếu với LTFS và đề xuất cải tiến. Không cố tìm thành phần tương đương 1:1: LTFS là filesystem trên một cuộn băng, còn SFS quản lý cả hệ thống.

## Câu hỏi nghiên cứu

| Vấn đề | Câu hỏi |
|---|---|
| Metadata | Catalog của SFS khác LTFS index ở đâu? Nguồn sự thật (source of truth) nằm ở DB hay trên băng? |
| Vị trí dữ liệu | SFS xác định tape và block location ra sao? Có dùng LTFS không, hay ghi raw? |
| Nhất quán khi ghi | Ghi dữ liệu xong nhưng cập nhật DB thất bại thì sao? Ngược lại thì sao? |
| Lập lịch đọc | SFS sắp xếp nhiều request trên cùng một băng như thế nào? Có dùng RAO không? |
| Định vị băng | SFS xử lý locate, read position, EOD ra sao? |
| Recovery | Làm sao phát hiện DB và băng vật lý lệch nhau? |
| Đồng thời | Nhiều workflow cùng cần một ổ băng thì xử lý thế nào? |

## Sản phẩm nộp → `notes/15-sfs-vs-ltfs.md`
- Sơ đồ kiến trúc SFS.
- Bảng so sánh.
- Ít nhất 3 đề xuất cải tiến, mỗi đề xuất có bằng chứng: một thí nghiệm hoặc một đoạn code LTFS minh hoạ.

## Tiêu chí hoàn thành
- [ ] Mốc hero 5.
