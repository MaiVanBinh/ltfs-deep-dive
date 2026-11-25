# 13 · IOSched & cache

**Thời lượng:** ~8 giờ · **Cần xong trước:** 05

## Mục tiêu
- Giải thích cách `unified` gom ghi, khi nào nó flush, và cách nó quyết định ghi lên IP hay DP.
- So sánh `unified` với `fcfs`.
- Biết vì sao benchmark trên backend `file` **không** suy ra được hiệu năng của ổ LTO.

## Câu hỏi then chốt
1. Cache manager giới hạn bộ nhớ ra sao? Khi cache đầy thì chuyện gì xảy ra?
2. Nhiều file được ghi xen kẽ nhau thì extent trên băng sẽ trông thế nào?
3. RAO (Recommended Access Order, `grao`/`rrao`) giải quyết vấn đề gì khi đọc?

## Đọc
- `src/iosched/unified.c`, `src/iosched/cache_manager.c`, `src/iosched/fcfs.c`, phần RAO trong `src/libltfs/ltfs.c`.

## Sản phẩm nộp → `notes/13-iosched.md`

## Tiêu chí hoàn thành
- [ ] Dự đoán đúng bố cục extent khi ghi song song 3 file.
