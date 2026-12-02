# 01 · Hướng dẫn từng bước

Đề bài: [01-tape-scsi-basics.md](01-tape-scsi-basics.md). Bài làm ghi vào [notes/01-tape-scsi.md](../notes/01-tape-scsi.md).

Làm lần lượt từ bước 1 đến bước 8. Mỗi bước có bốn phần:

- **Làm**: việc cụ thể, lệnh để chạy.
- **Bạn sẽ thấy**: kết quả mong đợi, để biết mình làm đúng.
- **Ghi vào notes**: viết gì, ở mục nào.
- **Kiểm tra**: câu tự hỏi. Trả lời được thì sang bước tiếp.

Tổng thời gian khoảng 6 giờ. Có thể chia thành 3 buổi, mỗi buổi 2 giờ: buổi 1 làm bước 1–3, buổi 2 làm bước 4–5, buổi 3 làm bước 6–8.

Các lệnh PowerShell dưới đây chạy trong thư mục `D:\gemiso\ltfs`.

---

## Bước 1 · Nạp mô hình băng từ vào đầu (45 phút)

Chưa cần mở code. Đọc kỹ phần này, vì mọi thứ phía sau đều dựa vào nó.

### 1.1 Băng là một dải dài, chỉ đi tới hoặc lui

Hãy hình dung một cuộn băng cassette dài khoảng 1 km. Đầu đọc đứng yên, còn băng chạy qua nó. Muốn tới đoạn giữa băng thì phải cuộn tới đó, mất hàng chục giây.

Khác với ổ đĩa, băng **không có "bảng chỗ trống"**. Ổ đĩa ghi vào sector nào cũng được. Băng thì ghi nối tiếp nhau, giống như viết vào một cuốn sổ không có tẩy.

### 1.2 Bốn khái niệm cơ bản

| Khái niệm | Hình dung | Trong thư mục băng giả ở bài 00 |
|---|---|---|
| **Block (record)** | Một "câu" dữ liệu, mỗi lần ghi tạo ra một block. Có số thứ tự 0, 1, 2… | File `*_R` |
| **Filemark (FM)** | Một "dấu gạch ngang" ngăn cách các nhóm block. Không chứa dữ liệu, nhưng vẫn chiếm một số thứ tự. | File `*_F` |
| **EOD (End of Data)** | Dấu "hết, phía sau là băng trắng". Ổ băng tự đặt EOD **ngay sau lần ghi cuối cùng**. | File `*_E` |
| **Partition** | Băng được chia thành hai vùng độc lập. Mỗi vùng có block 0 và EOD riêng. | Tiền tố `0_` và `1_` |

Quy tắc quan trọng nhất của bài này: **ổ băng luôn đặt EOD ngay sau thứ vừa ghi.** Hãy nhớ quy tắc này khi làm Q1.

### 1.3 Hai cách di chuyển đầu băng

- **LOCATE**: "đi tới partition P, block số N". Đi tới một địa chỉ tuyệt đối.
- **SPACE**: "đi tới (hoặc lui) N filemark", hoặc "đi tới N block", hoặc "đi tới EOD". Đi tương đối so với vị trí hiện tại.

Ngoài ra còn **READ POSITION**, dùng để hỏi ổ băng "đầu băng đang ở đâu?".

### 1.4 MAM

Mỗi cartridge LTO có một **con chip nhớ nhỏ** gắn trong vỏ nhựa, đọc qua sóng radio. Chip này lưu các "thuộc tính" (attribute) như barcode, tên ứng dụng, vị trí index cuối…

Đọc chip này nhanh, không cần cuộn băng. Chính đây là MAM, và ở bài 00 bạn đã thấy nó dưới dạng các file `attr_*`.

### 1.5 SCSI là gì ở đây

Máy tính "nói chuyện" với ổ băng bằng các **lệnh SCSI**. Mỗi lệnh là một gói vài byte gọi là CDB. **Byte đầu tiên của CDB là opcode**, cho biết đây là lệnh gì: `0x0A` là WRITE, `0x2B` là LOCATE…

- Bộ lệnh riêng cho băng gọi là **SSC** (SCSI Stream Commands).
- Bộ lệnh dùng chung cho mọi thiết bị gọi là **SPC** (SCSI Primary Commands), ví dụ INQUIRY ("bạn là thiết bị gì?").

Khi lệnh thất bại, ổ băng trả về **sense data**. Ba con số quan trọng nhất trong đó là:

- **sense key**: loại lỗi lớn, ví dụ 3 = lỗi trên băng.
- **ASC**: chi tiết lỗi.
- **ASCQ**: chi tiết hơn nữa.

**Ghi vào notes:** chưa cần ghi gì.

**Kiểm tra:** không nhìn lại, hãy nói to được 4 khái niệm ở mục 1.2 và sự khác nhau giữa LOCATE và SPACE.

---

## Bước 2 · Nối mô hình với thứ bạn đã thấy ở bài 00 (20 phút)

**Làm:** mở [diagrams/00-file-backend-decoder.html](../diagrams/00-file-backend-decoder.html) bằng trình duyệt, rồi bấm lần lượt các file của partition 1.

**Ghi vào notes**, mục "5. Còn chưa hiểu" (tạm thời): trả lời nháp 3 câu sau.

1. Nếu bây giờ ổ băng nhận lệnh "LOCATE tới (1, 7)" rồi ghi một block mới, thì EOD sẽ nằm ở block mấy? Các file `1_8_F` … `1_14_F` còn đọc được không?
2. Muốn đọc index ở `1_13_R` mà không biết số block của nó, bạn có thể đi tới EOD rồi lùi lại mấy filemark?
3. `attr_1_80c` nằm trên dải băng hay trên chip?

**Kiểm tra:** câu 1 chính là bản nháp của Q1, còn câu 2 là gợi ý cho Q2.

---

## Bước 3 · Làm quen danh sách opcode (30 phút)

**Làm:**

```powershell
git grep -n "= 0x" src/tape_drivers/ssc_op_codes.h
```

```powershell
git grep -n "= 0x" src/tape_drivers/spc_op_codes.h
```

**Bạn sẽ thấy:** 24 lệnh SSC (ví dụ `LOCATE16 = 0x92`, `SPACE16 = 0x91`, `WRITE_FILEMARKS6 = 0x10`) và 29 lệnh SPC (ví dụ `INQUIRY = 0x12`, `READ_ATTRIBUTE = 0x8C`).

**Ghi vào notes:** chưa cần ghi gì. Hãy đánh dấu nhẩm trong đầu những lệnh có tên liên quan tới khái niệm ở bước 1 (locate, space, filemark, position, attribute, read, write).

**Kiểm tra:**

- `READ_ATTRIBUTE` nằm trong bộ SSC hay SPC? Vì sao một lệnh liên quan tới băng lại nằm ở bộ dùng chung? (Gợi ý: chip nhớ không chỉ có trên băng.)
- Vì sao có cả `LOCATE10` lẫn `LOCATE16`? (Gợi ý: con số là độ dài CDB tính bằng byte. CDB dài hơn thì chứa được số block lớn hơn.)

---

## Bước 4 · Điền bảng lệnh SCSI (90 phút)

Đây là phần chính của bài. Bạn sẽ lần theo một chuỗi 4 mắt xích:

```
tape_ops.h (tên hàm trừu tượng)
  → sg_tape.c: bảng sg_handler (hàm nào cài đặt nó)
    → sg_tape.c: trong hàm đó, dòng cdb[0] = ...
      → ssc/spc_op_codes.h (giá trị opcode)
```

### 4.1 Làm mẫu một dòng: `locate`

1. Mở `src/libltfs/tape_ops.h`, nhảy tới dòng 483: `int (*locate)(void *device, struct tc_position dest, ...)`. Đọc comment ngay phía trên dòng đó.
2. Tìm xem backend sg cài hàm này bằng gì:
   ```powershell
   git grep -n "\.locate " src/tape_drivers/linux/sg/sg_tape.c
   ```
   Kết quả: `.locate = sg_locate`.
3. Tìm thân hàm:
   ```powershell
   git grep -n "^int sg_locate" src/tape_drivers/linux/sg/sg_tape.c
   ```
   Kết quả: dòng 2386. Mở file ở dòng đó và cuộn xuống tìm `cdb[0]`. Bạn sẽ thấy `cdb[0] = LOCATE16;` ở dòng 2428.
4. Tra giá trị: `LOCATE16 = 0x92` trong `ssc_op_codes.h`.

Kết quả là dòng 1 của bảng, đã điền sẵn trong notes.

### 4.2 Lối tắt: xem mọi opcode backend sg dùng

```powershell
git grep -n "cdb\[0\] *= " src/tape_drivers/linux/sg/sg_tape.c
```

Lệnh này in ra 33 dòng. Số dòng cho biết lệnh đó nằm trong hàm nào. Ví dụ `cdb[0] = REWIND` ở dòng 2341, và hàm bao quanh nó là `sg_rewind`, bắt đầu ở dòng 2316.

### 4.3 Danh sách nên điền (chọn ít nhất 12)

Đi theo thứ tự này, vì từ trên xuống là từ "di chuyển và đọc ghi" sang "quản lý":

| Hàm trong `tape_ops` | Dòng trong tape_ops.h |
|---|---|
| `read` | 394 |
| `write` | 432 |
| `writefm` | 451 |
| `rewind` | 464 |
| `space` | 514 |
| `readpos` | 560 |
| `load` / `unload` | 540 / 550 (coi chừng: hai hàm có thể dùng chung một opcode) |
| `erase` | 525 |
| `format` | 583 |
| `read_attribute` / `write_attribute` | 685 / 700 |
| `test_unit_ready` | 374 |
| `inquiry` | 355 |
| `modesense` / `logsense` | 623 / 607 |
| `prevent_medium_removal` / `allow_medium_removal` | 660 / 667 |
| `allow_overwrite` | 710 |

**Ghi vào notes:** điền vào mục 1. Ở cột "Dùng để làm gì", hãy viết **bằng lời của bạn** dựa vào comment trong tape_ops.h, đừng chép nguyên comment.

Thêm một cột tự đánh dấu: **[Di chuyển] / [Thay đổi băng] / [Chỉ đọc trạng thái]**. Có thể ghi gọn vào cuối cột mô tả.

**Kiểm tra:**

- `allow_overwrite` thuộc loại nào? Đọc comment ở dòng 702–710. Vì sao LTFS cần "xin phép" ghi đè?
- Có lệnh nào trong file op_codes mà bạn **không** tìm thấy trong sg_tape.c không? Ví dụ `READ_REVERSE`, `STRING_SEARCH`. Ghi vào ô "Lệnh nào không có hàm tương ứng".

---

## Bước 5 · Xem LTFS thật sự ra lệnh gì (45 phút)

Bảng ở bước 4 cho biết LTFS **có thể** dùng những lệnh nào. Bước này cho bạn thấy nó **thực sự** gửi những lệnh nào, theo thứ tự, khi mount, ghi một file rồi unmount.

**Làm:** chạy trong PowerShell.

```powershell
wsl -d Rhel9Test -e sh /mnt/d/gemiso/ltfs-deep-dive/scripts/trace01.sh
```

Script này làm 4 việc:

1. Format một băng giả mới.
2. Mount với `-o trace` để bật log debug.
3. Ghi file `hello.txt`.
4. Unmount, rồi lọc log để chỉ còn các lệnh gửi xuống backend.

**Bạn sẽ thấy:** khoảng 53 dòng, đánh số. Kết quả lần chạy mẫu ngày 2026-11-25:

```
 1  readattr: (0, 9)          ← đọc MAM
 4  locate: (0, 0)            ← về đầu partition 0
 6  read: ... position=(0, 0) ← đọc VOL1
...
19  locate: (0, 5)            ← tới index trên IP
20  read: ... (0, 5)
22  space back file marks: 1
23  space forward file marks: 1
...
33  locate: (1, 18446744073709551615)
34  write: 6 bytes (at position=(1, 7))   ← nội dung "hello\n"
...
46  locate: (0, 4)
49  write: 1570 bytes (at position=(0, 5))
```

Cuối output có bảng đếm theo loại: readattr 19, read 10, locate 6, …

**Ghi vào notes**, mục mới "3b. Nhật ký trace" (tự thêm vào): chọn khoảng 10 dòng thú vị và chú thích từng dòng. Bắt buộc phải có 4 dòng sau:

1. **Dòng 15–18, 24–32 (`readattr: (0, 5667)`, `(0, 2060)`…):** số thứ hai là ID thuộc tính MAM ở hệ thập phân. Đổi sang hex bằng lệnh dưới đây, rồi tra trong `src/libltfs/tape_ops.h` dòng 249–271.
   ```powershell
   '{0:X4}' -f 5667
   ```
2. **Dòng 33 (`locate: (1, 18446744073709551615)`):** con số kỳ lạ này là gì? Gợi ý: tìm `TAPE_BLOCK_MAX` trong `tape_ops.h:105` và đọc hàm `tape_seek_eod` ở `src/libltfs/tape.c:1047`.
3. **Dòng 22–23 (`space back` rồi `space forward` 1 filemark):** LTFS vừa đọc index xong. Vì sao nó lùi một FM rồi lại tiến một FM? Gợi ý: lệnh lùi nằm ở `src/libltfs/xml_reader.c:582` (đọc xem sau index có FM không), lệnh tiến nằm ở `src/libltfs/ltfs_internal.c:463–466` (trong `ltfs_read_index`). Đọc comment ở hai chỗ đó, rồi tự trả lời: sau hai lệnh này, đầu băng đứng **trước hay sau** FM kết thúc index?
4. **Dòng 46–50 (`locate: (0, 4)` rồi ghi FM và index ở (0, 5)):** so với trạng thái băng lúc mount, LTFS vừa ghi **đè** lên index cũ của IP. Vì sao điều này an toàn, khi mà ở Q1 bạn sẽ nói ghi vào giữa băng là nguy hiểm?

**Kiểm tra:** trong thứ tự lệnh, dữ liệu file (dòng 34) được ghi **trước hay sau** index trên DP (dòng 41)? Vì sao thứ tự này quan trọng nếu mất điện giữa chừng?

---

## Bước 6 · Tra sense key / ASC / ASCQ (30 phút)

**Làm:**

1. Đọc cách LTFS gộp ba con số thành một số duy nhất, ở `src/tape_drivers/linux/sg/sg_scsi_tape.c:67–80` (hàm `sg_sense2errno`). Hai dòng cần để ý:
   ```c
   sense_value += (uint32_t) sk << 16;
   sense_value += (uint32_t) asc << 8;
   ```
   Như vậy `0x031100` nghĩa là sense key `03`, ASC `11`, ASCQ `00`.
2. Mở bảng tra ở `src/tape_drivers/vendor_compat.c`, bắt đầu từ dòng 58. Bảng được chia nhóm theo comment `/* Sense Key N (...) */`.
3. Tra ba bộ trong notes, ví dụ:
   ```powershell
   git grep -n "0x080005" src/tape_drivers/vendor_compat.c
   ```

**Ghi vào notes:** mục 3. Với mỗi bộ, ghi ba thứ:

- ý nghĩa;
- tên nhóm sense key (ví dụ "Blank Check");
- tình huống thực tế nào trong LTFS có thể gặp nó. Ví dụ `0x080005` có liên quan gì tới EOD ở bước 1?

**Kiểm tra:** cho bộ `sense key 2, ASC 3A, ASCQ 00`. Không tra, bạn ghép được thành số `0x______` chưa? Sau đó tra để xem nó nghĩa là gì.

---

## Bước 7 · Trả lời 4 câu hỏi then chốt (60 phút)

Bây giờ bạn đã đủ dữ kiện. Mỗi câu viết 4–8 dòng và **phải dẫn ít nhất một bằng chứng**: một dòng code, một dòng trace ở bước 5, hoặc một file ở bài 00.

| Câu | Dựa vào |
|---|---|
| Q1. Ghi vào giữa băng làm mất gì? | Quy tắc EOD ở bước 1.2, nháp câu 1 ở bước 2, dòng 46–50 của trace |
| Q2. LOCATE và SPACE | Bước 1.3, dòng 19 và 22–23 của trace, hàm `tape_seek` (`tape.c:1000`) và `tape_spacefm` (`tape.c:1162`). Hãy tự hỏi: khi nào LTFS **biết** số block, khi nào chỉ biết "ở sau FM kế tiếp"? |
| Q3. MAM | Bước 1.4, dòng readattr/writeattr của trace, các file `attr_*` ở bài 00 |
| Q4. Vì sao cần hai partition | Đặt mình vào vị trí người thiết kế: nếu chỉ có một partition, index nằm ở đâu? Mỗi lần cập nhật index thì sao? Muốn mount nhanh thì phải đọc tới đâu? So với dòng 46–50 của trace. |

---

## Bước 8 · Viết cho người ngoài ngành, rồi nộp (30 phút)

**Làm:** viết mục 4 trong notes, 3–5 câu, không dùng các từ "block", "EOD", "partition", "index". Hãy tưởng tượng bạn đang giải thích cho kế toán của công ty vì sao xoá file trên băng không làm băng trống hơn.

Gợi ý hình ảnh: cuốn sổ không có tẩy, chỉ viết thêm ở cuối.

**Tự kiểm trước khi nộp:**

- [ ] Bảng có ít nhất 12 dòng, cột mô tả là lời của bạn.
- [ ] Có mục 3b với ít nhất 4 dòng trace được chú thích.
- [ ] 3 bộ sense đã tra, cộng thêm bộ `2/3A/00`.
- [ ] Q1–Q4, mỗi câu có ít nhất một bằng chứng.
- [ ] Mục 4 không dùng thuật ngữ.
- [ ] Mục 5 ghi những gì còn mơ hồ. Mục này không được để trống: chắc chắn sẽ còn thứ chưa rõ.

**Nộp:** nhắn "chấm bài 01". Mình sẽ đọc notes, hỏi lại từng câu, và chỉ ra chỗ nào lập luận chưa chặt.

---

## Khi bị bí

| Bí ở đâu | Làm gì |
|---|---|
| Không tìm thấy `cdb[0]` trong một hàm | Hàm đó có thể gọi sang một hàm khác. Tìm `cdb[0]` ở các dòng gần đó, hoặc tìm tên hàm con. |
| Trace không chạy | Xem `/tmp/trace01/mount.log` trong WSL: `wsl -d Rhel9Test -e tail -30 /tmp/trace01/mount.log` |
| Không hiểu một comment trong tape_ops.h | Ghi nguyên câu đó vào mục 5 và hỏi mình. |
| Bí quá 20–30 phút ở một câu | Hỏi gợi ý, kèm theo điều bạn đã thử. |
