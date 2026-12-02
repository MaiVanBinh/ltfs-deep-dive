# 02 · Đặc tả LTFS — bài làm

> Đề: [lessons/02-ltfs-spec.md](../lessons/02-ltfs-spec.md) · Hướng dẫn: [lessons/02-huong-dan.md](../lessons/02-huong-dan.md) · Mẫu băng: [experiments/2026-11-27-02/](../experiments/2026-11-27-02/) · Bắt đầu: 2026-11-27

## 1. Bố cục băng mẫu

```
IP (0/a): [0 R][1 F][2 R][3 F][4 F][5 R][6 F][7 EOD]
DP (1/b): [0 R][1 F][2 R][3 F][4 F][5 R][6 F][7 R][8 R][9 R][10 R][11 F][12 R][13 F][14 EOD]
```

| Block | Là gì (lời của bạn) |
|---|---|
| 0 | |

## 2. Label

## 3. Index đã chú thích (`1_12_R`)

```xml
```

Bốn trường của extent:

- `fileoffset`:
- `startblock`:
- `byteoffset`:
- `bytecount`:

## 4. selfptr / backptr / generation

| Block | generation | selfptr | backptr |
|---|---|---|---|
| `1_5_R` | | | |
| `1_12_R` | | | |
| `0_5_R` | | | |

Vì sao backptr chỉ trỏ vào DP:

## 5. 2.4 và 2.5.1: khác gì, code đã cài chưa

| Thay đổi | Mục spec | Đã cài? | Bằng chứng |
|---|---|---|---|
| Incremental index | | Chưa | `git grep -ni incremental src/` → 0 kết quả |
| | | | |

## 6. Câu hỏi then chốt

### Q1. File 3 GB, blocksize 512 KB, được mô tả trong index ra sao?

### Q2. Vì sao phải có filemark ngay trước mỗi index?

### Q3. Incremental index giải quyết gì, đổi lại phức tạp chỗ nào?

### Q4. `LTFS_INDEX_VERSION` và version tối đa đọc được?

## 7. Còn chưa hiểu

-
