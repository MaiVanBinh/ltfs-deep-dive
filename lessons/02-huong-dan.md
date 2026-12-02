# 02 · Hướng dẫn từng bước

Đề bài: [02-ltfs-spec.md](02-ltfs-spec.md). Bài làm ghi vào [notes/02-ltfs-spec.md](../notes/02-ltfs-spec.md).

Cấu trúc mỗi bước giống bài 01: **Làm** · **Bạn sẽ thấy** · **Ghi vào notes** · **Kiểm tra**.

Tổng khoảng 8 giờ, chia 4 buổi: buổi 1 bước 1–2, buổi 2 bước 3–4, buổi 3 bước 5–6, buổi 4 bước 7–8.

Lệnh `git grep` chạy trong `D:\gemiso\ltfs` (commit `41b843f`). Mẫu băng giả của bài này nằm sẵn ở [experiments/2026-11-27-02/](../experiments/2026-11-27-02/).

---

## Bước 1 · Tạo băng mẫu và nhìn toàn cảnh (30 phút)

**Làm:**

```powershell
wsl -d Rhel9Test -e sh /mnt/d/gemiso/ltfs-deep-dive/scripts/dump02.sh
```

Script format một băng giả, mount, tạo `docs/a.txt` (6 byte) và `docs/b.bin` (1,5 MB = đúng 3 block 512 KB), unmount, rồi in ra mọi index trên băng.

**Bạn sẽ thấy** danh sách file trên băng (lần chạy mẫu ngày 2026-11-27):

```
Partition 0 (a, IP):  0_0_R 0_1_F 0_2_R 0_3_F 0_4_F 0_5_R 0_6_F 0_7_E
Partition 1 (b, DP):  1_0_R 1_1_F 1_2_R 1_3_F 1_4_F 1_5_R 1_6_F
                      1_7_R 1_8_R 1_9_R 1_10_R 1_11_F 1_12_R 1_13_F 1_14_E
```

**Ghi vào notes**, mục 1: vẽ hai dải băng này bằng chữ (như trên), rồi dưới mỗi block ghi nó là gì. Lúc này cứ đoán; các bước sau sẽ xác nhận. Gợi ý: `1_8_R`, `1_9_R`, `1_10_R` đều dài 524288 byte.

**Kiểm tra:** vì sao block 0–4 của **hai** partition giống hệt nhau về hình dạng (R F R F F)?

---

## Bước 2 · Label: VOL1 và LTFS label (60 phút)

### 2.1 VOL1 (block 0)

**Làm:** mở [0_0_R-vol1.txt](../experiments/2026-11-27-02/0_0_R-vol1.txt). Nó chỉ có 80 byte chữ ASCII. So với code tạo ra nó ở `src/libltfs/label.c:174–187` (hàm `label_make_ansi_label`).

**Bạn sẽ thấy:** `VOL1` ở byte 0–3, `L` ở byte 10, `LTFS` ở byte 24–27, `4` ở byte cuối. Barcode (byte 4–9) đang trống vì băng giả không có barcode.

### 2.2 LTFS label (block 2)

**Làm:** mở [0_2_R-label.xml](../experiments/2026-11-27-02/0_2_R-label.xml), đối chiếu với phần "Label construct" trong spec 2.4.

**Ghi vào notes**, mục 2: chú thích từng thẻ của label. Bắt buộc trả lời:

- `<location><partition>a</partition>` trong label ở partition **1** có giá trị gì? (Tự mở `1_2_R` qua `\\wsl$\Rhel9Test\tmp\dump02\tape` để xem.) Thẻ này cho biết điều gì?
- `<partitions><index>a</index><data>b</data>`: chữ `a`/`b` là **partition ID** (logic), còn `0_`/`1_` là **số partition** (vật lý). Code đổi qua lại bằng `ltfs_part_id2num` và mảng `part_num2id`. Hai cái có bắt buộc trùng nhau không?
- `<blocksize>524288</blocksize>` liên quan thế nào tới kích thước `1_8_R`?

**Kiểm tra:** block 1 và 3–4 là filemark. Theo spec, sau VOL1 có 1 FM, sau LTFS label có mấy FM? Vì sao `ltfs_seek_index` (`ltfs_internal.c:529`) coi "lùi 1 FM mà rơi vào block 3" nghĩa là partition chưa có index?

---

## Bước 3 · Giải phẫu một index (90 phút)

Đây là phần chính. Dùng [1_12_R-index-DP-gen2.xml](../experiments/2026-11-27-02/1_12_R-index-DP-gen2.xml).

**Làm:** chép file vào notes mục 3, rồi chú thích **từng thẻ** bằng comment `<!-- ... -->` ngay cạnh nó. Chia làm ba tầng:

| Tầng | Thẻ | Câu hỏi khi chú thích |
|---|---|---|
| Đầu index | `version`, `creator`, `volumeuuid`, `generationnumber`, `updatetime` | `volumeuuid` phải khớp với gì? (xem `ltfs_internal.c:436`) |
| Con trỏ | `location`, `previousgenerationlocation` | Mỗi cái trỏ tới block nào? Block đó có thật là một index không? |
| Cây thư mục | `directory`, `file`, `fileuid`, `contents`, `extentinfo`, `extent` | `highestfileuid` = 4 đếm những gì? |

### 3.1 Extent

Nhìn hai extent:

```xml
a.txt : partition b, startblock 7, byteoffset 0, bytecount 6
b.bin : partition b, startblock 8, byteoffset 0, bytecount 1572864
```

`b.bin` chiếm **3 block** (8, 9, 10) nhưng chỉ có **một** extent. Extent không phải "một block", mà là "một đoạn byte liên tục trên băng, bắt đầu từ block X".

**Ghi vào notes**, mục 3: giải thích từng trường `fileoffset`, `startblock`, `byteoffset`, `bytecount` bằng lời của bạn.

**Kiểm tra:** khi nào `byteoffset` khác 0? Khi nào một file có từ 2 extent trở lên? (Gợi ý: nghĩ tới việc ghi đè giữa file, hoặc ghi xen kẽ hai file cùng lúc.)

→ Bây giờ trả lời được **Q1** (file 3 GB, block 512 KB).

---

## Bước 4 · selfptr, backptr và generation (60 phút)

**Làm:** đặt ba index cạnh nhau và lập bảng:

| Block | `generationnumber` | `location` (selfptr) | `previousgenerationlocation` (backptr) |
|---|---|---|---|
| `1_5_R` (mkltfs) | | | |
| `1_12_R` (unmount, DP) | | | |
| `0_5_R` (unmount, IP) | | | |

**Bạn sẽ thấy** điều thú vị: index trên IP (`0_5_R`) có backptr trỏ sang **DP** (b, 12), không trỏ về index IP cũ. Và index đầu tiên `1_5_R` không có thẻ `previousgenerationlocation`.

**Đọc code** (đọc chậm, ghi chú từng `if`):

1. Lúc ghi: `src/libltfs/ltfs.c:2545–2548`.
   ```c
   if (vol->index->selfptr.partition == ltfs_dp_id(vol))
       memcpy(&vol->index->backptr, &vol->index->selfptr, ...);
   ```
   Nghĩa là: chỉ khi index **trước đó** nằm trên DP thì backptr mới được cập nhật.
2. Lúc ghi XML: `src/libltfs/xml_writer_libltfs.c:524`, `if (idx->backptr.block)`. Đây là lý do `1_5_R` không có thẻ backptr.
3. Lúc đọc: `src/libltfs/ltfs_internal.c:441–462`. Ba phép kiểm backptr. Phép đầu tiên từ chối mọi backptr không trỏ vào DP.

**Ghi vào notes**, mục 4: điền bảng trên và trả lời "Vì sao backptr chỉ được trỏ vào DP" (tiêu chí hoàn thành thứ 2). Gợi ý để lập luận:

- Index trên IP bị **ghi đè** mỗi lần cập nhật (nhớ dòng 46–50 trace bài 01). Một con trỏ vào IP sẽ trỏ tới thứ gì sau lần ghi tiếp theo?
- Từ index trên IP, LTFS dùng backptr để nhảy thẳng tới index mới nhất trên DP (xem `_ltfs_detect_final_rec_dp`, `ltfs.c:3973`, dòng 3999–4000). Còn chuỗi backptr DP → DP dùng để làm gì? (Gợi ý: rollback về một generation cũ, bài 09.)

**Kiểm tra:** `0_5_R` và `1_12_R` có cùng `generationnumber` = 2. Vậy khi mount, LTFS dựa vào đâu để biết hai bản này là "cùng một trạng thái"? (Xem `ltfs_internal.c:685–686`: so backptr của IP với selfptr của DP.)

---

## Bước 5 · Filemark trước index (40 phút)

**Làm:** đọc `src/libltfs/ltfs.c:2606–2624`. Thứ tự là `tape_write_filemark(..., 1, ...)` rồi mới `xml_schema_to_tape`. Sau đó đọc `ltfs_seek_index` ở `ltfs_internal.c:505–560`.

**Ghi vào notes**, Q2. Hai ý cần có:

- **Tìm index nhanh:** từ EOD, LTFS lùi 1 FM là tới ngay đầu index cuối. Nó không cần biết số block. Nếu không có FM phía trước thì sao?
- **Tách index khỏi dữ liệu:** filemark là ranh giới mà ổ băng tự nhận ra. Nhìn lại danh sách bước 1: block 11 là FM, rồi index ở 12, rồi FM ở 13. Nếu thiếu FM ở 11, làm sao biết `1_10_R` là dữ liệu của `b.bin` hay là phần đầu index?

**Kiểm tra:** FM **sau** index (block 13) có bắt buộc không? Code xử lý trường hợp thiếu nó ở đâu? (Tìm `LTFS_NO_TRAIL_FM` ở `xml_reader_libltfs.c:2006` và `ltfs_internal.c:432`.)

---

## Bước 6 · Version trong code (30 phút)

**Làm:**

```powershell
git grep -n "VERSION" src/libltfs/ltfs.h
```

Sau đó đọc `src/libltfs/xml_reader_libltfs.c:1532–1556`.

**Bạn sẽ thấy:** `MAKE_LTFS_VERSION(x,y,z) = 10000*x + 100*y + z`, và các macro `LTFS_INDEX_VERSION`, `LTFS_INDEX_VERSION_MIN`, `LTFS_INDEX_VERSION_MAX`.

**Ghi vào notes**, Q4: điền giá trị số của 3 macro trên (dạng `x.y.z` và dạng số nguyên). Rồi trả lời: nếu đọc một index `version="2.5.0"`, code sẽ:

- từ chối,
- đọc nhưng cảnh báo (cảnh báo nào trong 17095W / 17096W / 17234W? tra `messages/libltfs/root.txt`),
- hay đọc bình thường?

Khi băng đó được ghi tiếp, index mới sẽ mang version nào? Điều đó có nguy hiểm gì cho một phần mềm 2.5 đọc lại không?

**Kiểm tra:** `idx->version / 100 > LTFS_INDEX_VERSION / 100` so sánh cái gì? Thử với 2.5.0 (25000) và 2.4.0 (24000).

---

## Bước 7 · 2.4 và 2.5.1 khác gì (90 phút)

**Làm:** đọc spec 2.5.1, chỉ các mục có ghi "changed" hoặc "new in 2.5", cùng phụ lục lịch sử thay đổi. Với mỗi thay đổi, kiểm tra code bằng `git grep`.

Ví dụ một dòng đã kiểm sẵn:

```powershell
git grep -ni "incremental" src/
```

Kết quả: **0 dòng**. Code chưa cài incremental index.

**Ghi vào notes**, mục 5: bảng tối thiểu 4 dòng.

| Thay đổi trong 2.5 / 2.5.1 | Mục trong spec | Code đã cài? | Bằng chứng (lệnh grep / dòng code) |
|---|---|---|---|
| Incremental index | | Chưa | `git grep -ni incremental src/` → 0 kết quả |

Sau đó trả lời **Q3**. Hướng suy nghĩ:

- Với băng có 1 triệu file, mỗi lần sync phải ghi cả index đầy đủ lên DP. Index dài bao nhiêu MB? Mỗi lần sync tốn bao nhiêu băng?
- Incremental index chỉ ghi phần thay đổi. Vậy khi mount, muốn dựng lại cây thư mục thì phải đọc những gì, theo thứ tự nào? Xoá file được thể hiện ra sao?

---

## Bước 8 · Tự viết tay một index, rồi nộp (60 phút)

**Làm:** không nhìn file mẫu, viết một index hợp lệ cho băng mới format có thư mục `/photos` chứa 2 file `x.jpg` (100 byte) và `y.jpg` (1 MB). Tự chọn vị trí block cho dữ liệu và index, sao cho selfptr, backptr và extent khớp với một bố cục băng mà bạn vẽ kèm.

**Kiểm tra máy móc** (trong WSL, nếu có `xmllint`):

```powershell
wsl -d Rhel9Test -e xmllint --noout /mnt/d/gemiso/ltfs-deep-dive/notes/02-index-tay.xml
```

Lệnh này chỉ kiểm XML đúng cú pháp. Còn đúng spec hay không, hãy so lại với file mẫu và với các phép kiểm ở `ltfs_internal.c:436–462`.

**Tự kiểm trước khi nộp:**

- [ ] Mục 1: hai dải băng, mỗi block đều có nhãn.
- [ ] Mục 2: label đã chú thích, trả lời 3 câu ở bước 2.2.
- [ ] Mục 3: index chú thích từng thẻ, giải thích 4 trường của extent.
- [ ] Mục 4: bảng 3 index và lý do backptr chỉ trỏ vào DP.
- [ ] Mục 5: bảng 2.4 và 2.5.1, ít nhất 4 dòng, mỗi dòng có bằng chứng.
- [ ] Q1–Q4, mỗi câu có bằng chứng.
- [ ] File `notes/02-index-tay.xml` cùng hình vẽ bố cục băng.
- [ ] Mục "Còn chưa hiểu" không để trống.

**Nộp:** nhắn "chấm bài 02".

---

## Khi bị bí

| Bí ở đâu | Làm gì |
|---|---|
| Script không chạy | Xem `wsl -d Rhel9Test -e tail -30 /tmp/dump02/mount.log` |
| Không mở được spec | Tìm "LTFS Format Specification 2.4" trên trang SNIA. Nếu không tải được, báo mình. |
| Không hiểu một thẻ XML | Tìm tên thẻ trong `src/libltfs/xml_reader_libltfs.c` để xem code đọc nó vào trường nào của struct. |
| Bí quá 20–30 phút | Hỏi gợi ý, kèm điều bạn đã thử. |
