## ⚡ Cài đặt nhanh (khuyến nghị)

Chạy **một lần** file gộp sau khi đã import `schema.sql` + `seed_data.sql`:

```bat
c:\xampp\mysql\bin\mysql.exe -u root --default-character-set=utf8 feed_wms < database\migrations\00_TAT_CA_MIGRATIONS.sql
```

`00_TAT_CA_MIGRATIONS.sql` chứa **toàn bộ 14 migration (01 → 14)** theo đúng thứ tự, kèm tiêu đề từng phần để truy vết.
Các file `20261130_01 … _14.sql` **vẫn được giữ** cho mục đích tra cứu/lịch sử; khi đã chạy file gộp thì **không chạy lại** các file lẻ (tránh lỗi `Duplicate`).

Thứ tự cài đặt chuẩn: **schema.sql → seed_data.sql → 00_TAT_CA_MIGRATIONS.sql**.


## Danh sách migration (giữ để truy vết)



| # | Tệp | Nội dung | Trạng thái |
|---|---|---|---|
| 01 | `20261130_01_phancongkho.sql` | Bảng `PhanCongKho` (phân công QC–kho) | Đã chạy (bản sao + chính) |
| 02 | `20261130_02_ycxk_kho.sql` | `PhieuYeuCauXuatKho.maKho` | Đã chạy |
| 03 | `20261130_03_chungtu_khonhan.sql` | `maKhoNhan` cho chứng từ nhập | Đã chạy |
| 04 | `20261130_04_tonkho_cachly.sql` | `TonKho.soLuongCachLy` + CHECK | Đã chạy |
| 05 | `20261130_05_backfill_ycxk_kho.sql` | Backfill kho cho YCXK | Đã chạy |
| 06 | `20261130_06_backfill_ycxk_theo_loai_hang.sql` | Backfill theo nhóm hàng (bản sao) | Đã chạy bản sao |
| 07 | `20261130_07_giai_phong_giu_cho.sql` | Giải phóng 1.100 kg giữ chỗ (Q5) | Đã chạy (bản sao + chính) |
| 08 | `20261130_08_backfill_cach_ly.sql` | Đồng bộ `soLuongCachLy` từ HBT đang mở | Đã chạy (19 dòng/436 kg) |
| `20261130_09_phieuxuat_pheduyet.sql` | `PhieuXuatKho`: `maNhanVienDuyet`, `ngayDuyet`, mở CHECK cho “Chờ duyệt” | Đã chạy (bản sao + chính) |
| `20261130_10_backfill_phancong_qc.sql` | Phân công QC–kho theo bằng chứng kiểm định (6 dòng) | Đã chạy (bản sao + chính) |
| `20261130_11_backfill_khonhan_chungtu.sql` | Backfill `maKhoNhan` cho chứng từ nhập (PG 43→1, YCNK 57→5 còn NULL) | Đã chạy (bản sao + chính) |
| `20261130_12_doi_soat_dieu_chuyen_thieu_dich.sql` | Đối soát: bổ sung tồn đích PDC2611070002 + hạ tồn nguồn về sổ cái (0 lệch) | Đã chạy (bản sao + chính) |
| `20261130_13_tieuchi_5nhom.sql` | Mở CHECK tiêu chí QC cho Bao bì/BTP + 8 tiêu chí mới (G-02) | Đã chạy (bản sao + chính) |

Backup trước mỗi lần chạy trên CSDL chính: `database/backups/`.


# MIGRATIONS — FEEDWARE (Batch 3B/4 hạ tầng CSDL)

> **Trạng thái:** đã tạo script, chưa chạy trên CSDL chính cho tới khi được xác nhận. Luôn chạy trên **bản sao** trước.

## Thứ tự chạy

| # | File | Nội dung | Ảnh hưởng |
|---|---|---|---|
| 1 | `20261130_01_phancongkho.sql` | Bảng `PhanCongKho` (D-19/C-2) | Bảng mới, không đổi dữ liệu cũ |
| 2 | `20261130_02_ycxk_kho.sql` | `PhieuYeuCauXuatKho.maKho` + FK/index (D-20/C-5) | Cột NULL; code cũ bỏ qua |
| 3 | `20261130_03_chungtu_khonhan.sql` | `maKhoNhan` trên `PhieuGiaoNCC`, `PhieuYeuCauNhapKho` (D-22/C-3) | Cột NULL |
| 4 | `20261130_04_tonkho_cachly.sql` | `TonKho.soLuongCachLy` + CHECK (C-1/D-23) | Mặc định 0 |
| 5 | `20261130_05_backfill_ycxk_kho.sql` | Backfill kho YCXK theo bằng chứng; báo cáo giữ chỗ | Chỉ UPDATE khi xác định duy nhất; không đụng `DeXuatLoHang` |

## Quy trình an toàn

1. `mysqldump` CSDL đích (có `--routines --triggers`).
2. Tạo bản sao; chạy lần lượt 01 → 05 trên bản sao bằng `mysql -u root <ten_ban_sao> < file.sql`.
3. Kiểm tra: bảng/cột/FK/CHECK, số dòng, `YCXK_CHUA_XAC_DINH_KHO`.
4. Chỉ chạy trên CSDL chính khi chủ dự án xác nhận; chạy đúng thứ tự; ghi log.
5. **Không sửa** `schema.sql`, `seed_data.sql`, `cap-nhat-db-cu.sql` trong bước này.

## Lưu ý phạm vi

- Script **chưa** làm code tự động dùng cột/bảng mới. Đây là hạ tầng để triển khai code Batch 3B/4.
- `maKho` NULL = chưa xác định kho; code phải chặn duyệt/FEFO/xuất cho tới khi được xác nhận (C-5).
- `soLuongCachLy` mặc định 0; **không** dùng `soLuongDaGiu` trong công thức khả dụng (C-6).
- Dữ liệu giữ chỗ **không** được chuyển đổi ở bước này (G-1); chỉ đối soát.
