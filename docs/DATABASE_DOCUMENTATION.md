# TÀI LIỆU CƠ SỞ DỮ LIỆU — FEEDWARE

Cập nhật: 30/11/2026 · MariaDB 10.4 · `database/schema.sql` (40 bảng) + 13 migration (thêm 2 bảng & một số cột) ⇒ **42 bảng**

## 1. Nhóm bảng

| Nhóm | Bảng |
|---|---|
| Danh mục | `HangHoa`, `NhaCungCap`, `DonHang`, `XuongSanXuat`, `KeHoachSanXuat`, `ChiTietKeHoachSanXuat`, `TieuChiKiemTra`, `Kho` |
| Cấu trúc kho | `KhuVuc`, `ViTriLuuTru`, `LuuKho` |
| Nhập / tiếp nhận | `PhieuGiaoNCC`, `ChiTietPhieuGiaoNCC`, `PhieuYeuCauNhapKho`, `ChiTietYeuCauNhapKho`, `PhieuTiepNhan`, `PhieuNhapKho`, `ChiTietPhieuNhapKho` |
| Chất lượng | `BienBanKiemDinhChatLuong`, `KetQuaKiemTra` |
| Tồn kho | `TonKho`, `LichSuBienDongTonKho`, `DeXuatLoHang` |
| Xuất kho | `PhieuYeuCauXuatKho`, `ChiTietYeuCauXuatKho`, `PhieuXuatKho`, `ChiTietPhieuXuatKho` |
| Điều chuyển | `PhieuDieuChuyen` |
| Kiểm kê | `BienBanKiemKe`, `KetQuaKiemKe`, `PhamViKiemKe`, `SnapshotTonKhoKiemKe`, `PhuongAnXuLy`, `PhieuDieuChinhTonKho` |
| Bất thường | `HangBatThuong` |
| Hệ thống | `TaiKhoan`, `NhanVien`, `PhanCongKho`, `ThongBao`, `BaoCao*` (báo cáo UC30) |

## 2. Bảng cốt lõi (trường chính)

**`Kho`** — `maKho` (PK, `^K[0-9]{6}$`), `tenKho`, `loaiKho` ∈ {Nguyên liệu, Thành phẩm, Phụ gia, Bao bì, Tổng hợp, Hàng lỗi}, `trangThai`.

**`KhuVuc`** — `maKhuVuc` (PK), `maKho` (FK), `tenKhuVuc`, `loaiKhuVuc` (gồm `Tiếp nhận tạm`), `trangThai`.

**`ViTriLuuTru`** — `maViTri` (PK), `maKhuVuc` (FK), `tenViTri`, `sucChuaToiDa`, `trangThai` (Đang hoạt động / Đang bảo trì / Đã khóa / Đã lấp đầy).

**`HangHoa`** — `maHangHoa` (PK), `tenHangHoa`, `loaiHangHoa` ∈ {Nguyên liệu, Thành phẩm, Bán thành phẩm, Bao bì, Phụ gia}, `donViTinhChuan`, `heSoQuyDoi`, `hanSuDungTieuChuanNgay`, `trangThai`.

**`LoHang`** — `maLoHang` (PK), `maHangHoa` (FK), `soLoNhaCungCap`, `ngaySanXuat`, `ngayHetHan`, `soLuongBanDau`, `trangThaiQC` (Chờ kiểm tra / Đã đạt chuẩn / Không đạt), `trangThaiVongDoi`.

**`TonKho`** — `maTonKho` (PK), `maLoHang` + `maViTri` (UNIQUE cùng nhau, FK), `soLuongTon`, `soLuongCachLy` (migration 04), `soLuongDaGiu` (bỏ dùng, luôn 0), `ngayCapNhatCuoi`. CHECK: `soLuongTon ≥ soLuongCachLy ≥ 0`.

**`LichSuBienDongTonKho`** — `maBienDong` (PK, `^BDTK[0-9]{12}$`), `maLoHang`, `maViTri`, `loaiGiaoDich`, `soLuongBienDong`, `soLuongTonTruoc`, `soLuongTonSau`, `maChungTuLienQuan`, `maNhanVienThucHien`, `thoiGianPhatSinh`, `ghiChu`. **Append-only** (2 trigger).

**`PhieuYeuCauXuatKho`** — `maYeuCauXuat` (PK), `loaiYeuCauXuat`, `maDonHang`, `maKeHoach`, **`maKho`** (migration 02), `maNhanVienLap`, `maNhanVienDuyet`, `ngayYeuCau`, `ngayDuyet`, `trangThai`, `lyDoXuat`, `lyDoTuChoi`.

**`PhieuXuatKho`** — `maPhieuXuat` (PK), `maYeuCauXuat` (FK), `maKho` (FK), `maNhanVienThuKho`, **`maNhanVienDuyet`, `ngayDuyet`** (migration 09), `ngayXuatKho`, `trangThai` ∈ {Chờ duyệt, Đang bốc hàng, Đã xuất kho, Đã hủy}, `ghiChu`.

**`PhieuDieuChuyen`** — `maPhieuDieuChuyen` (PK), `maLoHang`, `maViTriNguon`, `maViTriDich`, `soLuongDuKien`, `soLuongThucChuyen`, `maNhanVienYeuCau/ThucHien/Duyet`, các mốc `ngayYeuCau/ngayDuyet/ngayHoanTat`, `trangThai`, lý do.

**`HangBatThuong`** — `maHangBatThuong` (PK), `maLoHang`, `maViTri`, `loaiBatThuong`, `soLuong`, `maNhanVienPhatHien`, `trangThai` (Đang cách ly / Đang xử lý / Đã xử lý), `moTa`.

**`PhuongAnXuLy` / `PhieuDieuChinhTonKho`** — phương án (biện pháp, trạng thái duyệt) → thi hành sinh phiếu điều chỉnh + bút toán sổ cái.

**`PhanCongKho`** (migration 01) — `maPhanCong` (PK), `maNhanVien` + `maKho` (UNIQUE), `tuNgay`, `denNgay`, `trangThai` ∈ {Đang hiệu lực, Đã kết thúc}.

**`TaiKhoan`** — `maTaiKhoan` (PK, `^TK[0-9]{6}$`), `tenDangNhap` (UNIQUE), `matKhau` (password_hash), `trangThai` ∈ {Chờ kích hoạt, Đang hoạt động, Đã khóa}, `maNhanVien` (UNIQUE, FK).

**`NhanVien`** — `maNhanVien` (PK, `^NV[0-9]{6}$`), `hoTen`, `soDienThoai` (UNIQUE), `email` (UNIQUE, NULL khi trống), `chucVu`, `vaiTro` (5 giá trị), `trangThai`, `maKho` (bắt buộc với Quản lý kho/Nhân viên kho — CHECK `ck_NhanVien_5`).

**`TieuChiKiemTra`** — tiêu chí QC theo `loaiHangHoa` (xem G-02 trong `PROMPT_COMPLIANCE_AUDIT.md` về phạm vi nhóm hàng hỗ trợ).

## 3. Quan hệ chính

```mermaid
erDiagram
    Kho ||--o{ KhuVuc : chua
    KhuVuc ||--o{ ViTriLuuTru : chua
    ViTriLuuTru ||--o{ TonKho : luu
    HangHoa ||--o{ LoHang : co
    LoHang ||--o{ TonKho : ton
    TonKho ||--o{ LichSuBienDongTonKho : but_toan
    NhanVien ||--o{ TaiKhoan : so_huu
    NhanVien ||--o{ PhanCongKho : duoc_phan_cong
    Kho ||--o{ PhanCongKho : nhan
    PhieuYeuCauXuatKho ||--o{ PhieuXuatKho : sinh
    PhieuXuatKho ||--o{ ChiTietPhieuXuatKho : chi_tiet
    BienBanKiemKe ||--o{ KetQuaKiemKe : ket_qua
    PhuongAnXuLy ||--o{ PhieuDieuChinhTonKho : thi_hanh
```

## 4. Migration hiện có (`database/migrations/`)

| # | Nội dung | Trạng thái |
|---|---|---|
| 01 | Bảng `PhanCongKho` | Đã chạy |
| 02 | `PhieuYeuCauXuatKho.maKho` | Đã chạy |
| 03 | `maKhoNhan` cho chứng từ nhập | Đã chạy |
| 04 | `TonKho.soLuongCachLy` + CHECK | Đã chạy |
| 05–06 | Backfill kho cho YCXK | Đã chạy |
| 07 | Giải phóng giữ chỗ (`soLuongDaGiu` → 0) | Đã chạy |
| 08 | Backfill `soLuongCachLy` từ HBT đang mở (436 kg) | Đã chạy |
| 09 | `PhieuXuatKho`: người duyệt/ngày duyệt + trạng thái “Chờ duyệt” | Đã chạy |
| 10 | Backfill phân công QC–kho (6 dòng) | Đã chạy |
| 11 | Backfill `maKhoNhan` chứng từ (PG 43→1, YCNK 57→5) | Đã chạy |
| 12 | Đối soát điều chuyển thiếu tồn đích (0 lệch) | Đã chạy |

Quy tắc: mọi thay đổi CSDL phải là migration **additive**, chạy thử trên bản sao, có backup trước khi chạy trên `feed_wms`.

## 5. Bất biến dữ liệu đang được bảo đảm

- `TonKho.soLuongTon` = tổng bút toán sổ cái của cùng (lô, vị trí) — hiện **0 lệch**.
- `soLuongCachLy ≤ soLuongTon` (CHECK).
- Không tồn âm; không xuất/điều chuyển vượt tồn khả dụng.
- Mã chứng từ theo regex CHECK; email/SĐT nhân viên UNIQUE.
