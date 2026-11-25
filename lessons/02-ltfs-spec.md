# 02 · Đặc tả LTFS

**Thời lượng:** ~8 giờ · **Cần xong trước:** 01

## Mục tiêu
- Mô tả được VOL1 label, LTFS label, index, extent và hai partition IP/DP theo spec.
- Phân biệt `generationnumber`, `location` (selfptr) và `previousgenerationlocation` (backptr).
- Liệt kê được các điểm khác nhau giữa spec 2.4 và 2.5.1, và biết điểm nào code **chưa** cài.

## Câu hỏi then chốt
1. Một file 3 GB được ghi trên băng có blocksize 512 KB sẽ được mô tả trong index ra sao?
2. Vì sao spec bắt buộc phải có một filemark ngay trước mỗi index?
3. Incremental index trong 2.5 giải quyết vấn đề gì? Đổi lại, nó làm phức tạp thêm chỗ nào?
4. Trong code, giá trị `LTFS_INDEX_VERSION` là bao nhiêu? Version tối đa mà code đọc được là bao nhiêu?

## Đọc
- LTFS Format 2.4 (SNIA). Bắt buộc đọc: phần label, index, extent, data placement.
- LTFS Format 2.5.1: chỉ đọc phần thay đổi so với 2.4.
- `src/libltfs/ltfs.h`: các macro `LTFS_*_VERSION`.

## Thực hành
- Lấy một file index thật từ băng giả (một file `*_R` có chứa `<ltfsindex`), rồi chú thích từng thẻ XML theo spec.

## Sản phẩm nộp → `notes/02-ltfs-spec.md`
- File index đã được chú thích.
- Bảng "2.4 và 2.5.1: khác gì, code đã cài chưa".

## Tiêu chí hoàn thành
- [ ] Tự viết tay được một index XML hợp lệ cho một thư mục có 2 file.
- [ ] Giải thích được vì sao trong code backptr chỉ được trỏ vào DP.
