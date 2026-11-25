# 04 · Cấu trúc dữ liệu lõi

**Thời lượng:** ~8 giờ · **Cần xong trước:** 03

## Mục tiêu
- Vẽ được quan hệ giữa `ltfs_volume`, `ltfs_index`, `dentry`, `extent_info`, `tape_offset` và `device_data`.
- Biết trường nào được ghi vào index XML, trường nào chỉ tồn tại trong RAM.
- Nắm được kiến trúc tổng thể: FUSE → fsops → fs/dcache → ltfs.c → iosched → tape → backend.

## Câu hỏi then chốt
1. Một `dentry` có những lock nào? Mỗi lock bảo vệ phần dữ liệu nào?
2. `vol->index->dirty` được bật lên ở đâu và được xoá ở đâu?
3. Bốn loại plugin (tape, iosched, kmi, dcache) được nạp như thế nào?

## Đọc
- `src/libltfs/ltfs.h` (struct), `src/libltfs/fs.c`, `src/libltfs/plugin.c`, `src/ltfs_fuse.c` (bảng `ltfs_ops`).

## Sản phẩm nộp → `notes/04-structures.md`, `diagrams/04-architecture.*`
- Sơ đồ struct (dạng class diagram, có thể dùng mermaid).
- Sơ đồ kiến trúc các tầng, **tự vẽ không nhìn code**, sau đó mới đối chiếu lại.

## Tiêu chí hoàn thành
- [ ] Mốc hero 1 (một phần): vẽ được kiến trúc tầng mà không mở code.
