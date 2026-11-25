# LTFS deep dive

Hiểu một hệ thống archive vận hành từ ứng dụng xuống tận băng từ, lấy LTFS làm vật mẫu, rồi áp dụng vào SFS.

- Source nghiên cứu: `D:\gemiso\ltfs` (LinearTapeFileSystem/ltfs). Ghi chú bám theo commit `41b843f` (v2.4.9.1). Số dòng code trong ghi chú chỉ đúng với commit đó.
- Spec đối chiếu: LTFS Format **2.4** (bản mà code ghi ra) và **2.5.1** (chỉ để tham khảo, code chưa cài incremental index).
- Môi trường thực hành: WSL `Rhel9Test`, backend `file`. Xem [lessons/00-setup.md](lessons/00-setup.md).

## Bản đồ bài học

Mũi tên nghĩa là "nên học trước". Các bài trong cùng một giai đoạn có thể làm song song nếu đã xong bài phía trước.

```mermaid
flowchart LR
  subgraph P0["Nền tảng (tuần 1–2)"]
    L00[00 Môi trường] --> L03
    L01[01 Băng từ & SCSI] --> L02[02 Đặc tả LTFS]
    L02 --> L03[03 Bố cục trên băng]
  end
  subgraph P1["Bên trong filesystem (tuần 3–4)"]
    L03 --> L04[04 Cấu trúc dữ liệu lõi]
    L04 --> L05[05 Luồng ghi]
    L04 --> L06[06 Luồng đọc]
    L04 --> L10[10 Xattr]
  end
  subgraph P2["Index & recovery (tuần 5–6)"]
    L05 --> L07[07 Ghi index & sync]
    L07 --> L08[08 Mount & chọn index]
    L08 --> L09[09 Crash & recovery]
  end
  subgraph P3["Tape & SCSI (tuần 7–8)"]
    L05 --> L11[11 Lớp tape & backend file]
    L01 --> L11
    L11 --> L12[12 SCSI backend sg]
  end
  subgraph P4["Hiệu năng & đồng thời (tuần 9–10)"]
    L05 --> L13[13 IOSched & cache]
    L04 --> L14[14 Locking]
  end
  subgraph P5["Áp dụng (tuần 11–12)"]
    L09 --> L15[15 So sánh SFS và LTFS]
    L12 --> L15
    L13 --> L15
    L15 --> L16[16 Capstone]
  end
```

## Tiến độ

Cập nhật bảng này sau mỗi bài. Một bài chỉ được tính là **Xong** khi đạt hết các mục "Tiêu chí hoàn thành" trong bài đó và đã nộp sản phẩm vào `notes/`.

| # | Bài | Trạng thái | Sản phẩm |
|---|---|---|---|
| 00 | [Môi trường](lessons/00-setup.md) | ✅ Xong (chỉ đọc) | [notes/00-setup.md](notes/00-setup.md) |
| 01 | [Băng từ & SCSI cơ bản](lessons/01-tape-scsi-basics.md) | ⬜ Chưa | |
| 02 | [Đặc tả LTFS](lessons/02-ltfs-spec.md) | ⬜ Chưa | |
| 03 | [Bố cục trên băng](lessons/03-on-tape-layout.md) | ⬜ Chưa | |
| 04 | [Cấu trúc dữ liệu lõi](lessons/04-core-structures.md) | ⬜ Chưa | |
| 05 | [Luồng ghi](lessons/05-write-path.md) | ⬜ Chưa | |
| 06 | [Luồng đọc](lessons/06-read-path.md) | ⬜ Chưa | |
| 07 | [Ghi index & sync](lessons/07-index-sync.md) | ⬜ Chưa | |
| 08 | [Mount & chọn index](lessons/08-mount.md) | ⬜ Chưa | |
| 09 | [Crash & recovery](lessons/09-crash-recovery.md) | ⬜ Chưa | |
| 10 | [Xattr](lessons/10-xattr.md) | ⬜ Chưa | |
| 11 | [Lớp tape & backend file](lessons/11-tape-layer.md) | ⬜ Chưa | |
| 12 | [SCSI backend sg](lessons/12-scsi-backend.md) | ⬜ Chưa | |
| 13 | [IOSched & cache](lessons/13-iosched.md) | ⬜ Chưa | |
| 14 | [Locking & đồng thời](lessons/14-locking.md) | ⬜ Chưa | |
| 15 | [So sánh SFS và LTFS](lessons/15-sfs-comparison.md) | ⬜ Chưa | |
| 16 | [Capstone](lessons/16-capstone.md) | ⬜ Chưa | |

Ký hiệu: ⬜ Chưa · 🟨 Đang làm · ✅ Xong

## 5 mốc "hero"

- [ ] Vẽ được sơ đồ kiến trúc toàn bộ LTFS mà không cần mở code (bài 04, 05, 11, 13).
- [ ] Giải thích được Write → Sync → Unmount → Crash → Recovery ở mức từng block (bài 07, 08, 09).
- [ ] Lần theo được một lệnh SCSI từ syscall xuống backend (bài 12).
- [ ] Tự tạo và phân tích một tình huống hỏng index hoặc băng (bài 09, 16).
- [ ] Viết xong tài liệu so sánh kiến trúc LTFS và SFS Archive (bài 15).

## Cấu trúc repo

```
lessons/      Đề bài: mục tiêu, câu hỏi, việc cần làm, tiêu chí hoàn thành. Không có đáp án.
notes/        Bài làm của bạn: mỗi bài một file notes/NN-*.md.
diagrams/     Sơ đồ tự vẽ (ảnh chụp, .drawio, .excalidraw, mermaid...).
experiments/  Log và kết quả các lần chạy thử, đặt tên theo ngày và bài.
scripts/      Script dùng chung để build, tạo kịch bản và dump băng.
```

## Cách học

1. Đọc đề trong `lessons/`. Tự đọc code và tự chạy lệnh.
2. Ghi lại vào `notes/` **bằng lời của bạn**: call stack, câu trả lời, chỗ còn chưa hiểu.
3. Nhờ Claude chấm: dán ghi chú vào và yêu cầu chất vấn, đừng xin đáp án.
4. Chỉ hỏi gợi ý sau khi đã bí khoảng 20–30 phút.
