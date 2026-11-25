# 03 · Bố cục trên băng

**Thời lượng:** ~4 giờ · **Cần xong trước:** 00, 02

## Mục tiêu
- Dự đoán được trước bố cục block của IP và DP sau một chuỗi thao tác, rồi kiểm chứng bằng `dump.sh`.

## Câu hỏi then chốt
1. Vì sao index đầu tiên luôn nằm ở block 5?
2. Sau `ltfs.sync`, partition nào thay đổi, partition nào giữ nguyên?
3. Sau khi unmount, index ở IP có cùng generation với index cuối ở DP không? Vì sao?

## Thực hành
1. **Trước khi chạy**, tự vẽ bố cục dự đoán cho kịch bản sau: format → ghi fileA → sync → ghi fileB → unmount.
2. Chạy `scripts/exp.sh`, so với bản vẽ, và đánh dấu những chỗ bạn đoán sai.
3. Tự nghĩ ra một kịch bản mới, ví dụ hai lần sync liên tiếp không ghi gì ở giữa, hoặc một file lớn hơn blocksize. Lặp lại bước 1–2.

## Sản phẩm nộp → `notes/03-layout.md`, `diagrams/03-*.png`
- Bản vẽ dự đoán và kết quả thật của cả hai kịch bản.
- Với mỗi chỗ đoán sai: vì sao sai, và đoạn code nào giải thích được.

## Tiêu chí hoàn thành
- [ ] Đoán đúng 100% bố cục của kịch bản tự nghĩ ra.
