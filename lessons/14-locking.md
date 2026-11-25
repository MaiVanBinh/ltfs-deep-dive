# 14 · Locking & đồng thời

**Thời lượng:** ~6 giờ · **Cần xong trước:** 04

## Mục tiêu
- Vẽ được thứ bậc lock: `vol->lock` → `dentry` (`contents_lock`, `meta_lock`) → `device` mutex.
- Hiểu cơ chế MRSW (multi-reader single-writer) và lý do có `ltfs_locking_old.h` / `ltfs_locking_new.h`.

## Câu hỏi then chốt
1. Ghi index cần lock gì? Trong lúc đó các thao tác ghi khác bị chặn ra sao?
2. Tìm một chỗ mà nếu đảo thứ tự lấy lock thì có thể gây deadlock.

## Sản phẩm nộp → `notes/14-locking.md`, `diagrams/14-lock-hierarchy.*`

## Tiêu chí hoàn thành
- [ ] Giải thích được một deadlock giả định cụ thể và cách thứ bậc lock ngăn nó.
