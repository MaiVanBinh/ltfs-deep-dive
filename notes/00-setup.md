# 00 · Môi trường thực hành: ghi chú

> Bài này được đánh dấu **chỉ đọc**. Đáp án dưới đây do Claude soạn, dựa trên các lần chạy thật trong WSL `Rhel9Test` ngày 2026-11-25 và trên code ở commit `41b843f`.

- Ngày: 2026-11-25
- Commit LTFS đã build: `41b843f` (Release v2.4.9.1)
- Prefix cài đặt: `/opt/ltfs`
- Môi trường: WSL `Rhel9Test` (RHEL 9.8, user root, có sẵn `/dev/fuse`)

## 0. Các bước chạy để đạt mục tiêu (copy là chạy được)

### 0.1 Chuẩn bị phụ thuộc (chỉ làm một lần)
RHEL không có subscription nên repo của Red Hat trả về 403. Gói thiếu duy nhất là `fuse-devel`, lấy từ repo CRB của AlmaLinux 9 (tương thích nhị phân, có kiểm tra GPG):

```bash
dnf install -y --disablerepo='*' \
  --repofrompath=alma-crb,https://repo.almalinux.org/almalinux/9/CRB/x86_64/os/ \
  --setopt=alma-crb.gpgcheck=1 \
  --setopt=alma-crb.gpgkey=https://repo.almalinux.org/almalinux/RPM-GPG-KEY-AlmaLinux-9 \
  fuse-devel
```

Các gói còn lại đã có sẵn: automake, autoconf, libtool, libuuid-devel, libxml2-devel, net-snmp-devel, libicu-devel, fuse.

### 0.2 Build
Từ PowerShell:
```powershell
wsl -d Rhel9Test -e sh /mnt/d/gemiso/ltfs-deep-dive/scripts/build.sh
```
Kết quả cuối cùng phải liệt kê ra `ltfs  ltfs_ordered_copy  ltfsck  mkltfs`.

### 0.3 Vòng đời một volume (làm tay)
```bash
wsl -d Rhel9Test
export PATH=/opt/ltfs/bin:$PATH LD_LIBRARY_PATH=/opt/ltfs/lib
rm -rf /tmp/ltfs; mkdir -p /tmp/ltfs/tape /mnt/ltfs
mkltfs -e file -d /tmp/ltfs/tape                                  # format băng giả
ltfs -o tape_backend=file -o devname=/tmp/ltfs/tape /mnt/ltfs     # mount
cp /etc/os-release /mnt/ltfs/ && ls -l /mnt/ltfs                  # ghi thử
fusermount -u /mnt/ltfs                                           # unmount, lúc này index được ghi
ls -l /tmp/ltfs/tape                                              # xem các "block" trên đĩa
sh /mnt/d/gemiso/ltfs-deep-dive/scripts/dump.sh /tmp/ltfs/tape    # xem bố cục đã được giải mã
```
Có thể chạy cả vòng này bằng `scripts/exp.sh`.

## 1. Giải thích `scripts/build.sh`

| Dòng | Làm gì | Vì sao cần |
|---|---|---|
| `rm -rf /root/ltfs-src` | Xoá bản source cũ | Đảm bảo build sạch, không lẫn file sinh ra từ lần trước |
| `git -c core.autocrlf=false clone "$SRC" /root/ltfs-src` | Clone repo từ ổ D: vào filesystem Linux | Bản checkout trên Windows có xuống dòng CRLF. Clone với `autocrlf=false` lấy thẳng nội dung từ git object, nên file có LF. Build trên ext4 cũng nhanh hơn nhiều so với `/mnt/d` |
| `git submodule update --init` | Tải submodule `uthash` | `src/libltfs/uthash.h` include `uthash_submodule/src/uthash.h`. Thiếu nó thì mọi file `.c` include `ltfs.h` đều lỗi |
| `./autogen.sh` | Chạy autoreconf: sinh `configure` từ `configure.ac` và `Makefile.in` từ `Makefile.am` | Repo chỉ lưu file nguồn của autotools, không lưu file đã sinh |
| `./configure --prefix=/opt/ltfs` | Dò thư viện (fuse, libxml2, icu, snmp, uuid…) và sinh `Makefile` | `--prefix` quyết định nơi cài binary, plugin và `ltfs.conf` |
| `make -j8` | Biên dịch song song 8 luồng | Build ra `libltfs`, các plugin (`libtape-*.so`, `libiosched-*.so`, `libkmi-*.so`) và các tool |
| `make install` | Cài vào prefix | Cài `bin/`, `lib/`, `lib/ltfs/` (plugin), `etc/ltfs.conf`. `ltfs` tìm plugin dựa theo `ltfs.conf` này |

## 2. Lệnh đã chạy
Xem mục 0. Trong lần làm thật, thứ tự là: kiểm tra phụ thuộc (`rpm -q ...`) → cài `fuse-devel` (lần đầu thất bại, xem mục 3) → `cp -r` repo (thất bại) → `git clone` → thêm submodule → build thành công.

## 3. Lỗi gặp phải

| Lỗi (nguyên văn) | Nguyên nhân | Cách sửa |
|---|---|---|
| `Status code: 403 for https://cdn.redhat.com/...` | Máy RHEL không có subscription còn hiệu lực | Lấy `fuse-devel` từ AlmaLinux 9, **repo CRB** (không có trong AppStream) |
| `No match for argument: fuse-devel` | Trên EL9, `fuse-devel` nằm trong CRB chứ không phải AppStream | Đổi sang repo `.../9/CRB/...` |
| `C compiler cannot create executables` và trong `config.log`: `missing terminating " character` ở `#define PACKAGE_VERSION "2.4.9.1  (Prelim) "` | File `VERSION` có CRLF. `configure.ac` đọc file này bằng awk, nên ký tự `\r` lọt vào giữa chuỗi C | Clone bằng git với `core.autocrlf=false`, không copy thư mục |
| `fatal error: uthash_submodule/src/uthash.h: No such file or directory` | Chưa tải submodule | `git submodule update --init` |

## 4. Vòng đời một volume
Kết quả `ls -l /tmp/ltfs/tape` sau kịch bản format → fileA → sync → fileB → unmount (đã rút gọn):

```
--w------- 80      0_0_R     -rw-r--r-- 0  0_1_F     --w------- 489  0_2_R
-rw-r--r-- 0       0_3_F     -rw-r--r-- 0  0_4_F     --w------- 2150 0_5_R
-rw-r--r-- 0       0_6_F     -rw-r--r-- 0  0_7_E
--w------- 80      1_0_R  ...  --w------- 300000 1_7_R   --w------- 1579 1_9_R
--w------- 200000  1_11_R      --w------- 2150   1_13_R  -rw-r--r-- 0    1_15_E
-rw-r--r-- 6  attr_0_1623   -rw-r--r-- 37 attr_0_801 ...  -rw-r--r-- 75 attr_1_80c
-rw-r--r-- 511 filedebug_tc_conf.xml
```

## 5. Câu hỏi then chốt

**Q1. Vì sao `./configure` hỏng khi copy repo trực tiếp từ ổ D:?**

> Bằng chứng (`cat -A VERSION` trên bản checkout Windows):
> ```
> 2.4.9.1^M$
> (Prelim)^M$
> ```
> `^M` là ký tự `\r` (CR). Git trên Windows bật `core.autocrlf=true`, nên mọi file text được checkout ra với CRLF.
>
> `configure.ac:43` ghép dòng 1 và dòng 2 của `VERSION` bằng awk để làm `PACKAGE_VERSION`. Ký tự `\r` đi theo vào `confdefs.h` thành `#define PACKAGE_VERSION "2.4.9.1\r (Prelim)\r"`, và gcc báo `missing terminating "`. Vì đây là lần đầu configure thử biên dịch (bước "C compiler works"), lỗi hiện ra dưới dạng gây hiểu nhầm: *C compiler cannot create executables*. Thực ra compiler không hỏng.
>
> `autogen.sh` cũng hỏng theo cùng lý do: shell gặp `\r` ở cuối mỗi lệnh.

**Q2. Submodule `uthash` dùng để làm gì trong LTFS?**

> Thiếu nó thì build hỏng ngay ở file `.c` đầu tiên include `ltfs.h` (chuỗi include `ltfs.h` → `ltfstrace.h` → `uthash.h`).
>
> `uthash` là thư viện hash table viết hoàn toàn bằng macro trong header. LTFS dùng nó cho:
> - **Danh sách con của thư mục**: `dentry->child_list` (`src/libltfs/fs.c`, `fs_add_key_to_hash_table`, `HASH_FIND_STR`). Tra tên file trong một thư mục có hàng triệu file là O(1).
> - Đọc/ghi index XML (`xml_reader_libltfs.c`, `xml_writer_libltfs.c`), duyệt cây (`ltfs_internal.c`), bảng ánh xạ mã lỗi (`arch/errormap.c`), bảng trace (`ltfstrace.c`).
>
> Ý nghĩa: toàn bộ cây thư mục của index được giữ trong RAM dưới dạng các hash table lồng nhau. Đây là lý do mount một băng có rất nhiều file sẽ tốn RAM.

**Q3. Backend `file` lưu một "block băng" thành cái gì trên đĩa? Tên `1_9_R` nghĩa là gì?**

> Mỗi **record (block) trên băng là một file riêng** trong thư mục `devname`. Tên file theo định dạng `"%s/%d_%"PRIu64"_%c"` = `<partition>_<block>_<loại>`.
> Code xác nhận: `src/tape_drivers/generic/file/filedebug_tc.c:2518` (`_filedebug_make_filename`) và `:196` (`rec_suffixes = "RFE"`).
>
> - Phần `1`: **partition SCSI số 1**, tức DP (data partition, ID `b`). Partition `0` là IP (ID `a`).
> - Phần `9`: **số block 9** trong partition đó, đếm từ 0. Đó cũng là giá trị mà READ POSITION trả về.
> - Phần `R` (Record) là block dữ liệu, nội dung file chính là nội dung block. Các hậu tố khác: `F` là filemark (file rỗng), `E` là EOD (end of data, file rỗng).
>
> Vậy `1_9_R` là block 9 của DP, và trong kịch bản trên đó là **index XML generation 2** (dài 1579 byte).
>
> Những thứ khác trong thư mục:
> - `attr_<partition>_<id hex>` (`filedebug_tc.c:2535`) giả lập **MAM** (bộ nhớ trên cartridge). Ví dụ: `0x0800` vendor, `0x0801` application name, `0x0802` application version, `0x0806` barcode, `0x080B` format version, `0x0009` Volume Change Reference, `0x1623` trạng thái khoá volume. Riêng **`0x080C` là coherency**, có một bản cho mỗi partition (`attr_0_80c`, `attr_1_80c`) và lưu generation cùng vị trí index cuối của partition đó. Mount dùng nó để đi tắt (bài 08). Tên các mã có trong `src/libltfs/tape_ops.h:249-271`.
> - `filedebug_tc_conf.xml`: cấu hình của cartridge giả (kích thước, giả lập lỗi…). Xem bài 11.
> - Quyền `--w-------` trên file `R` là do backend tự đặt, không ảnh hưởng gì.

## 6. Năm tuỳ chọn quan trọng

| Lệnh | Tuỳ chọn | Tác dụng | Vì sao người vận hành phải biết |
|---|---|---|---|
| `mkltfs` | `-d <dev>` / `-f` | Chọn thiết bị / ép format kể cả khi băng đã là LTFS | `-f` **xoá sạch dữ liệu** trên băng có sẵn LTFS. Đây là thao tác nguy hiểm nhất |
| `mkltfs` | `-s <serial>`, `-n <name>` | Đặt barcode (6 ký tự) và tên volume | Hệ thống quản lý như SFS nhận diện băng bằng barcode và UUID. Đặt sai sẽ khó đối soát |
| `ltfs` | `-o sync_type=<unmount\|time@N\|close>` | Khi nào ghi index. Mặc định là `time@5` (5 phút) | Quyết định **lượng dữ liệu có thể mất khi mất điện**: dữ liệu ghi sau lần sync cuối sẽ không có index trỏ tới (xem bài 09) |
| `ltfs` | `-o rollback_mount=<gen>` | Mount chỉ đọc tại một generation cũ | Lấy lại trạng thái cũ khi index mới bị hỏng hoặc bị xoá nhầm, mà không làm thay đổi băng |
| `ltfs` | `-o force_mount_no_eod` | Mount chỉ đọc khi băng bị mất EOD | Cứu dữ liệu khỏi băng bị hỏng EOD do mất điện giữa lúc ghi. Kết hợp với `ltfsck -z` |

Hai tuỳ chọn đáng biết thêm: `-o eject` (nhả băng sau unmount, dùng trong thư viện băng) và `-o work_directory` (nơi lưu cache và index tạm, mặc định `/tmp/ltfs`).

## 7. Còn chưa hiểu / muốn hỏi thêm
- Vì sao backend file không có thư mục con theo cartridge, trong khi code có xử lý `dirlink` (`filedebug_tc.c:1582`)? → để tìm hiểu ở bài 11.

## 8. Tự đánh giá theo tiêu chí hoàn thành
- [x] Build lại được từ đầu chỉ bằng ghi chú này (mục 0).
- [x] Giải thích được tên file `1_9_R` trong thư mục băng giả (Q3).
