# Bài 02: Tiến Trình (Process), Cây Cha-Con & Quyền Hạn (`rwx`, `sudo`, Group `tape`)

- **Giai đoạn**: Phase 0 — Xóa mù Linux & Terminal
- **Thời lượng**: 30–45 phút
- **Mục tiêu sau bài này**:
  1. Hiểu một chương trình khi chạy trên Linux trở thành **Process** như thế nào (`PID`, `PPID`, `USER`, `STAT`, `ETIME`).
  2. Biết tự soi cây tiến trình của hệ thống IMA (`ImaAgent` → `ImaCore`, tiến trình `ltfs`) và phát hiện tiến trình bị treo hoặc chạy quá lâu.
  3. Đọc hiểu trọn vẹn chuỗi quyền kiểu `crw-rw---- 1 root tape` trên thiết bị `/dev/sg*` để tự chẩn đoán lỗi `Permission denied` mà không cần đoán mò.

---

## Phần 1: Hiểu Tiến Trình (Process) Bằng Hình Dung

### 1.1 File chương trình vs Process
- **File chương trình** (ví dụ `/usr/bin/ltfs` hay `ImaCore`) giống như **tờ công thức nấu ăn** nằm yên trên ổ cứng.
- **Process (Tiến trình)** giống như **người đầu bếp đang thực sự đứng nấu** trong bếp (nằm trong RAM). Cùng 1 file `ltfs`, bạn có thể chạy 2 process đồng thời — 1 cái phụ trách `/dev/sg2` (Tape0), 1 cái phụ trách `/dev/sg3` (Tape1)!

### 1.2 5 "thông tin căn cước" của mọi Process trên server IMA

| Cột | Ý nghĩa | Tại sao quan trọng khi debug IMA/LTFS? |
| :--- | :--- | :--- |
| **`PID`** | Process ID — mã số duy nhất của tiến trình (vd: `4821`). | Dùng để soi `/proc/4821/fd`, `/proc/4821/stack`, hoặc gửi tín hiệu tắt. |
| **`PPID`** | Parent PID — mã số của **tiến trình cha** đã đẻ ra nó. | Trong IMA, `ImaAgent` là cha, mỗi job Archive/Restore sẽ đẻ ra 1 con `ImaCore`. Nếu thấy `PPID = 1` (`systemd`) nghĩa là tiến trình chạy độc lập hoặc cha nó đã chết (orphan). |
| **`USER`** | Tài khoản đang chạy tiến trình (`root`, `ima`, ...). | Quyết định tiến trình này có đủ quyền đụng vào `/dev/sg*` và `/ltfs/` hay không! |
| **`STAT`** | Trạng thái hiện tại (`R`, `S`, `D`, `Z`, ...). | Thấy chữ **`D`** là đèn đỏ: đang kẹt sâu trong kernel chờ ổ băng / NFS / FUSE! (Sẽ đào sâu ở Bài 05). |
| **`ETIME`** | Thời gian đã chạy liên tục (vd: `03:12:45` hoặc `5-02:10:00`). | Thấy 1 con `ImaCore` hay `ltfs` chạy suốt 2 ngày không tắt trong khi job đáng ra chỉ mất 10 phút → **tiến trình treo / mồ côi**! |

---

## Phần 2: Hiểu Quyền Hạn Linux (`rwx`, User, Group, `sudo`)

Ở Bài 01, bạn đã thấy dòng này khi gõ `ls -la /dev/sg2`:

```text
crw-rw---- 1 root tape 21, 2 Dec 02 09:00 /dev/sg2
│└┬┘└┬┘└┬┘   └─┬─┘└─┬─┘
│ │  │  │      │    └── Nhóm sở hữu (Group): tape
│ │  │  │      └─────── Chủ sở hữu (Owner/User): root
│ │  │  └────────────── Quyền của NGƯỜI KHÁC (Others): --- (không có quyền gì!)
│ │  └───────────────── Quyền của NHÓM tape (Group): rw- (được Đọc + Ghi)
│ └──────────────────── Quyền của CHỦ root (Owner): rw- (được Đọc + Ghi)
└────────────────────── Loại file: c (character device)
```

### Quy tắc đọc quyền trong 5 giây
- Có **3 nhóm đối tượng** luôn xếp theo thứ tự: **Chủ (User) → Nhóm (Group) → Người khác (Others)**.
- Mỗi nhóm có tối đa 3 chữ cái:
  - **`r`** (read = 4): được đọc (với thư mục là được `ls`).
  - **`w`** (write = 2): được ghi/sửa/xóa.
  - **`x`** (execute = 1): được chạy như chương trình (với thư mục là **được `cd` vào bên trong**!).
- **Áp dụng ngay vào lỗi thực tế trên server khách hàng**:
  - Giả sử `ImaAgent` hoặc bạn đang đăng nhập bằng user `ubuntu` (chứ không phải `root`).
  - Bạn chạy `sg_tur /dev/sg2` và nhận lỗi `Permission denied`.
  - Bạn nhìn `ls -la /dev/sg2` thấy `crw-rw---- 1 root tape`.
  - Bạn chạy `id` để xem mình đang thuộc những group nào: nếu **không có `tape`**, bạn rơi vào nhóm **Others (`---`)** → bị chặn là đúng!
  - **2 cách xử lý**:
    1. Chạy tạm bằng quyền quản trị tối cao **`sudo`** (`sudo sg_tur /dev/sg2`).
    2. Hoặc thêm user đó vào group `tape` (việc của admin hệ thống).

> **Cảnh báo an toàn với `sudo`**: `root` vượt qua MỌI rào cản quyền hạn. Gõ nhầm 1 lệnh với `sudo` (như `mkltfs` nhầm ổ băng hay `rm -rf` nhầm thư mục) là **không có nút Undo**. Trước khi bấm Enter một lệnh có `sudo` làm thay đổi dữ liệu, luôn đọc lại tên thiết bị `/dev/sgX` 2 lần!

---

## Phần 3: 6 Lệnh Lõi Bài 02 Phải Thuộc Tay

```bash
# 1. Xem danh sách tiến trình kèm cây cha-con (dễ nhìn nhất cho IMA!)
ps -ef --forest | grep -iE "ima|ltfs|mhvtl|scst"

# 2. Soi chính xác 6 cột quan trọng nhất (PID, PPID, USER, STAT, thời gian chạy, lệnh)
ps -eo pid,ppid,user,stat,etime,cmd | grep -iE "ima|ltfs| D "

# 3. Xem tổng quan CPU, RAM và ai đang "đốt" máy theo thời gian thực (bấm q để thoát)
top

# 4. Kiểm tra tài khoản hiện tại của tôi là ai & thuộc những group nào?
whoami
id

# 5. Xem RAM thực tế còn trống (chú ý cột "available", đừng hoảng khi cột "free" nhỏ!)
free -h

# 6. Tìm nhanh PID theo tên tiến trình
pgrep -af "ltfs|ImaAgent|ImaCore"
```

> **Mẹo hay về `free -h` (rất hay gây hiểu nhầm khi onsite)**:
> Trên Linux, thấy cột `free` chỉ còn 200 MB **KHÔNG CÓ NGHĨA LÀ HẾT RAM!** Linux chủ động tận dụng RAM rảnh để làm bộ nhớ đệm ổ đĩa (`buff/cache` — ta sẽ học kỹ ở Bài 08). Muốn biết máy thực sự còn bao nhiêu RAM cho ứng dụng dùng, **luôn nhìn cột `available`**!

---

## Phần 4: Bài Thực Hành Trên Máy Lab (Tự gõ tay 100%)

SSH vào máy lab Linux của bạn và chạy lần lượt 5 bài tập sau:

1. **Kiểm tra danh tính & quyền thiết bị**:
   - Gõ `whoami` và `id`. Xem user của bạn có thuộc group `sudo`/`wheel` hay `tape` không.
   - Gõ `ls -la /dev/sg*` — đọc to thành tiếng quyền của 1 file `/dev/sg*` (Owner là ai? Group là ai? Others có quyền gì?).
2. **Soi cây tiến trình IMA / LTFS / mhVTL**:
   - Gõ `ps -ef --forest | grep -iE "ima|ltfs|vtl|scst|postgres"`
   - Thử tìm xem tiến trình nào là cha, tiến trình nào là con.
3. **Soi bảng "căn cước" 6 cột**:
   - Gõ `ps -eo pid,ppid,user,stat,etime,cmd | grep -iE "ima|ltfs|vtl"`
   - Chú ý cột `USER` (chúng đang chạy dưới quyền `root` hay user thường?), cột `STAT`, và cột `ETIME` (đã chạy được bao lâu rồi?).
4. **Dùng `pgrep -af`**:
   - Gõ `pgrep -af "ltfs"` và `pgrep -af "vtl"` (hoặc `pgrep -af "sshd"` nếu lab đang tắt IMA).
   - So sánh sự gọn gàng của `pgrep -af` với `ps aux | grep ...` (nhận ra `ps aux | grep` hay tự in ra chính dòng `grep`, còn `pgrep` thì sạch sẽ!).
5. **Đọc RAM thật bằng `free -h`**:
   - Gõ `free -h` — ghi nhận 3 con số: `total`, `buff/cache`, và `available`.

---

## Phần 5: Bài Kiểm Tra Cuối Bài (Gấp tài liệu — Tự trả lời KHÔNG dùng AI)

Ghi câu trả lời ngay dưới mỗi câu (hoặc nhắn trong chat) rồi báo tôi chấm trước khi qua **Bài 03**:

1. *(Ôn nhanh Bài 01)* File `ima-agent.log` nặng 2 GB. Viết **chính xác 2 lệnh**:
   - Lệnh A: xem đúng 100 dòng cuối của file.
   - Lệnh B: tìm chữ `"timeout"` (không phân biệt hoa/thường) kèm 3 dòng trước và 3 dòng sau.
2. Bạn gõ `ls -la /dev/sg3` ra kết quả:
   `crw-rw---- 1 root tape 21, 3 Dec 02 10:00 /dev/sg3`
   Một kỹ sư đăng nhập bằng user `operator` (kết quả `id` là `uid=1001(operator) gid=1001(operator) groups=1001(operator)`) chạy lệnh đọc `/dev/sg3` không có `sudo` thì có chạy được không? Vì sao?
3. Khi chạy `ps -eo pid,ppid,user,stat,etime,cmd`, bạn thấy dòng:
   `15230  1  root  D  04:15:00  ltfs /ltfs/Tape0 -o devname=/dev/sg2`
   Hãy chỉ ra **2 dấu hiệu bất thường/đáng chú ý nhất** ở dòng này (`STAT` và `ETIME`)!
4. Khách hàng gửi ảnh chụp `free -h` thấy `total: 64Gi`, `used: 12Gi`, `free: 500Mi`, `buff/cache: 51Gi`, `available: 50Gi` rồi hoảng hốt bảo *"Server sắp hết RAM rồi, chỉ còn 500 MB free!"*. Bạn sẽ giải thích cho khách hàng thế nào?

---

## Ghi chú cá nhân của tôi (Tự viết sau khi học xong Bài 02)
- Điều số 1 tôi nhớ nhất: ...
- Điều số 2 tôi nhớ nhất: ...
- Điều còn lấn cấn cần hỏi lại: ...
