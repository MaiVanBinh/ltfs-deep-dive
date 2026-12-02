# Bài 01: Bản Đồ Linux ("Mọi Thứ Đều Là File") & Đọc Log Bằng CLI

- **Giai đoạn**: Phase 0 — Xóa mù Linux & Terminal
- **Thời lượng**: 30–45 phút
- **Mục tiêu sau bài này**:
  1. Hiểu cấu trúc cây thư mục Linux và biết chính xác 6 thư mục quan trọng nhất trên một server chạy IMA / LTFS nằm ở đâu.
  2. Biết đọc, cuộn, lọc và theo dõi log trực tiếp trên terminal mà không cần kéo file log về máy Windows.
  3. Biết đọc nhật ký phần cứng của nhân Linux (`dmesg -T`) — nơi đầu tiên báo lỗi khi ổ băng hoặc cáp SCSI có vấn đề.

---

## Phần 1: Hiểu Linux bằng hình dung (Không học vẹt)

### 1.1 Khác biệt lớn nhất giữa Windows và Linux
Ở **Windows**, bạn có nhiều gốc rễ riêng biệt: `C:\`, `D:\`, `E:\`.
Ở **Linux**, chỉ có **MỘT cây thư mục duy nhất** bắt đầu từ dấu gạch chéo `/` (gọi là **root**). Mọi thứ — từ ổ cứng, NAS, USB cho tới cuộn băng từ LTFS — đều được "gắn" (mount) vào một nhánh nào đó dưới `/`.

### 1.2 Triết lý "Mọi thứ đều là file" — Chìa khóa hiểu toàn bộ server Tape
Trên Linux, **không chỉ tài liệu hay log mới là file**:
- Một ổ đọc băng từ vật lý → hiện ra như một file trong `/dev/` (ví dụ `/dev/sg2`, `/dev/nst0`).
- Một chương trình đang chạy (`ltfs`, `ImaAgent`) → có hẳn một thư mục mang số ID của nó trong `/proc/`.
- Thông tin phần cứng (hãng ổ băng, số serial, dây cáp cắm vào cổng nào) → hiện ra như các file văn bản trong `/sys/`.

Vì vậy, khi biết dùng vài lệnh cơ bản để xem file & thư mục, bạn **đọc được cả phần cứng lẫn bộ não của Linux** mà không cần giao diện đồ họa!

### 1.3 Bản đồ 6 thư mục sống còn trên server IMA

| Thư mục | Vai trò thực tế trên server IMA | Ví dụ bạn sẽ gặp suốt đời |
| :--- | :--- | :--- |
| **`/dev`** | **Phòng thiết bị** — nơi Linux đặt "cổng giao tiếp" tới ổ đĩa, tape drive, robot changer. | `/dev/sg0`, `/dev/sg2` (SCSI generic), `/dev/nst0` (tape drive), `/dev/tape/by-id/` |
| **`/etc`** | **Tủ hồ sơ cấu hình** — chứa mọi file cài đặt hệ thống, service, mạng, NFS, udev. | `/etc/fstab` (danh sách mount tự động), `/etc/udev/rules.d/`, `/etc/systemd/system/` |
| **`/var/log`** | **Sổ nhật ký** — nơi hệ điều hành và ứng dụng ghi lại mọi thứ xảy ra. | `/var/log/syslog` (Ubuntu) hoặc `/var/log/messages` (RHEL/Rocky) |
| **`/proc`** | **Màn hình X-quang của RAM & Tiến trình** — dữ liệu ảo sinh ra theo thời gian thực. | `/proc/mounts` (đang mount gì), `/proc/<PID>/fd` (tiến trình đang mở file/thiết bị nào) |
| **`/sys`** | **Sơ đồ đấu dây phần cứng** — cây thiết bị vật lý mà nhân Linux nhìn thấy. | `/sys/class/scsi_generic/`, `/sys/class/scsi_tape/` |
| **`/ltfs`** & **`/mnt`** | **Điểm gắn (Mount point)** — thư mục để ứng dụng đọc/ghi file trên băng LTFS hoặc NAS. | `/ltfs/Tape0`, `/mnt/nas` |

> **Mẹo nhớ nhanh**:
> - Muốn tìm **thiết bị** → vào `/dev`
> - Muốn sửa **cấu hình** → vào `/etc`
> - Muốn đọc **lỗi đã xảy ra** → vào `/var/log` (và lệnh `dmesg`)
> - Muốn soi **hiện tại đang chạy gì** → vào `/proc` và `/sys`

---

## Phần 2: 8 Lệnh Lõi Đầu Tiên Phải Thuộc Tay

Đừng học nhiều lệnh một lúc. Bài 01 chỉ cần thuộc **đúng 8 lệnh** này:

### Nhóm A — Đi lại và nhìn xung quanh
```bash
pwd                 # (Print Working Directory) Tôi đang đứng ở thư mục nào?
cd /var/log         # (Change Directory) Đi tới thư mục /var/log
ls -la              # Liệt kê toàn bộ file (kể cả file ẩn), hiện rõ quyền, dung lượng, ngày sửa
```
*Mẹo*: Khi nhìn `ls -la`, chú ý **ký tự đầu tiên** ở ngoài cùng bên trái mỗi dòng:
- `-` : file thường (ví dụ file log)
- `d` : thư mục (directory)
- `l` : đường dẫn tắt (symlink — ví dụ `/dev/tape/by-id/... -> ../../sg2`, rất hay gặp ở tape!)
- `c` : character device (như `/dev/sg0`, `/dev/nst0` — thiết bị truyền tuần tự/SCSI!)
- `b` : block device (như `/dev/sda` — ổ cứng!)

### Nhóm B — Đọc file & theo dõi log
```bash
cat <file>          # In toàn bộ nội dung file ra màn hình (chỉ dùng cho file nhỏ!)
less <file>         # Mở file lớn để cuộn lên/xuống an toàn
                    #   Trong less: bấm / rồi gõ từ khóa để tìm, bấm n để nhảy tiếp, bấm G xuống cuối, bấm q để thoát!
tail -n 50 <file>   # Xem 50 dòng cuối cùng của file
tail -f <file>      # THEO DÕI TRỰC TIẾP dòng log mới sinh ra theo thời gian thực (bấm Ctrl+C để dừng)
```

### Nhóm C — Lọc kim trong đống cỏ (`grep` + ống dẫn `|`)
Trong Linux, dấu gạch đứng **`|`** (gọi là **pipe**) lấy kết quả của lệnh bên trái **đổ sang** cho lệnh bên phải xử lý tiếp. Đây là sức mạnh lớn nhất của CLI!

```bash
grep -i "error" app.log                # Tìm dòng chứa chữ error (-i = không phân biệt hoa/thường)
grep -iE "scsi|ltfs|sense|fail" app.log # Tìm dòng chứa 1 trong nhiều từ khóa (-E = dùng dấu | nghĩa là HOẶC)
grep -i -C 3 "sense" app.log           # In thêm 3 dòng TRƯỚC và 3 dòng SAU mỗi dòng khớp (để đọc ngữ cảnh!)
```

### Nhóm D — Đọc nhật ký phần cứng của nhân Linux (`dmesg`)
Mọi sự cố phần cứng (đứt cáp SAS/FC, rớt mạng iSCSI, ổ băng reset, lỗi đọc/ghi vật lý, nhận thiết bị `/dev/sg*` mới) đều được **Linux Kernel** ghi vào bộ đệm vòng (kernel ring buffer) trước khi bất kỳ ứng dụng nào kịp biết!

```bash
dmesg -T | tail -n 50                           # Xem 50 thông báo phần cứng mới nhất (-T = hiện ngày giờ thật!)
dmesg -T | grep -iE "scsi|st[0-9]|sg[0-9]|fuse|nfs|reset|error" | tail -n 40
```

> **Cực kỳ quan trọng**: Nếu gõ `dmesg` trần không có `-T`, cột thời gian bên trái chỉ hiện số giây tính từ lúc bật máy (ví dụ `[184231.045]`), rất khó đối chiếu với giờ xảy ra sự cố của khách hàng. **Hãy luôn tạo thói quen gõ `dmesg -T`!**

---

## Phần 3: Bài Thực Hành Trên Máy Lab (Bắt buộc tự gõ tay!)

Mở terminal SSH vào một máy lab Linux (có `mhvtl` hoặc bất kỳ máy Linux nào bạn đang có), **tự gõ từng lệnh — không copy-paste**:

1. **Khám phá phòng thiết bị `/dev`**:
   - Chạy `ls -la /dev/sg*` và `ls -la /dev/nst*` (nếu có tape/mhvtl).
   - Quan sát ký tự đầu tiên ngoài cùng bên trái: nó là `-`, `d`, `b`, hay `c`?
   - Chạy `ls -la /dev/tape/by-id/` (nếu thư mục này tồn tại): xem mũi tên `->` đang trỏ về file nào.
2. **Soi X-quang bảng mount hiện tại**:
   - Chạy `cat /proc/mounts | grep -iE "ltfs|nfs|fuse"`
   - Đọc thử xem máy lab đang gắn những mount nào và gắn vào thư mục nào.
3. **Đọc nhật ký phần cứng bằng `dmesg -T`**:
   - Chạy `dmesg -T | grep -iE "scsi|mhvtl|iscsi|fuse" | tail -n 30`
   - Chú ý xem có dòng nào ghi nhận `Attached scsi generic sg...` hoặc `Attached scsi tape st...` không.
4. **Luyện dùng `less` trên file log thật**:
   - Mở thử `/var/log/syslog` (Ubuntu/Debian) hoặc `/var/log/messages` (Rocky/RHEL) bằng `sudo less <file>`.
   - Thử bấm `G` (nhảy xuống cuối file), rồi bấm `?error` (tìm ngược từ dưới lên chữ `error`), bấm `n` để nhảy sang kết quả tiếp theo, rồi bấm `q` để thoát.
5. **Luyện `grep` có ngữ cảnh**:
   - Chạy `dmesg -T | grep -i -C 2 "scsi" | tail -n 30` và xem tác dụng của cờ `-C 2`.

---

## Phần 4: Bài Kiểm Tra Cuối Bài (Đóng màn hình — Tự trả lời KHÔNG dùng AI)

Trả lời ngắn gọn bằng lời của chính bạn (gửi câu trả lời cho tôi kiểm tra trước khi mở **Bài 02**):

1. Khách hàng báo *"máy chủ vừa báo lỗi ổ băng lúc 14:32 hôm nay"*. Lệnh nào bạn gõ đầu tiên để xem nhân Linux có ghi nhận lỗi phần cứng vào đúng 14:32 hay không? Tại sao phải có cờ `-T`?
trả lời: dmesg -T và -T để xem ngày giờ
2. Bạn nhìn thấy dòng này khi gõ `ls -la /dev/sg2` và `ls -la /dev/tape/by-id/`:
   - `crw-rw---- 1 root tape 21, 2 ... /dev/sg2`
   - `lrwxrwxrwx 1 root root ... scsi-35001234 -> ../../sg2`
   Ký tự **`c`** và **`l`** ở đầu hai dòng có ý nghĩa gì?
trả lời: c là character device và l là symlink
3. File log `ima-agent.log` nặng 2 GB. Tại sao bạn **không nên** gõ `cat ima-agent.log`, và nên dùng lệnh nào thay thế để xem 100 dòng cuối hoặc tìm chữ `"timeout"` kèm 3 dòng trước/sau?
trả lời: cat sẽ in toàn bộ file ra terminal, có thể không tìm thấy log hữu ích mà còn quá tải ram, .. dung lệnh grep để filter, 
4. Trong 6 thư mục `/dev`, `/etc`, `/var/log`, `/proc`, `/sys`, `/ltfs`: nếu bạn muốn biết **ngay tại giây phút này** Linux đang mount những gì, bạn xem ở thư mục nào? Còn nếu muốn sửa file cấu hình để **lần reboot sau** tự động mount, bạn tìm ở thư mục nào?
trả lời: /proc/mounts, sửa file cấu hình vào /etc
---

## Ghi chú cá nhân của tôi (Tự viết sau khi học xong Bài 01)
- Điều số 1 tôi nhớ nhất: Mọi thứ đều là file
- Điều số 2 tôi nhớ nhất: Luyện dùng less trên file log thật
- Điều còn lấn cấn cần hỏi lại: tạm chưa có
