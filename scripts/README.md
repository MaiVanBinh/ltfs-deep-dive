# Scripts

Chạy trong WSL `Rhel9Test`, bằng quyền root. Trong PowerShell gọi như sau:

```powershell
wsl -d Rhel9Test -e sh /mnt/d/gemiso/ltfs-deep-dive/scripts/exp.sh
```

| Script | Việc nó làm | Bài |
|---|---|---|
| `build.sh [src]` | Clone LTFS (xuống dòng LF, có submodule), build và cài vào `/opt/ltfs` | 00 |
| `dump.sh <dir>` | In bố cục block của băng giả: VOL1, label, FM, index (gen, selfptr, backptr), data | 03+ |
| `exp.sh` | format → fileA → `ltfs.sync` → fileB → unmount, dump sau mỗi bước | 03, 07 |
| `crash.sh` | Chạy tiếp sau `exp.sh`: ghi, sync, ghi thêm, `kill -9`, mount lại | 08, 09 |
| `fsck.sh` | Tạo lại trạng thái crash, sao lưu vào `/tmp/ltfs-crash-backup`, chạy `ltfsck -l` rồi `-f` | 09 |
| `fsck2.sh` | Khôi phục bản sao lưu, chạy `ltfsck -f` **trước tiên**, kiểm tra lost+found bằng md5 | 09 |

Mọi script đều **xoá `/tmp/ltfs`**. Hãy sao lưu trước nếu muốn giữ lại trạng thái băng.
