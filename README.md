# LTFS deep dive

Hiểu một hệ thống archive vận hành từ ứng dụng xuống tận băng từ, lấy LTFS làm vật mẫu, rồi áp dụng vào SFS.

- Source nghiên cứu: `D:\gemiso\ltfs` (LinearTapeFileSystem/ltfs). Ghi chú bám theo commit `41b843f` (v2.4.9.1). Số dòng code trong ghi chú chỉ đúng với commit đó.
- Spec đối chiếu: LTFS Format **2.4** (bản mà code ghi ra) và **2.5.1** (chỉ để tham khảo, code chưa cài incremental index).
- Môi trường thực hành (để dành cho sau): WSL `Rhel9Test`, backend `file`. Xem [lessons/00-setup.md](lessons/00-setup.md).

## Chế độ học hiện tại: chỉ đọc

Giai đoạn này **chỉ đọc spec, đọc code và đọc các kết quả có sẵn** trong repo (băng mẫu trong `experiments/`, các script trong `scripts/`). Không build, không chạy, không gdb.

Các file trong `lessons/` vẫn dùng được: lấy phần **Mục tiêu** và **Câu hỏi then chốt**, **bỏ qua phần Thực hành**. Danh sách đọc và tiêu chí hoàn thành ở chế độ đọc nằm ngay trong README này. Toàn bộ phần thực hành bị hoãn được gom ở mục [Để dành cho giai đoạn thực hành](#để-dành-cho-giai-đoạn-thực-hành), không mất gì.

### Cách đọc code thay cho chạy thử

1. **Đọc từ trên xuống, theo một câu hỏi.** Mỗi buổi chọn một câu hỏi then chốt, bắt đầu từ hàm ở tầng trên cùng rồi đi theo lời gọi xuống. Không đọc file từ dòng 1 đến hết.
2. **Ghi call chain bằng tay** thay cho `bt` của gdb, dạng cây, mỗi hàm một dòng "làm gì" và `file:dòng`:
   ```
   ltfs_fuse_write            ltfs_fuse.c:898     nhận write từ FUSE
   └─ ltfs_fsops_write        ltfs_fsops.c:1750   kiểm tra quyền, gọi iosched
      └─ unified_write        unified.c:661       chép vào cache, chưa xuống băng
   ```
3. **Đoán trước khi đọc tiếp.** Trước khi mở một hàm, viết một câu đoán nó làm gì. Đọc xong, đánh dấu đúng/sai. Chỗ đoán sai là chỗ đáng ghi chú nhất.
4. **Công cụ:** `git grep -n "tên_hàm(" -- src` để tìm định nghĩa và nơi gọi; trong VS Code dùng Go to Definition / Find All References.
5. **Băng mẫu là "kết quả chạy" có sẵn.** [experiments/2026-11-27-02/](experiments/2026-11-27-02/) chứa VOL1, label, index IP/DP qua các generation. Dùng nó để đối chiếu mỗi khi đọc về bố cục hoặc index.

### Khi nào một bài được tính là Xong (chế độ đọc)

- Trả lời được mọi câu hỏi then chốt của bài **bằng lời của bạn, không mở code**, và mỗi câu có ít nhất một `file:dòng` làm bằng chứng.
- Có call chain (nếu bài có luồng code) và một sơ đồ tự vẽ.
- Ghi lại mục "Còn chưa hiểu" và mục "Muốn kiểm chứng khi thực hành". Mục sau chính là danh sách thí nghiệm cho giai đoạn sau.

## Lộ trình đọc

Thứ tự đi từ khái niệm → spec → bản đồ code → các luồng chính → vòng đời index → tầng thiết bị → tổng hợp. So với lộ trình cũ, bài 13 (iosched) được kéo lên ngay sau luồng ghi vì không đọc `unified.c` thì không hiểu được luồng ghi; bài 14 (locking) được đọc cuối giai đoạn 5 vì cần đã gặp các lock rải rác ở các bài trước.

```mermaid
flowchart LR
  subgraph G1["1 · Khái niệm & spec (tuần 1–3)"]
    L01[01 Băng từ & SCSI] --> L02[02 Đặc tả LTFS]
    L02 --> L03[03 Bố cục trên băng]
  end
  subgraph G2["2 · Bản đồ code (tuần 4)"]
    L03 --> L04[04 Cấu trúc & kiến trúc]
  end
  subgraph G3["3 · Luồng dữ liệu (tuần 5–6)"]
    L04 --> L05[05 Luồng ghi]
    L05 --> L13[13 IOSched & cache]
    L13 --> L06[06 Luồng đọc]
    L04 --> L10[10 Xattr]
  end
  subgraph G4["4 · Vòng đời index (tuần 7–8)"]
    L13 --> L07[07 Ghi index & sync]
    L07 --> L08[08 Mount & chọn index]
    L08 --> L09[09 Crash & recovery]
  end
  subgraph G5["5 · Tầng thiết bị (tuần 9–10)"]
    L05 --> L11[11 Lớp tape & backend file]
    L11 --> L12[12 SCSI backend sg]
    L09 --> L14[14 Locking]
  end
  subgraph G6["6 · Tổng hợp (tuần 11–12)"]
    L09 --> L15[15 So sánh SFS và LTFS]
    L12 --> L15
    L14 --> L15
    L15 --> L16[16 Bài viết tổng kết]
  end
```

Mọi link code dưới đây trỏ lên GitHub, **cố định ở commit `41b843f`** nên số dòng luôn khớp với ghi chú. Nếu muốn mở bản trên máy, cùng đường dẫn đó nằm trong `D:\gemiso\ltfs`.

### Tài liệu ngoài

| Tài liệu | Dùng cho bài | Ghi chú |
|---|---|---|
| [Tape Storage: an introduction (ĐH Hamburg, PDF)][ext-tape-intro] | 01 | Giới thiệu LTO dễ đọc: serpentine, band, wrap, partition, MAM |
| [Wikipedia: Linear Tape-Open][ext-wiki-lto] | 01 | Tra nhanh dung lượng, số partition theo thế hệ |
| [IBM LTO SCSI Reference GA32-0928-06 (PDF, 2024)][ext-ibm-scsi] · [bản cũ 2013][ext-ibm-scsi-old] | 01, 12 | Thay cho SSC-4 (chuẩn T10 phải mua). Đọc chương mô hình băng, các lệnh LOCATE, SPACE, READ POSITION, WRITE FILEMARKS, READ/WRITE ATTRIBUTE, và phụ lục sense key/ASC/ASCQ |
| [SNIA LTFS Format 2.4.0 (PDF)][ext-ltfs-24] | 02, 03, 07, 08 | Spec mà code ghi ra. Đây là tài liệu quan trọng nhất |
| [SNIA LTFS Format 2.5 (PDF)][ext-ltfs-25] | 02 | Chỉ đọc phần khác 2.4 (incremental index). Bản 2.5.1 là [chuẩn SNIA][ext-ltfs-std] / ISO/IEC 20919:2021 (phải mua), khác 2.5 rất ít |
| [Wikipedia: Linear Tape File System][ext-wiki-ltfs] | 02 | Lịch sử các version spec |
| [Linux SCSI Generic HOWTO: `sg_io_hdr_t`][ext-sg-io] | 12 | Ý nghĩa từng trường của `sg_io_hdr` |

### Giai đoạn 1 · Khái niệm & spec

**01 · Băng từ & SCSI** ([đề](lessons/01-tape-scsi-basics.md), [hướng dẫn](lessons/01-huong-dan.md): làm bước 1–4, 6–8, bỏ bước 5)
1. [Tape Storage intro][ext-tape-intro] → chương mô hình băng trong [IBM LTO SCSI Reference][ext-ibm-scsi] (block, filemark, EOD, partition, LOCATE/SPACE, MAM).
2. [`ssc_op_codes.h`][ssc_op_codes] và [`spc_op_codes.h`][spc_op_codes].
3. [`struct tape_ops`][tape_ops] trong `tape_ops.h`: chỉ đọc danh sách hàm và comment.
4. Phụ lục sense key/ASC/ASCQ trong IBM SCSI Reference, đối chiếu với [`sg_sense2errno`][sg_sense2errno].
- Thay cho trace: đọc [scripts/trace01.sh](scripts/trace01.sh) và đoán chuỗi lệnh SCSI mà nó sẽ sinh ra. Ghi dự đoán vào mục "Muốn kiểm chứng".

**02 · Đặc tả LTFS** ([đề](lessons/02-ltfs-spec.md), [hướng dẫn](lessons/02-huong-dan.md): dùng băng mẫu đã có, bỏ phần tạo băng)
1. [Spec 2.4][ext-ltfs-24] theo thứ tự: tổng quan volume và partition → label (VOL1, LTFS label) → index (generation, selfptr/backptr) → extent → data placement và index placement.
2. [Spec 2.5][ext-ltfs-25]: chỉ phần thay đổi.
3. Băng mẫu: [VOL1](experiments/2026-11-27-02/0_0_R-vol1.txt) · [LTFS label](experiments/2026-11-27-02/0_2_R-label.xml) · [index DP gen1](experiments/2026-11-27-02/1_5_R-index-DP-gen1.xml) · [index DP gen2](experiments/2026-11-27-02/1_12_R-index-DP-gen2.xml) · [index IP gen2](experiments/2026-11-27-02/0_5_R-index-IP-gen2.xml). Chú thích từng thẻ trong index DP gen2.
4. Code: [`LTFS_INDEX_VERSION` và các macro version][ltfs_version] trong `ltfs.h`.

**03 · Bố cục trên băng** ([đề](lessons/03-on-tape-layout.md))
1. [scripts/exp.sh](scripts/exp.sh) và [scripts/dump.sh](scripts/dump.sh): kịch bản tạo ra băng mẫu.
2. [`ltfs_format_tape`][ltfs_format_tape]: format ghi những block nào.
3. [`label.c`][label_c]: cấu trúc label.
- Bài tập trên giấy: vẽ bố cục dự đoán cho kịch bản format → ghi fileA → sync → ghi fileB → unmount, rồi so với bố cục thật của băng mẫu (đã có trong [notes/02-ltfs-spec.md](notes/02-ltfs-spec.md) mục 1).

### Giai đoạn 2 · Bản đồ code

**04 · Cấu trúc dữ liệu & kiến trúc** ([đề](lessons/04-core-structures.md))
1. [`main()`][main_c] trong `main.c`: khởi động, parse option, nạp plugin.
2. [Bảng `ltfs_ops`][ltfs_ops] trong `ltfs_fuse.c`: cửa vào từ FUSE.
3. Struct trong `ltfs.h`: [`ltfs_volume`][s_volume] · [`ltfs_index`][s_index] · [`dentry`][s_dentry] · [`extent_info`][s_extent] · [`tape_offset`][s_tape_offset]; và [`device_data`][s_device_data] trong `tape.h`.
4. [`plugin_load`][plugin_load] trong `plugin.c`.
5. Lướt [`fs.c`][fs_c].
- Sản phẩm: sơ đồ tầng FUSE → fsops → fs/dcache → ltfs.c → iosched → tape → backend, vẽ trước khi đối chiếu code. Sơ đồ này là bản đồ cho mọi bài sau.

### Giai đoạn 3 · Luồng dữ liệu

**05 · Luồng ghi** ([đề](lessons/05-write-path.md))
- Call chain cần dựng: [`ltfs_fuse_write`][ltfs_fuse_write] → [`ltfs_fsops_write`][ltfs_fsops_write] → [`unified_write`][unified_write] → … → [`ltfs_fsraw_write`][ltfs_fsraw_write] → [`tape_write`][tape_write].
- Đọc thêm [`ltfs_fsops_flush`][ltfs_fsops_flush] và [`ltfs_fsops_close`][ltfs_fsops_close]: chuyện gì xảy ra khi `cp` đóng file.
- Trọng tâm: tìm chính xác dòng code nơi extent được thêm vào `dentry`, và so với dòng gọi `tape_write`.

**13 · IOSched & cache** ([đề](lessons/13-iosched.md))
1. [`struct iosched_ops`][iosched_ops]: hợp đồng.
2. [`unified.c`][unified_c]: [`unified_write`][unified_write], [`_unified_flush_all`][unified_flush_all], [`_unified_writer_thread`][unified_writer_thread].
3. [`cache_manager.c`][cache_manager_c], bắt đầu từ [`cache_manager_allocate_object`][cache_alloc].
4. [`fcfs.c`][fcfs_c] để so sánh.
5. RAO: [`ltfs_get_rao_list`][ltfs_get_rao_list].
- Bài tập trên giấy: dự đoán bố cục extent khi 3 file được ghi xen kẽ.

**06 · Luồng đọc** ([đề](lessons/06-read-path.md))
- Call chain: [`ltfs_fsops_read`][ltfs_fsops_read] → [`unified_read`][unified_read] → [`ltfs_fsraw_read`][ltfs_fsraw_read] → [`tape_seek`][tape_seek] / [`tape_read`][tape_read].
- Bài tập trên giấy: dùng extent trong index mẫu, tính tay block cần locate cho một offset bất kỳ.

**10 · Xattr** ([đề](lessons/10-xattr.md))
1. [`xattr_strip_name`][xattr_strip_name] → [`_xattr_is_stored_vea`][xattr_is_stored_vea] → [`_xattr_is_virtual`][xattr_is_virtual].
2. Đường đi của `ltfs.sync`: [`ltfs_fsops_setxattr`][ltfs_fsops_setxattr] → [chỗ bắt tên `ltfs.sync`][fsops_ltfs_sync] → [xử lý trong `xattr.c`][xattr_ltfs_sync] → [`ltfs_sync_index`][ltfs_sync_index].
- Bài tập trên giấy: tự đặt 5 tên xattr, dự đoán kết quả từng cái bằng cách đọc code.

### Giai đoạn 4 · Vòng đời index

**07 · Ghi index & sync** ([đề](lessons/07-index-sync.md))
1. [`ltfs_sync_index`][ltfs_sync_index] → [`ltfs_write_index`][ltfs_write_index] (đánh số từng bước) → [`xml_schema_to_tape`][xml_schema_to_tape].
2. [`periodic_sync.c`][periodic_sync_c], bắt đầu từ [`periodic_sync_thread_init`][periodic_sync_init].
3. [`index_criteria.c`][index_criteria_c], bắt đầu từ [`index_criteria_parse`][index_criteria_parse].
- Sản phẩm: bảng "bước trong `ltfs_write_index` → block nào trên băng thay đổi", đối chiếu với các generation trong băng mẫu.

**08 · Mount & chọn index** ([đề](lessons/08-mount.md))
1. [`ltfs_mount`][ltfs_mount] → [`_ltfs_check_pointers`][ltfs_check_pointers] → [`ltfs_check_medium`][ltfs_check_medium].
2. MAM: [`tape_get_cart_coherency`][tape_get_cart_coherency] và [`tape_set_cart_coherency`][tape_set_cart_coherency].
3. Spec 2.4 phần mount/consistency để đối chiếu.
- Thay cho tạo nhánh bằng thực nghiệm: lập bảng mỗi nhánh của `_ltfs_check_pointers` → điều kiện kích hoạt → log message. Cột "cách tạo ra" ghi dưới dạng giả thuyết, để kiểm chứng sau.

**09 · Crash & recovery** ([đề](lessons/09-crash-recovery.md))
1. [scripts/crash.sh](scripts/crash.sh), [scripts/fsck.sh](scripts/fsck.sh), [scripts/fsck2.sh](scripts/fsck2.sh): đọc như các kịch bản trên giấy.
2. `ltfsck.c`: [`main`][ltfsck_main] (option `-f`, `-z`, `-l`, `-r -g`) → [`ltfsck`][ltfsck_fn] → [`check_ltfs_volume`][check_ltfs_volume] → [`rollback`][ltfsck_rollback].
3. Quay lại [`ltfs_check_medium`][ltfs_check_medium] với các tham số `deep`, `recover_extra`; và [`tape_seek_eod`][tape_seek_eod], [`tape_locate_last_index`][tape_locate_last_index].
- Sản phẩm: bảng kịch bản → trạng thái băng dự đoán → kết quả recovery dự đoán → dữ liệu mất. Runbook 1 trang cho người vận hành vẫn viết được ở chế độ đọc.

### Giai đoạn 5 · Tầng thiết bị

**11 · Lớp tape & backend file** ([đề](lessons/11-tape-layer.md))
1. [`struct tape_ops`][tape_ops]: lần này đọc kỹ.
2. [`tape.c`][tape_c]: [`tape_seek_append_position`][tape_seek_append_position], [`tape_seek`][tape_seek], [`tape_write`][tape_write].
3. [`filedebug_tc.c`][filedebug_tc_c]: [`filedebug_write`][filedebug_write], [`filedebug_locate`][filedebug_locate], [`filedebug_readpos`][filedebug_readpos].
4. Cơ chế giả lập lỗi: [`docs/filedebug_tc_conf.xml`][filedebug_conf_xml] và [`filedebug_conf_tc.c`][filedebug_conf_tc_c].

**12 · SCSI backend sg** ([đề](lessons/12-scsi-backend.md))
1. [`sg_locate`][sg_locate] hoặc [`sg_readpos`][sg_readpos] trong `sg_tape.c`.
2. [`sg_issue_cdb_command`][sg_issue_cdb_command] trong `sg_scsi_tape.c`, kèm [`sg_io_hdr_t`][ext-sg-io].
3. [`sg_sense2errno`][sg_sense2errno]: sense → mã lỗi.
4. [`vendor_compat.c`][vendor_compat_c].
5. Hai commit: [`d10f449`][commit_d10f449] và bản revert [`7c01479`][commit_7c01479].

**14 · Locking & đồng thời** ([đề](lessons/14-locking.md))
1. [`ltfs_locking.h`][ltfs_locking_h], [`ltfs_locking_old.h`][ltfs_locking_old_h], [`ltfs_locking_new.h`][ltfs_locking_new_h].
2. Quay lại các hàm đã đọc ở bài 05, 07, 08, đánh dấu mọi chỗ lấy/nhả lock.
- Sản phẩm: sơ đồ thứ bậc lock và một kịch bản deadlock giả định.

### Giai đoạn 6 · Tổng hợp

**15 · So sánh SFS và LTFS** ([đề](lessons/15-sfs-comparison.md)): giữ nguyên đề. Đề xuất cải tiến được phép lấy bằng chứng là một đoạn code LTFS thay cho thí nghiệm.

**16 · Bài viết tổng kết** (thay cho capstone code, capstone dời sang giai đoạn thực hành): một tài liệu "LTFS từ syscall đến băng từ" dài 8–15 trang, viết cho đồng nghiệp chưa biết LTFS, gồm sơ đồ kiến trúc, luồng ghi/đọc, vòng đời index, recovery và tầng SCSI. Đây là bằng chứng rằng bạn đã hiểu sâu chứ không chỉ đọc qua.

<!-- Link tài liệu ngoài -->
[ext-tape-intro]: https://wr.informatik.uni-hamburg.de/_media/teaching/sommersemester_2016/sds16_muras_lto-report.pdf
[ext-wiki-lto]: https://en.wikipedia.org/wiki/Linear_Tape-Open
[ext-wiki-ltfs]: https://en.wikipedia.org/wiki/Linear_Tape_File_System
[ext-ibm-scsi]: https://www.ibm.com/support/pages/system/files/inline-files/%5BAPPROVED%5D%20LTO%20SCSI%20Reference%20GA32-0928-06.pdf
[ext-ibm-scsi-old]: https://public.dhe.ibm.com/systems/support/system_x_pdf/tape_scsi_reference.pdf
[ext-ltfs-24]: https://www.snia.org/sites/default/files/technical-work/ltfs/release/SNIA-LTFS-Format-2.4.0-TechPosition.pdf
[ext-ltfs-25]: https://www.snia.org/sites/default/files/technical-work/ltfs/release/SNIA-LTFS-Format-v2.5-Technical-Position.pdf
[ext-ltfs-std]: https://www.snia.org/tech_activities/standards/curr_standards/ltfs
[ext-sg-io]: https://tldp.org/HOWTO/SCSI-Generic-HOWTO/sg_io_hdr_t.html

<!-- Link code LTFS, cố định ở commit 41b843f -->
[ssc_op_codes]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/tape_drivers/ssc_op_codes.h
[spc_op_codes]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/tape_drivers/spc_op_codes.h
[tape_ops]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/tape_ops.h#L300
[sg_sense2errno]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/tape_drivers/linux/sg/sg_scsi_tape.c#L67
[ltfs_version]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs.h#L157
[ltfs_format_tape]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs.c#L3025
[label_c]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/label.c
[main_c]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/main.c#L565
[ltfs_ops]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/ltfs_fuse.c#L1205
[s_volume]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs.h#L392
[s_index]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs.h#L496
[s_dentry]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs.h#L279
[s_extent]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs.h#L243
[s_tape_offset]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs.h#L235
[s_device_data]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/tape.h#L97
[plugin_load]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/plugin.c#L71
[fs_c]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/fs.c
[ltfs_fuse_write]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/ltfs_fuse.c#L898
[ltfs_fsops_write]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs_fsops.c#L1750
[unified_write]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/iosched/unified.c#L661
[ltfs_fsraw_write]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs_fsops_raw.c#L499
[tape_write]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/tape.c#L1188
[ltfs_fsops_flush]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs_fsops.c#L1871
[ltfs_fsops_close]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs_fsops.c#L181
[iosched_ops]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/iosched_ops.h#L58
[unified_c]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/iosched/unified.c
[unified_flush_all]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/iosched/unified.c#L246
[unified_writer_thread]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/iosched/unified.c#L1107
[cache_manager_c]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/iosched/cache_manager.c
[cache_alloc]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/iosched/cache_manager.c#L201
[fcfs_c]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/iosched/fcfs.c
[ltfs_get_rao_list]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs.c#L4533
[ltfs_fsops_read]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs_fsops.c#L1790
[unified_read]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/iosched/unified.c#L487
[ltfs_fsraw_read]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs_fsops_raw.c#L548
[tape_seek]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/tape.c#L1000
[tape_read]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/tape.c#L1347
[xattr_strip_name]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/xattr.c#L1750
[xattr_is_stored_vea]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/xattr.c#L266
[xattr_is_virtual]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/xattr.c#L405
[ltfs_fsops_setxattr]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs_fsops.c#L995
[fsops_ltfs_sync]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs_fsops.c#L1060
[xattr_ltfs_sync]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/xattr.c#L871
[ltfs_sync_index]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs.c#L3563
[ltfs_write_index]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs.c#L2432
[xml_schema_to_tape]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/xml_writer_libltfs.c#L824
[periodic_sync_c]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/periodic_sync.c
[periodic_sync_init]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/periodic_sync.c#L152
[index_criteria_c]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/index_criteria.c
[index_criteria_parse]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/index_criteria.c#L376
[ltfs_mount]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs.c#L1571
[ltfs_check_pointers]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs_internal.c#L655
[ltfs_check_medium]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs_internal.c#L1006
[tape_get_cart_coherency]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/tape.c#L1695
[tape_set_cart_coherency]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/tape.c#L1768
[ltfsck_main]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/utils/ltfsck.c#L234
[ltfsck_fn]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/utils/ltfsck.c#L607
[check_ltfs_volume]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/utils/ltfsck.c#L748
[ltfsck_rollback]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/utils/ltfsck.c#L1323
[tape_seek_eod]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/tape.c#L1047
[tape_locate_last_index]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/tape.c#L2304
[tape_c]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/tape.c
[tape_seek_append_position]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/tape.c#L837
[filedebug_tc_c]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/tape_drivers/generic/file/filedebug_tc.c
[filedebug_write]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/tape_drivers/generic/file/filedebug_tc.c#L825
[filedebug_locate]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/tape_drivers/generic/file/filedebug_tc.c#L1129
[filedebug_readpos]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/tape_drivers/generic/file/filedebug_tc.c#L1762
[filedebug_conf_xml]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/docs/filedebug_tc_conf.xml
[filedebug_conf_tc_c]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/tape_drivers/generic/file/filedebug_conf_tc.c
[sg_locate]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/tape_drivers/linux/sg/sg_tape.c#L2386
[sg_readpos]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/tape_drivers/linux/sg/sg_tape.c#L2867
[sg_issue_cdb_command]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/tape_drivers/linux/sg/sg_scsi_tape.c#L187
[vendor_compat_c]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/tape_drivers/vendor_compat.c
[ltfs_locking_h]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs_locking.h
[ltfs_locking_old_h]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs_locking_old.h
[ltfs_locking_new_h]: https://github.com/LinearTapeFileSystem/ltfs/blob/41b843fb1b5cebb2f3d38a0566dbd9320543fb85/src/libltfs/ltfs_locking_new.h
[commit_d10f449]: https://github.com/LinearTapeFileSystem/ltfs/commit/d10f449eeac73fbfebcc31addc76b9a943ddf085
[commit_7c01479]: https://github.com/LinearTapeFileSystem/ltfs/commit/7c014793014d3a975a67a6f15ad64750a34fa727

## Tiến độ

| # | Bài | Giai đoạn | Trạng thái | Sản phẩm |
|---|---|---|---|---|
| 00 | [Môi trường](lessons/00-setup.md) | — | ✅ Xong (chỉ đọc) | [notes/00-setup.md](notes/00-setup.md) |
| 01 | [Băng từ & SCSI cơ bản](lessons/01-tape-scsi-basics.md) | 1 | 🟨 Đang làm | [notes/01-tape-scsi.md](notes/01-tape-scsi.md) |
| 02 | [Đặc tả LTFS](lessons/02-ltfs-spec.md) | 1 | 🟨 Đang làm | [notes/02-ltfs-spec.md](notes/02-ltfs-spec.md) |
| 03 | [Bố cục trên băng](lessons/03-on-tape-layout.md) | 1 | ⬜ Chưa | |
| 04 | [Cấu trúc & kiến trúc](lessons/04-core-structures.md) | 2 | ⬜ Chưa | |
| 05 | [Luồng ghi](lessons/05-write-path.md) | 3 | ⬜ Chưa | |
| 13 | [IOSched & cache](lessons/13-iosched.md) | 3 | ⬜ Chưa | |
| 06 | [Luồng đọc](lessons/06-read-path.md) | 3 | ⬜ Chưa | |
| 10 | [Xattr](lessons/10-xattr.md) | 3 | ⬜ Chưa | |
| 07 | [Ghi index & sync](lessons/07-index-sync.md) | 4 | ⬜ Chưa | |
| 08 | [Mount & chọn index](lessons/08-mount.md) | 4 | ⬜ Chưa | |
| 09 | [Crash & recovery](lessons/09-crash-recovery.md) | 4 | ⬜ Chưa | |
| 11 | [Lớp tape & backend file](lessons/11-tape-layer.md) | 5 | ⬜ Chưa | |
| 12 | [SCSI backend sg](lessons/12-scsi-backend.md) | 5 | ⬜ Chưa | |
| 14 | [Locking & đồng thời](lessons/14-locking.md) | 5 | ⬜ Chưa | |
| 15 | [So sánh SFS và LTFS](lessons/15-sfs-comparison.md) | 6 | ⬜ Chưa | |
| 16 | Bài viết tổng kết | 6 | ⬜ Chưa | |

Ký hiệu: ⬜ Chưa · 🟨 Đang làm · ✅ Xong (chế độ đọc) · ✅✅ Xong cả thực hành

## Mốc "hero" ở chế độ đọc

- [ ] Vẽ được sơ đồ kiến trúc toàn bộ LTFS mà không cần mở code (bài 04, 05, 11, 13).
- [ ] Giải thích được Write → Sync → Unmount → Crash → Recovery ở mức từng block, đối chiếu được với băng mẫu (bài 07, 08, 09).
- [ ] Viết được call chain của một lệnh SCSI từ syscall xuống `SG_IO` chỉ bằng đọc code (bài 12).
- [ ] Viết xong tài liệu so sánh kiến trúc LTFS và SFS Archive (bài 15).
- [ ] Viết xong bài tổng kết "LTFS từ syscall đến băng từ" (bài 16).

## Để dành cho giai đoạn thực hành

Khi quay lại thực hành, mỗi bài có thể nâng từ ✅ lên ✅✅ bằng cách kiểm chứng mục "Muốn kiểm chứng khi thực hành" trong notes của bài đó, cùng các việc sau:

| Bài | Việc thực hành bị hoãn |
|---|---|
| 01 | Chạy `scripts/trace01.sh`, chú thích trace SCSI thật |
| 02 | Tự tạo băng mẫu mới, tự viết index XML và cho LTFS mount thử |
| 03 | Chạy `scripts/exp.sh` với kịch bản tự nghĩ, đoán đúng 100% bố cục |
| 05 | gdb với breakpoint `ltfs_fsops_write`, `unified_write`, `tape_write`; ghi file 10 KB / 600 KB / 5 MB |
| 06 | Xác nhận block tính tay bằng gdb |
| 07 | Mount với `-o sync_type=time@1`, quan sát chuỗi index |
| 08 | Sửa/xoá file `*_R`/`attr_*` để kích hoạt ít nhất 3 nhánh của `_ltfs_check_pointers` |
| 09 | Chạy `crash.sh`, `fsck.sh`, `fsck2.sh`; crash giữa `xml_schema_to_tape`; `ltfsck -r -g 2` |
| 10 | Thử `setfattr` với các tên xattr đã dự đoán |
| 11 | Giả lập lỗi bằng `filedebug_tc_conf.xml`, lần theo lỗi lên tới FUSE |
| 12 | (Nếu có ổ thật) `-o devname=/dev/sgN -o verbose=6` |
| 13 | Ghi song song 3 file, kiểm tra bố cục extent |
| 16 | Capstone code: index diff tool, fault injection suite, unit test, hoặc công cụ đối soát SFS (xem [lessons/16-capstone.md](lessons/16-capstone.md)) |

## Cấu trúc repo

```
lessons/      Đề bài: mục tiêu, câu hỏi, việc cần làm, tiêu chí hoàn thành. Không có đáp án.
notes/        Bài làm của bạn: mỗi bài một file notes/NN-*.md.
diagrams/     Sơ đồ tự vẽ (ảnh chụp, .drawio, .excalidraw, mermaid...).
experiments/  Log và kết quả các lần chạy thử, đặt tên theo ngày và bài. Ở chế độ đọc, dùng làm tư liệu đối chiếu.
scripts/      Script dùng chung để build, tạo kịch bản và dump băng. Ở chế độ đọc, đọc như kịch bản trên giấy.
```

## Cách học

1. Đọc mục tiêu và câu hỏi then chốt trong `lessons/`, rồi đọc theo danh sách ở README này.
2. Ghi lại vào `notes/` **bằng lời của bạn**: call chain, câu trả lời kèm `file:dòng`, chỗ còn chưa hiểu, chỗ muốn kiểm chứng.
3. Nhờ Claude chấm: dán ghi chú vào và yêu cầu chất vấn, đừng xin đáp án.
4. Chỉ hỏi gợi ý sau khi đã bí khoảng 20–30 phút.
