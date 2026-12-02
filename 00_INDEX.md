# LTFS · SCSI · I/O · Linux OS — Deep-Dive Mastery Tracker

> **Mục tiêu**: Từ con số 0 → Đủ trình độ **Expert onsite**, tự tay chẩn đoán & cứu hộ mọi sự cố trên server khách hàng chạy IMA / LTFS / SCSI mà **không cần AI** và **không cần học lập trình C/C#**.

## Cách học hiệu quả (Bắt buộc tuân thủ)
1. **Học tuần tự từng bài**: Mỗi bài 30–45 phút. Chưa thực hành + chưa tự trả lời xong phần **Kiểm tra cuối bài** thì chưa mở bài sau.
2. **Gõ tay 100% lệnh trên máy lab Linux / `mhvtl`**: Không copy-paste mù — phải gõ từng ký tự để tạo phản xạ tay (muscle memory).
3. **Ghi chú lại bằng lời của chính bạn**: Cuối mỗi bài đều có mục **Ghi chú cá nhân** — tự tóm tắt lại 3 điều bạn nhớ nhất.
4. **Quy tắc 20 phút không AI**: Gặp lỗi thật trên lab, tự dùng kiến thức đã học để soi ít nhất 20 phút trước khi hỏi AI.

---

## Bản đồ 6 tầng hệ thống IMA (Luôn nhớ trong đầu)

```text
[Tầng 6] Ứng dụng IMA        : Web UI, Node API, Postgres, ActiveMQ, ImaAgent, ImaCore
[Tầng 5] Linux OS & Mount    : Process, systemd, quyền, NFS/NAS, FUSE mount (/ltfs/TapeN)
[Tầng 4] LTFS                : Tiến trình ltfs, xattr (user.ltfs.sync), Index XML, ltfsck
[Tầng 3] Linux SCSI Layer    : /dev/sg*, /dev/nst*, /dev/st*, udev, Linux SCSI driver
[Tầng 2] Đường truyền        : Card HBA (SAS/FC), cáp quang/SAS, hoặc iSCSI/SCST + mhvtl
[Tầng 1] Phần cứng vật lý    : Thư viện băng, cánh tay Robot, Tape Drive, cuộn băng LTO
```

---

## Danh sách 20 Bài Học & Checklist Tiến Độ

### Phase 0 — Xóa mù Linux & Terminal (Từ con số 0)
- [x] **Bài 01**: [01_linux_filesystem_and_logs.md](phase0/01_linux_filesystem_and_logs.md) — Bản đồ Linux ("Mọi thứ đều là file") & Đọc/lọc log bằng CLI
- [ ] **Bài 02**: [02_process_and_permissions.md](phase0/02_process_and_permissions.md) — Tiến trình (Process), PID, quyền hạn & `sudo` *(Đang học)*
- [ ] **Bài 03**: `phase0/03_systemd_and_mount.md` — Dịch vụ (`systemctl`, `journalctl`), ổ đĩa (`df`) & gắn thư mục (`mount`)

### Phase 1 — Linux OS Chuyên Sâu Cho Server Tape/Storage
- [ ] **Bài 04**: `phase1/04_proc_and_sys_xray.md` — Đọc X-quang hệ thống qua `/proc` & `/sys` (Tìm ai đang giữ `/dev/sg*` không cần `fuser`)
- [ ] **Bài 05**: `phase1/05_d_state_and_signals.md` — Trạng thái tiến trình (`R/S/D/Z`), `SIGTERM` vs `SIGKILL` & giải mã treo `D`-state bằng `/proc/<pid>/stack`
- [ ] **Bài 06**: `phase1/06_udev_sg_st_mapping.md` — Tại sao `/dev/sg*` & `/dev/st*` nhảy số sau reboot? Làm chủ `udev` & `/dev/tape/by-id/`
- [ ] **Bài 07**: `phase1/07_systemd_boot_order.md` — Boot-order race (`mhvtl-scst → iscsi-scstd → NFS → ImaAgent`) & `enable` vs `start`

### Phase 2 — Linux I/O Stack, FUSE, NFS & Nguyên Lý Băng Từ
- [ ] **Bài 08**: `phase2/08_page_cache_and_io.md` — Đường đi của dữ liệu: RAM Page Cache, vì sao copy đứng yên ở 99% & `sync`/`fsync`
- [ ] **Bài 09**: `phase2/09_fuse_enotconn_and_umount.md` — FUSE là gì? Xử lý `ENOTCONN`, Hung FUSE mount & sự thật về `umount -l`
- [ ] **Bài 10**: `phase2/10_nfs_and_io_bottleneck.md` — NFS `hard` mount treo máy & đo điểm nghẽn I/O bằng `iostat`, `pidstat`, `sar`
- [ ] **Bài 11**: `phase2/11_lto_streaming_and_shoeshining.md` — Đặc thù băng từ LTO: Block size, file nhỏ vs TAR, và bệnh Shoe-shining

### Phase 3 — Làm Chủ SCSI & Tape Library Bằng CLI
- [ ] **Bài 12**: `phase3/12_scsi_topology_hctl.md` — Kiến trúc SCSI (`H:C:T:L`), phân biệt Drive vs Changer, `/dev/st0` vs `/dev/nst0` vs `/dev/sg*`
- [ ] **Bài 13**: `phase3/13_lsscsi_mtx_mt.md` — Làm chủ bộ ba `lsscsi`, `mtx` (điều khiển robot), `mt` (điều khiển đầu từ)
- [ ] **Bài 14**: `phase3/14_sg_tur_inq_logs.md` — Khám sức khỏe phần cứng bằng `sg_tur`, `sg_inq` (Serial VPD `0x80`), `sg_logs` (TapeAlert) & `tapeinfo`
- [ ] **Bài 15**: `phase3/15_scsi_sense_12_codes.md` — Đọc vị Sense Data (`Key / ASC / ASCQ`): Thuộc lòng 12 mã lỗi chiếm 95% ca thực tế
- [ ] **Bài 16**: `phase3/16_prevent_and_reservation.md` — Gỡ kẹt khóa cửa (`05/53/02` + `sg_prevent`) & khóa độc quyền (`0x18` + `sg_persist`)

### Phase 4 — LTFS Internals, Cứu Hộ Băng & Tổng Diễn Tập Onsite
- [ ] **Bài 17**: `phase4/17_ltfs_2_partitions_xml_mam.md` — Cấu trúc 2 Partition (IP/DP), Index XML, chip MAM & bài thực hành đọc trần băng bằng `dd`
- [ ] **Bài 18**: `phase4/18_sync_durability_and_foreign_mount.md` — Cơ chế `user.ltfs.sync`, tại sao sinh ra băng `UNKNOWN` & tránh thảm họa Foreign Mount
- [ ] **Bài 19**: `phase4/19_ltfsck_recovery_playbook.md` — Sổ tay cứu băng bằng `ltfsck` (`-k`, `--full-recovery`, `--rollback-to`) & quy trình phục hồi băng lỗi
- [ ] **Bài 20**: `phase4/20_onsite_6_layer_simulation.md` — Tổng diễn tập: 5 ca sự cố khách hàng hoàn chỉnh (Tắt AI 100%)
