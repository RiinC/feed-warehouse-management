-- =====================================================================
-- FEEDWARE V0.0 — FIRST STABLE RELEASE — FILE CÀI ĐẶT DUY NHẤT
-- SINH TỰ ĐỘNG bởi database/build_install.php — KHÔNG SỬA TAY.
-- Thứ tự: schema.sql -> seed_data.sql -> thong-bao.sql -> 17 migration.
-- Cách dùng: tạo CSDL trống (hoặc để file tự tạo) rồi import MỘT file này.
--   phpMyAdmin: chọn tab Nhập (Import) -> chọn file này -> Thực hiện.
--   Dòng lệnh : mysql -u root --default-character-set=utf8mb4 < FEEDWARE_V0.0_INSTALL.sql
-- CSDL đích: feed_wms (utf8mb4). KHÔNG import lại lên CSDL đang có dữ liệu.
-- =====================================================================
SET NAMES utf8mb4;

-- #####################################################################
-- # PHẦN: schema.sql
-- #####################################################################
-- =====================================================================
-- FeedWare - CẤU TRÚC CƠ SỞ DỮ LIỆU DUY NHẤT (schema.sql)
-- Chạy theo thứ tự: schema.sql -> seed_data.sql -> thong-bao.sql
-- File này đã bao gồm toàn bộ bảng/cột của mọi module (kể cả Module 3:
-- LuuKho + phê duyệt phiếu điều chuyển), nên không cần chạy file
-- migration riêng lẻ nào nữa.
-- =====================================================================
CREATE DATABASE IF NOT EXISTS `feed_wms` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `feed_wms`;
SET NAMES utf8mb4;

-- [06] Kho
CREATE TABLE IF NOT EXISTS `Kho` (
  `maKho` VARCHAR(7) NOT NULL,
  `tenKho` NVARCHAR(100) NOT NULL,
  `diaChi` NVARCHAR(200) NULL,
  `loaiKho` NVARCHAR(15) NOT NULL,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Đang hoạt động',
  `ngayTao` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`maKho`),
  CONSTRAINT `ck_Kho_1` CHECK (maKho REGEXP '^K(01|02|03|04|05|06)[0-9]{4}$'),
  CONSTRAINT `ck_Kho_2` CHECK (CHAR_LENGTH(TRIM(tenKho)) > 0),
  CONSTRAINT `ck_Kho_3` CHECK (loaiKho IN ('Nguyên liệu', 'Thành phẩm', 'Phụ gia', 'Bao bì', 'Tổng hợp', 'Hàng lỗi')),
  CONSTRAINT `ck_Kho_4` CHECK (trangThai IN ('Đang hoạt động', 'Đang bảo trì', 'Đã đóng cửa'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [02] NhanVien
CREATE TABLE IF NOT EXISTS `NhanVien` (
  `maNhanVien` VARCHAR(8) NOT NULL,
  `hoTen` NVARCHAR(60) NOT NULL,
  `soDienThoai` VARCHAR(15) NOT NULL,
  `email` VARCHAR(100) NULL,
  `chucVu` NVARCHAR(50) NOT NULL,
  `vaiTro` VARCHAR(20) NOT NULL,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Đang làm việc',
  `ngayTao` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `maKho` VARCHAR(7) NULL,
  PRIMARY KEY (`maNhanVien`),
  CONSTRAINT `uq_NhanVien_1` UNIQUE (`soDienThoai`),
  CONSTRAINT `uq_NhanVien_2` UNIQUE (`email`),
  CONSTRAINT `ck_NhanVien_1` CHECK (maNhanVien REGEXP '^NV[0-9]{6}$'),
  CONSTRAINT `ck_NhanVien_2` CHECK (CHAR_LENGTH(TRIM(hoTen)) > 0),
  CONSTRAINT `ck_NhanVien_3` CHECK (vaiTro IN ('Quản trị viên', 'Ban giám đốc', 'Quản lý kho', 'Nhân viên kho', 'Nhân viên QC')),
  CONSTRAINT `ck_NhanVien_4` CHECK (trangThai IN ('Đang làm việc', 'Đã nghỉ việc', 'Đang tạm nghỉ')),
  CONSTRAINT `ck_NhanVien_5` CHECK ((vaiTro IN ('Quản lý kho', 'Nhân viên kho') AND maKho IS NOT NULL) OR (vaiTro NOT IN ('Quản lý kho', 'Nhân viên kho') AND maKho IS NULL)),
  CONSTRAINT `fk_NhanVien_1` FOREIGN KEY (`maKho`) REFERENCES `Kho`(`maKho`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_NhanVien_vaiTro (vaiTro, trangThai)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [01] TaiKhoan
CREATE TABLE IF NOT EXISTS `TaiKhoan` (
  `maTaiKhoan` VARCHAR(8) NOT NULL,
  `tenDangNhap` VARCHAR(50) NOT NULL,
  `matKhau` VARCHAR(255) NOT NULL,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Đang hoạt động',
  `ngayTao` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `lanDangNhapCuoi` DATETIME NULL,
  `maNhanVien` VARCHAR(8) NOT NULL,
  PRIMARY KEY (`maTaiKhoan`),
  CONSTRAINT `uq_TaiKhoan_1` UNIQUE (`tenDangNhap`),
  CONSTRAINT `uq_TaiKhoan_2` UNIQUE (`maNhanVien`),
  CONSTRAINT `ck_TaiKhoan_1` CHECK (maTaiKhoan REGEXP '^TK[0-9]{6}$'),
  CONSTRAINT `ck_TaiKhoan_2` CHECK (CHAR_LENGTH(TRIM(tenDangNhap)) > 0),
  CONSTRAINT `ck_TaiKhoan_3` CHECK (trangThai IN ('Chờ kích hoạt', 'Đang hoạt động', 'Đã khóa')),
  CONSTRAINT `fk_TaiKhoan_1` FOREIGN KEY (`maNhanVien`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [03] NhaCungCap
CREATE TABLE IF NOT EXISTS `NhaCungCap` (
  `maNCC` VARCHAR(9) NOT NULL,
  `tenNCC` NVARCHAR(150) NOT NULL,
  `diaChi` NVARCHAR(200) NULL,
  `soDienThoai` VARCHAR(15) NOT NULL,
  `email` VARCHAR(100) NULL,
  `maSoThue` VARCHAR(14) NULL,
  `trangThai` NVARCHAR(18) NOT NULL DEFAULT 'Đang giao dịch',
  PRIMARY KEY (`maNCC`),
  CONSTRAINT `ck_NhaCungCap_1` CHECK (maNCC REGEXP '^NCC[0-9]{6}$'),
  CONSTRAINT `ck_NhaCungCap_2` CHECK (CHAR_LENGTH(TRIM(tenNCC)) > 0),
  CONSTRAINT `ck_NhaCungCap_3` CHECK (maSoThue IS NULL OR maSoThue REGEXP'^([0-9]{10}|[0-9]{10}-[0-9]{3})$'),
  CONSTRAINT `ck_NhaCungCap_4` CHECK (trangThai IN ('Đang giao dịch', 'Đã ngừng giao dịch'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [04] XuongSanXuat
CREATE TABLE IF NOT EXISTS `XuongSanXuat` (
  `maXuong` VARCHAR(9) NOT NULL,
  `tenXuong` NVARCHAR(80) NOT NULL,
  `diaDiem` NVARCHAR(150) NULL,
  `nguoiPhuTrach` NVARCHAR(60) NULL,
  `soDienThoai` VARCHAR(15) NULL,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Đang hoạt động',
  PRIMARY KEY (`maXuong`),
  CONSTRAINT `ck_XuongSanXuat_1` CHECK (maXuong REGEXP '^XSX[0-9]{6}$'),
  CONSTRAINT `ck_XuongSanXuat_2` CHECK (CHAR_LENGTH(TRIM(tenXuong)) > 0),
  CONSTRAINT `ck_XuongSanXuat_3` CHECK (trangThai IN ('Đang hoạt động', 'Đang tạm dừng'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [05] HangHoa
CREATE TABLE IF NOT EXISTS `HangHoa` (
  `maHangHoa` VARCHAR(10) NOT NULL,
  `tenHangHoa` NVARCHAR(120) NOT NULL,
  `loaiHangHoa` NVARCHAR(15) NOT NULL,
  `donViTinhChuan` VARCHAR(5) NOT NULL DEFAULT 'kg',
  `heSoQuyDoi` DOUBLE NOT NULL DEFAULT 1.00,
  `moTa` NVARCHAR(255) NULL,
  `dieuKienBaoQuan` NVARCHAR(150) NULL,
  `hanSuDungTieuChuanNgay` SMALLINT UNSIGNED NULL,
  `trangThai` NVARCHAR(16) NOT NULL DEFAULT 'Đang kinh doanh',
  PRIMARY KEY (`maHangHoa`),
  CONSTRAINT `ck_HangHoa_1` CHECK (maHangHoa REGEXP '^HH(01|02|03|04|05)[0-9]{6}$'),
  CONSTRAINT `ck_HangHoa_2` CHECK (CHAR_LENGTH(TRIM(tenHangHoa)) > 0),
  CONSTRAINT `ck_HangHoa_3` CHECK (loaiHangHoa IN ('Nguyên liệu', 'Thành phẩm', 'Bán thành phẩm', 'Bao bì', 'Phụ gia')),
  CONSTRAINT `ck_HangHoa_4` CHECK (donViTinhChuan IN ('kg', 'bao', 'thùng')),
  CONSTRAINT `ck_HangHoa_5` CHECK (heSoQuyDoi > 0),
  CONSTRAINT `ck_HangHoa_6` CHECK (hanSuDungTieuChuanNgay >= 0),
  CONSTRAINT `ck_HangHoa_7` CHECK (trangThai IN ('Đang kinh doanh', 'Đã ngừng sử dụng')),
  INDEX idx_HangHoa_loai (loaiHangHoa, trangThai)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [07] KhuVuc
CREATE TABLE IF NOT EXISTS `KhuVuc` (
  `maKhuVuc` VARCHAR(8) NOT NULL,
  `maKho` VARCHAR(7) NOT NULL,
  `tenKhuVuc` NVARCHAR(80) NOT NULL,
  `loaiKhuVuc` VARCHAR(20) NOT NULL DEFAULT 'Lưu trữ chính',
  `trangThai` NVARCHAR(18) NOT NULL DEFAULT 'Đang hoạt động',
  `moTa` NVARCHAR(200) NULL,
  PRIMARY KEY (`maKhuVuc`),
  CONSTRAINT `ck_KhuVuc_1` CHECK (maKhuVuc REGEXP '^KV(01|02|03|04|05)[0-9]{4}$'),
  CONSTRAINT `ck_KhuVuc_2` CHECK (CHAR_LENGTH(TRIM(tenKhuVuc)) > 0),
  CONSTRAINT `ck_KhuVuc_3` CHECK (loaiKhuVuc IN ('Lưu trữ chính', 'Tiếp nhận tạm', 'Cách ly', 'Đóng gói', 'Xuất hàng')),
  CONSTRAINT `ck_KhuVuc_4` CHECK (trangThai IN ('Đang hoạt động', 'Đã ngừng hoạt động')),
  CONSTRAINT `fk_KhuVuc_1` FOREIGN KEY (`maKho`) REFERENCES `Kho`(`maKho`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_KhuVuc_kho_loai (maKho, loaiKhuVuc)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [08] ViTriLuuTru
CREATE TABLE IF NOT EXISTS `ViTriLuuTru` (
  `maViTri` VARCHAR(14) NOT NULL,
  `tenViTri` NVARCHAR(60) NOT NULL,
  `maKhuVuc` VARCHAR(8) NOT NULL,
  `day` VARCHAR(2) NOT NULL,
  `ke` VARCHAR(2) NOT NULL,
  `tang` VARCHAR(2) NOT NULL,
  `o` VARCHAR(2) NOT NULL,
  `sucChuaToiDa` DOUBLE NOT NULL,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Đang để trống',
  PRIMARY KEY (`maViTri`),
  CONSTRAINT `uq_ViTriLuuTru_1` UNIQUE (`maKhuVuc`, `day`, `ke`, `tang`, `o`),
  CONSTRAINT `ck_ViTriLuuTru_1` CHECK (maViTri REGEXP '^VT[0-9]{12}$'),
  CONSTRAINT `ck_ViTriLuuTru_2` CHECK (CHAR_LENGTH(TRIM(tenViTri)) > 0),
  CONSTRAINT `ck_ViTriLuuTru_3` CHECK (day REGEXP '^[0-9]{2}$'),
  CONSTRAINT `ck_ViTriLuuTru_4` CHECK (ke REGEXP '^[0-9]{2}$'),
  CONSTRAINT `ck_ViTriLuuTru_5` CHECK ((ke = '00' AND tang = '00') OR (ke <> '00' AND tang IN ('01', '02'))),
  CONSTRAINT `ck_ViTriLuuTru_6` CHECK (o REGEXP '^[0-9]{2}$'),
  CONSTRAINT `ck_ViTriLuuTru_7` CHECK (sucChuaToiDa > 0),
  CONSTRAINT `ck_ViTriLuuTru_8` CHECK (trangThai IN ('Đang để trống', 'Đang chứa hàng', 'Đã lấp đầy', 'Đang bảo trì', 'Đã khóa')),
  CONSTRAINT `ck_ViTriLuuTru_9` CHECK ((ke = '00' AND tang = '00') OR (ke <> '00' AND tang IN ('01','02'))),
  CONSTRAINT `fk_ViTriLuuTru_1` FOREIGN KEY (`maKhuVuc`) REFERENCES `KhuVuc`(`maKhuVuc`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_ViTri_trangThai (trangThai)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [09] PhieuGiaoNCC
CREATE TABLE IF NOT EXISTS `PhieuGiaoNCC` (
  `maPhieuGiao` VARCHAR(12) NOT NULL,
  `maNCC` VARCHAR(9) NOT NULL,
  `soHoaDonNCC` VARCHAR(30) NULL,
  `ngayGiao` DATE NOT NULL,
  `nguoiGiao` NVARCHAR(60) NULL,
  `soBienSoXe` VARCHAR(15) NULL,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Chờ tiếp nhận',
  `ghiChu` NVARCHAR(255) NULL,
  `ngayTao` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`maPhieuGiao`),
  CONSTRAINT `ck_PhieuGiaoNCC_1` CHECK (maPhieuGiao REGEXP '^PG[0-9]{10}$'),
  CONSTRAINT `ck_PhieuGiaoNCC_2` CHECK (trangThai IN ('Chờ tiếp nhận', 'Đang tiếp nhận', 'Đã tiếp nhận', 'Đã từ chối', 'Đã hủy')),
  CONSTRAINT `fk_PhieuGiaoNCC_1` FOREIGN KEY (`maNCC`) REFERENCES `NhaCungCap`(`maNCC`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_PhieuGiao_ngay (ngayGiao, trangThai)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [10] ChiTietPhieuGiaoNCC
CREATE TABLE IF NOT EXISTS `ChiTietPhieuGiaoNCC` (
  `maChiTietPhieuGiao` BIGINT NOT NULL AUTO_INCREMENT,
  `maPhieuGiao` VARCHAR(12) NOT NULL,
  `maHangHoa` VARCHAR(10) NOT NULL,
  `soLoNCC` VARCHAR(50) NULL,
  `ngaySanXuatNCC` DATE NULL,
  `hanSuDungNCC` DATE NULL,
  `soLuongGiao` DOUBLE NOT NULL,
  `soLuongThucNhan` DOUBLE NULL,
  `donViTinh` VARCHAR(5) NOT NULL,
  `heSoQuyDoiApDung` DOUBLE NOT NULL DEFAULT 1.00,
  PRIMARY KEY (`maChiTietPhieuGiao`),
  CONSTRAINT `uq_ChiTietPhieuGiaoN_1` UNIQUE (`maPhieuGiao`, `maHangHoa`, `soLoNCC`),
  CONSTRAINT `ck_ChiTietPhieuGiaoN_1` CHECK (ngaySanXuatNCC IS NULL OR hanSuDungNCC IS NULL OR hanSuDungNCC >= ngaySanXuatNCC),
  CONSTRAINT `ck_ChiTietPhieuGiaoN_2` CHECK (soLuongGiao > 0),
  CONSTRAINT `ck_ChiTietPhieuGiaoN_3` CHECK (soLuongThucNhan IS NULL OR soLuongThucNhan >= 0),
  CONSTRAINT `ck_ChiTietPhieuGiaoN_4` CHECK (donViTinh IN ('kg','bao','thùng')),
  CONSTRAINT `ck_ChiTietPhieuGiaoN_5` CHECK (heSoQuyDoiApDung > 0),
  CONSTRAINT `fk_ChiTietPhieuGiaoN_1` FOREIGN KEY (`maPhieuGiao`) REFERENCES `PhieuGiaoNCC`(`maPhieuGiao`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_ChiTietPhieuGiaoN_2` FOREIGN KEY (`maHangHoa`) REFERENCES `HangHoa`(`maHangHoa`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [11] PhieuTiepNhan
CREATE TABLE IF NOT EXISTS `PhieuTiepNhan` (
  `maPhieuTiepNhan` VARCHAR(13) NOT NULL,
  `maPhieuGiao` VARCHAR(12) NULL,
  `maXuong` VARCHAR(9) NULL,
  `maViTriTam` VARCHAR(14) NOT NULL,
  `maNhanVienTiepNhan` VARCHAR(8) NOT NULL,
  `ngayTiepNhan` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `trangThai` NVARCHAR(20) NOT NULL DEFAULT 'Chờ kiểm định',
  `ghiChu` NVARCHAR(255) NULL,
  PRIMARY KEY (`maPhieuTiepNhan`),
  CONSTRAINT `ck_PhieuTiepNhan_1` CHECK (maPhieuTiepNhan REGEXP '^PTN[0-9]{10}$'),
  CONSTRAINT `ck_PhieuTiepNhan_2` CHECK (trangThai IN ('Chờ kiểm định', 'Đang kiểm định', 'Đã kiểm định', 'Đã từ chối tiếp nhận', 'Đã hủy')),
  CONSTRAINT `ck_PhieuTiepNhan_3` CHECK ((maPhieuGiao IS NOT NULL AND maXuong IS NULL) OR (maPhieuGiao IS NULL AND maXuong IS NOT NULL)),
  CONSTRAINT `fk_PhieuTiepNhan_1` FOREIGN KEY (`maPhieuGiao`) REFERENCES `PhieuGiaoNCC`(`maPhieuGiao`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuTiepNhan_2` FOREIGN KEY (`maXuong`) REFERENCES `XuongSanXuat`(`maXuong`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuTiepNhan_3` FOREIGN KEY (`maViTriTam`) REFERENCES `ViTriLuuTru`(`maViTri`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuTiepNhan_4` FOREIGN KEY (`maNhanVienTiepNhan`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_PTN_trangThai (trangThai, ngayTiepNhan)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [12] LoHang
CREATE TABLE IF NOT EXISTS `LoHang` (
  `maLoHang` VARCHAR(12) NOT NULL,
  `maHangHoa` VARCHAR(10) NOT NULL,
  `maPhieuTiepNhan` VARCHAR(13) NULL,
  `soLoNhaCungCap` VARCHAR(50) NULL,
  `ngaySanXuat` DATE NOT NULL,
  `ngayHetHan` DATE NOT NULL,
  `soLuongBanDau` DOUBLE NOT NULL,
  `trangThaiQC` NVARCHAR(21) NOT NULL DEFAULT 'Chờ kiểm tra',
  `trangThaiVongDoi` NVARCHAR(15) NOT NULL DEFAULT 'Đã tạo',
  `ngayTao` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`maLoHang`),
  CONSTRAINT `ck_LoHang_1` CHECK (maLoHang REGEXP '^LO[0-9]{10}$'),
  CONSTRAINT `ck_LoHang_2` CHECK (ngayHetHan >= ngaySanXuat),
  CONSTRAINT `ck_LoHang_3` CHECK (soLuongBanDau > 0),
  CONSTRAINT `ck_LoHang_4` CHECK (trangThaiQC IN ('Chờ kiểm tra', 'Đã đạt chuẩn', 'Đã kiểm tra không đạt', 'Chờ tái kiểm', 'Chờ kiểm định', 'Đạt', 'Không đạt')),
  CONSTRAINT `ck_LoHang_5` CHECK (trangThaiVongDoi IN ('Đã tạo', 'Mới tạo', 'Đang lưu kho', 'Sắp hết hạn', 'Hết hạn', 'Đang cách ly', 'Đã xuất hết', 'Đã thanh lý', 'Đã tiêu hủy')),
  CONSTRAINT `fk_LoHang_1` FOREIGN KEY (`maHangHoa`) REFERENCES `HangHoa`(`maHangHoa`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_LoHang_2` FOREIGN KEY (`maPhieuTiepNhan`) REFERENCES `PhieuTiepNhan`(`maPhieuTiepNhan`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_LoHang_FEFO (maHangHoa, trangThaiQC, ngayHetHan),
  INDEX idx_LoHang_hetHan (ngayHetHan, trangThaiVongDoi)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [13] TieuChiKiemTra
CREATE TABLE IF NOT EXISTS `TieuChiKiemTra` (
  `maTieuChi` VARCHAR(8) NOT NULL,
  `tenTieuChi` NVARCHAR(100) NOT NULL,
  `loaiHangHoa` NVARCHAR(15) NOT NULL DEFAULT 'Chung',
  `donViDo` VARCHAR(20) NOT NULL,
  `giaTriToiThieu` DOUBLE NULL,
  `giaTriToiDa` DOUBLE NULL,
  `phuongPhapKiemTra` NVARCHAR(120) NULL,
  PRIMARY KEY (`maTieuChi`),
  CONSTRAINT `ck_TieuChiKiemTra_1` CHECK (maTieuChi REGEXP '^TC[0-9]{6}$'),
  CONSTRAINT `ck_TieuChiKiemTra_2` CHECK (CHAR_LENGTH(TRIM(tenTieuChi)) > 0),
  CONSTRAINT `ck_TieuChiKiemTra_3` CHECK (loaiHangHoa IN ('Nguyên liệu','Thành phẩm','Phụ gia','Chung')),
  CONSTRAINT `ck_TieuChiKiemTra_4` CHECK (CHAR_LENGTH(TRIM(donViDo)) > 0),
  CONSTRAINT `ck_TieuChiKiemTra_5` CHECK (giaTriToiThieu IS NULL OR giaTriToiDa IS NULL OR giaTriToiThieu <= giaTriToiDa)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [14] BienBanKiemDinhChatLuong
CREATE TABLE IF NOT EXISTS `BienBanKiemDinhChatLuong` (
  `maBienBan` VARCHAR(16) NOT NULL,
  `maLoHang` VARCHAR(12) NOT NULL,
  `maNhanVienQC` VARCHAR(8) NOT NULL,
  `ngayKiemDinh` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `ketLuan` VARCHAR(15) NOT NULL,
  `lyDoKhongDat` NVARCHAR(255) NULL,
  `maNhanVienDuyet` VARCHAR(8) NULL,
  `ngayXacNhan` DATETIME NULL,
  `trangThai` NVARCHAR(19) NOT NULL DEFAULT 'Chờ duyệt',
  `lyDoTuChoiDuyet` TEXT NULL,
  `ghiChu` NVARCHAR(255) NULL,
  PRIMARY KEY (`maBienBan`),
  CONSTRAINT `ck_BienBanKiemDinhCh_1` CHECK (maBienBan REGEXP '^BBKDCL[0-9]{10}$'),
  CONSTRAINT `ck_BienBanKiemDinhCh_2` CHECK (ketLuan IN ('Đạt', 'Không đạt')),
  CONSTRAINT `ck_BienBanKiemDinhCh_3` CHECK (trangThai IN ('Chờ duyệt', 'Đã duyệt', 'Đã từ chối', 'Đã yêu cầu kiểm lại')),
  CONSTRAINT `ck_BienBanKiemDinhCh_4` CHECK (ketLuan <> 'Không đạt' OR (lyDoKhongDat IS NOT NULL AND CHAR_LENGTH(TRIM(lyDoKhongDat)) > 0)),
  CONSTRAINT `ck_BienBanKiemDinhCh_5` CHECK (ngayXacNhan IS NULL OR ngayXacNhan >= ngayKiemDinh),
  CONSTRAINT `ck_BienBanKiemDinhCh_6` CHECK (trangThai = 'Chờ duyệt' OR (maNhanVienDuyet IS NOT NULL AND ngayXacNhan IS NOT NULL)),
  CONSTRAINT `ck_BienBanKiemDinhCh_7` CHECK (trangThai <> 'Đã từ chối' OR (lyDoTuChoiDuyet IS NOT NULL AND CHAR_LENGTH(TRIM(lyDoTuChoiDuyet)) > 0)),
  CONSTRAINT `fk_BienBanKiemDinhCh_1` FOREIGN KEY (`maLoHang`) REFERENCES `LoHang`(`maLoHang`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_BienBanKiemDinhCh_2` FOREIGN KEY (`maNhanVienQC`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_BienBanKiemDinhCh_3` FOREIGN KEY (`maNhanVienDuyet`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_BBKDCL_trangThai (trangThai, ngayKiemDinh)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [15] KetQuaKiemTra
CREATE TABLE IF NOT EXISTS `KetQuaKiemTra` (
  `maKetQuaKiemTra` BIGINT NOT NULL AUTO_INCREMENT,
  `maBienBan` VARCHAR(16) NOT NULL,
  `maTieuChi` VARCHAR(8) NOT NULL,
  `giaTriDoDuoc` DOUBLE NULL,
  `giaTriDinhTinh` NVARCHAR(150) NULL,
  `danhGia` VARCHAR(15) NOT NULL,
  `ghiChu` NVARCHAR(255) NULL,
  PRIMARY KEY (`maKetQuaKiemTra`),
  CONSTRAINT `uq_KetQuaKiemTra_1` UNIQUE (`maBienBan`, `maTieuChi`),
  CONSTRAINT `ck_KetQuaKiemTra_1` CHECK (danhGia IN ('Đạt', 'Không đạt')),
  CONSTRAINT `ck_KetQuaKiemTra_2` CHECK (giaTriDoDuoc IS NOT NULL OR (giaTriDinhTinh IS NOT NULL AND CHAR_LENGTH(TRIM(giaTriDinhTinh)) > 0)),
  CONSTRAINT `ck_KetQuaKiemTra_3` CHECK (danhGia <> 'Không đạt' OR (ghiChu IS NOT NULL AND CHAR_LENGTH(TRIM(ghiChu)) > 0)),
  CONSTRAINT `fk_KetQuaKiemTra_1` FOREIGN KEY (`maBienBan`) REFERENCES `BienBanKiemDinhChatLuong`(`maBienBan`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_KetQuaKiemTra_2` FOREIGN KEY (`maTieuChi`) REFERENCES `TieuChiKiemTra`(`maTieuChi`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [16] PhieuYeuCauNhapKho
CREATE TABLE IF NOT EXISTS `PhieuYeuCauNhapKho` (
  `maYeuCauNhap` VARCHAR(14) NOT NULL,
  `nguonNhap` VARCHAR(20) NOT NULL,
  `maPhieuGiao` VARCHAR(12) NULL,
  `maXuong` VARCHAR(9) NULL,
  `maNhanVienLap` VARCHAR(8) NOT NULL,
  `ngayYeuCau` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Chờ xử lý',
  `lyDoNhap` NVARCHAR(200) NULL,
  PRIMARY KEY (`maYeuCauNhap`),
  CONSTRAINT `ck_PhieuYeuCauNhapKh_1` CHECK (maYeuCauNhap REGEXP '^YCNK[0-9]{10}$'),
  CONSTRAINT `ck_PhieuYeuCauNhapKh_2` CHECK (nguonNhap IN ('Nhà cung cấp', 'Xưởng sản xuất')),
  CONSTRAINT `ck_PhieuYeuCauNhapKh_3` CHECK (trangThai IN ('Chờ xử lý', 'Đang nhập kho', 'Đã hoàn tất', 'Đã hủy')),
  CONSTRAINT `ck_PhieuYeuCauNhapKh_4` CHECK ((nguonNhap = 'Nhà cung cấp' AND maPhieuGiao IS NOT NULL AND maXuong IS NULL) OR (nguonNhap = 'Xưởng sản xuất' AND maPhieuGiao IS NULL AND maXuong IS NOT NULL)),
  CONSTRAINT `fk_PhieuYeuCauNhapKh_1` FOREIGN KEY (`maPhieuGiao`) REFERENCES `PhieuGiaoNCC`(`maPhieuGiao`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuYeuCauNhapKh_2` FOREIGN KEY (`maXuong`) REFERENCES `XuongSanXuat`(`maXuong`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuYeuCauNhapKh_3` FOREIGN KEY (`maNhanVienLap`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_PYCNK_trangThai (trangThai, ngayYeuCau)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [17] ChiTietYeuCauNhapKho
CREATE TABLE IF NOT EXISTS `ChiTietYeuCauNhapKho` (
  `maChiTietYeuCauNhap` BIGINT NOT NULL AUTO_INCREMENT,
  `maYeuCauNhap` VARCHAR(14) NOT NULL,
  `maHangHoa` VARCHAR(10) NOT NULL,
  `soLuongYeuCau` DOUBLE NOT NULL,
  `donViTinh` VARCHAR(5) NOT NULL,
  `ghiChu` NVARCHAR(255) NULL,
  PRIMARY KEY (`maChiTietYeuCauNhap`),
  CONSTRAINT `uq_ChiTietYeuCauNhap_1` UNIQUE (`maYeuCauNhap`, `maHangHoa`),
  CONSTRAINT `ck_ChiTietYeuCauNhap_1` CHECK (soLuongYeuCau > 0),
  CONSTRAINT `ck_ChiTietYeuCauNhap_2` CHECK (donViTinh IN ('kg','bao','thùng')),
  CONSTRAINT `fk_ChiTietYeuCauNhap_1` FOREIGN KEY (`maYeuCauNhap`) REFERENCES `PhieuYeuCauNhapKho`(`maYeuCauNhap`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_ChiTietYeuCauNhap_2` FOREIGN KEY (`maHangHoa`) REFERENCES `HangHoa`(`maHangHoa`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [18] PhieuNhapKho
CREATE TABLE IF NOT EXISTS `PhieuNhapKho` (
  `maPhieuNhapKho` VARCHAR(13) NOT NULL,
  `maYeuCauNhap` VARCHAR(14) NOT NULL,
  `maKho` VARCHAR(7) NOT NULL,
  `maNhanVienThuKho` VARCHAR(8) NOT NULL,
  `ngayNhapKho` DATETIME NULL,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Đang xếp kệ',
  `ghiChu` NVARCHAR(255) NULL,
  PRIMARY KEY (`maPhieuNhapKho`),
  CONSTRAINT `ck_PhieuNhapKho_1` CHECK (maPhieuNhapKho REGEXP '^PNK[0-9]{10}$'),
  CONSTRAINT `ck_PhieuNhapKho_2` CHECK (trangThai IN ('Đang xếp kệ', 'Đã nhập kho', 'Đã hủy')),
  CONSTRAINT `ck_PhieuNhapKho_3` CHECK ((trangThai = 'Đã nhập kho' AND ngayNhapKho IS NOT NULL) OR (trangThai IN ('Đang xếp kệ', 'Đang xếp kệ', 'Đã hủy', 'Đã hủy') AND ngayNhapKho IS NULL)),
  CONSTRAINT `fk_PhieuNhapKho_1` FOREIGN KEY (`maYeuCauNhap`) REFERENCES `PhieuYeuCauNhapKho`(`maYeuCauNhap`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuNhapKho_2` FOREIGN KEY (`maKho`) REFERENCES `Kho`(`maKho`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuNhapKho_3` FOREIGN KEY (`maNhanVienThuKho`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_PNK_ngay (ngayNhapKho, trangThai)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [19] ChiTietPhieuNhapKho
CREATE TABLE IF NOT EXISTS `ChiTietPhieuNhapKho` (
  `maChiTietPhieuNhap` BIGINT NOT NULL AUTO_INCREMENT,
  `maPhieuNhapKho` VARCHAR(13) NOT NULL,
  `maLoHang` VARCHAR(12) NOT NULL,
  `maViTri` VARCHAR(14) NOT NULL,
  `soLuongNhap` DOUBLE NOT NULL,
  `donViTinh` VARCHAR(5) NOT NULL,
  `heSoQuyDoiApDung` DOUBLE NOT NULL DEFAULT 1.00,
  `soLuongChuanKg` DOUBLE GENERATED ALWAYS AS (soLuongNhap * heSoQuyDoiApDung) STORED,
  PRIMARY KEY (`maChiTietPhieuNhap`),
  CONSTRAINT `uq_ChiTietPhieuNhapK_1` UNIQUE (`maPhieuNhapKho`, `maLoHang`, `maViTri`),
  CONSTRAINT `ck_ChiTietPhieuNhapK_1` CHECK (soLuongNhap > 0),
  CONSTRAINT `ck_ChiTietPhieuNhapK_2` CHECK (donViTinh IN ('kg','bao','thùng')),
  CONSTRAINT `ck_ChiTietPhieuNhapK_3` CHECK (heSoQuyDoiApDung > 0),
  CONSTRAINT `ck_ChiTietPhieuNhapK_4` CHECK (donViTinh <> 'kg' OR heSoQuyDoiApDung = 1),
  CONSTRAINT `fk_ChiTietPhieuNhapK_1` FOREIGN KEY (`maPhieuNhapKho`) REFERENCES `PhieuNhapKho`(`maPhieuNhapKho`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_ChiTietPhieuNhapK_2` FOREIGN KEY (`maLoHang`) REFERENCES `LoHang`(`maLoHang`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_ChiTietPhieuNhapK_3` FOREIGN KEY (`maViTri`) REFERENCES `ViTriLuuTru`(`maViTri`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [20] TonKho
CREATE TABLE IF NOT EXISTS `TonKho` (
  `maTonKho` BIGINT NOT NULL AUTO_INCREMENT,
  `maLoHang` VARCHAR(12) NOT NULL,
  `maViTri` VARCHAR(14) NOT NULL,
  `soLuongTon` DOUBLE NOT NULL DEFAULT 0,
  `soLuongDaGiu` DOUBLE NOT NULL DEFAULT 0.00,
  `ngayCapNhatCuoi` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`maTonKho`),
  CONSTRAINT `uq_TonKho_1` UNIQUE (`maLoHang`, `maViTri`),
  CONSTRAINT `ck_TonKho_1` CHECK (soLuongTon >= 0),
  CONSTRAINT `ck_TonKho_2` CHECK (soLuongDaGiu >= 0),
  CONSTRAINT `ck_TonKho_3` CHECK (soLuongDaGiu <= soLuongTon),
  CONSTRAINT `fk_TonKho_1` FOREIGN KEY (`maLoHang`) REFERENCES `LoHang`(`maLoHang`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_TonKho_2` FOREIGN KEY (`maViTri`) REFERENCES `ViTriLuuTru`(`maViTri`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_TonKho_vitri (maViTri, soLuongTon)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [20b] LuuKho — sổ phân bổ lô hàng vào vị trí lưu trữ (Module 3 - UC16).
-- Ghi nhận việc gán lô vào vị trí mà KHÔNG thay đổi tổng tồn kho (TonKho).
-- Mỗi dòng LuuKho là một lần phân bổ, dùng làm lịch sử lưu trữ.
CREATE TABLE IF NOT EXISTS `LuuKho` (
  `maLuuKho` BIGINT NOT NULL AUTO_INCREMENT,
  `maLoHang` VARCHAR(12) NOT NULL,
  `maViTri` VARCHAR(14) NOT NULL,
  `maPhieuNhapKho` VARCHAR(13) NULL,
  `soLuongPhanBo` DOUBLE NOT NULL,
  `maNhanVienThucHien` VARCHAR(8) NOT NULL,
  `thoiDiemPhanBo` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `ghiChu` NVARCHAR(255) NULL,
  PRIMARY KEY (`maLuuKho`),
  CONSTRAINT `ck_LuuKho_1` CHECK (soLuongPhanBo > 0),
  CONSTRAINT `fk_LuuKho_1` FOREIGN KEY (`maLoHang`) REFERENCES `LoHang`(`maLoHang`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_LuuKho_2` FOREIGN KEY (`maViTri`) REFERENCES `ViTriLuuTru`(`maViTri`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_LuuKho_3` FOREIGN KEY (`maPhieuNhapKho`) REFERENCES `PhieuNhapKho`(`maPhieuNhapKho`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_LuuKho_4` FOREIGN KEY (`maNhanVienThucHien`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX `idx_LuuKho_lo_tg` (`maLoHang`, `thoiDiemPhanBo`),
  INDEX `idx_LuuKho_vitri` (`maViTri`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [21] LichSuBienDongTonKho
CREATE TABLE IF NOT EXISTS `LichSuBienDongTonKho` (
  `maBienDong` VARCHAR(16) NOT NULL,
  `maLoHang` VARCHAR(12) NOT NULL,
  `maViTri` VARCHAR(14) NOT NULL,
  `loaiGiaoDich` NVARCHAR(20) NOT NULL,
  `soLuongBienDong` DOUBLE NOT NULL,
  `soLuongTonTruoc` DOUBLE NOT NULL,
  `soLuongTonSau` DOUBLE NOT NULL,
  `maChungTuLienQuan` VARCHAR(20) NOT NULL,
  `maNhanVienThucHien` VARCHAR(8) NOT NULL,
  `thoiGianPhatSinh` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `ghiChu` NVARCHAR(255) NULL,
  PRIMARY KEY (`maBienDong`),
  CONSTRAINT `ck_LichSuBienDongTon_1` CHECK (maBienDong REGEXP '^BDTK[0-9]{12}$'),
  CONSTRAINT `ck_LichSuBienDongTon_2` CHECK (loaiGiaoDich IN ('Nhập kho','Xuất kho','Điều chuyển đến','Điều chuyển đi','Điều chỉnh tăng','Điều chỉnh giảm','Hao hụt','NhapKho','XuatKho','DieuChuyenDen','DieuChuyenDi','DieuChinhTang','DieuChinhGiam','HaoHut')),
  CONSTRAINT `ck_LichSuBienDongTon_3` CHECK (soLuongBienDong <> 0),
  CONSTRAINT `ck_LichSuBienDongTon_4` CHECK (soLuongTonTruoc >= 0),
  CONSTRAINT `ck_LichSuBienDongTon_5` CHECK (soLuongTonSau >= 0),
  CONSTRAINT `ck_LichSuBienDongTon_6` CHECK (CHAR_LENGTH(TRIM(maChungTuLienQuan)) > 0),
  CONSTRAINT `ck_LichSuBienDongTon_7` CHECK ((loaiGiaoDich IN ('Nhập kho','Điều chuyển đến','Điều chỉnh tăng','NhapKho','DieuChuyenDen','DieuChinhTang') AND soLuongBienDong > 0) OR (loaiGiaoDich IN ('Xuất kho','Điều chuyển đi','Điều chỉnh giảm','Hao hụt','XuatKho','DieuChuyenDi','DieuChinhGiam','HaoHut') AND soLuongBienDong < 0)),
  CONSTRAINT `ck_LichSuBienDongTon_8` CHECK (ABS(soLuongTonSau - (soLuongTonTruoc + soLuongBienDong)) <= 0.000001),
  CONSTRAINT `fk_LichSuBienDongTon_1` FOREIGN KEY (`maLoHang`) REFERENCES `LoHang`(`maLoHang`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_LichSuBienDongTon_2` FOREIGN KEY (`maViTri`) REFERENCES `ViTriLuuTru`(`maViTri`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_LichSuBienDongTon_3` FOREIGN KEY (`maNhanVienThucHien`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_LSBD_lo_tg    (maLoHang, thoiGianPhatSinh),
  INDEX idx_LSBD_vitri_tg (maViTri, thoiGianPhatSinh),
  INDEX idx_LSBD_tg_loai  (thoiGianPhatSinh, loaiGiaoDich),
  INDEX idx_LSBD_chungTu  (maChungTuLienQuan)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [22] PhieuDieuChuyen
CREATE TABLE IF NOT EXISTS `PhieuDieuChuyen` (
  `maPhieuDieuChuyen` VARCHAR(13) NOT NULL,
  `maLoHang` VARCHAR(12) NOT NULL,
  `maViTriNguon` VARCHAR(14) NOT NULL,
  `maViTriDich` VARCHAR(14) NOT NULL,
  `soLuongDuKien` DOUBLE NOT NULL,
  `soLuongThucChuyen` DOUBLE NULL,
  `maNhanVienYeuCau` VARCHAR(8) NOT NULL,
  `maNhanVienThucHien` VARCHAR(8) NULL,
  `maNhanVienDuyet` VARCHAR(8) NULL,
  `ngayYeuCau` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `ngayDuyet` DATETIME NULL,
  `ngayHoanTat` DATETIME NULL,
  `trangThai` NVARCHAR(20) NOT NULL DEFAULT 'Chờ điều chuyển',
  `lyDoDieuChuyen` NVARCHAR(200) NOT NULL,
  `lyDoTuChoi` NVARCHAR(255) NULL,
  PRIMARY KEY (`maPhieuDieuChuyen`),
  CONSTRAINT `ck_PhieuDieuChuyen_1` CHECK (maPhieuDieuChuyen REGEXP '^PDC[0-9]{10}$'),
  CONSTRAINT `ck_PhieuDieuChuyen_2` CHECK (soLuongDuKien > 0),
  CONSTRAINT `ck_PhieuDieuChuyen_3` CHECK (soLuongThucChuyen >= 0),
  CONSTRAINT `ck_PhieuDieuChuyen_4` CHECK (trangThai IN ('Chờ duyệt', 'Đã duyệt', 'Đã từ chối', 'Chờ điều chuyển', 'Đang thực hiện', 'Đã hoàn tất', 'Đã hủy', 'Chờ xử lý', 'Đang xử lý', 'Hoàn tất')),
  CONSTRAINT `ck_PhieuDieuChuyen_5` CHECK (CHAR_LENGTH(TRIM(lyDoDieuChuyen)) > 0),
  CONSTRAINT `ck_PhieuDieuChuyen_6` CHECK (maViTriNguon <> maViTriDich),
  CONSTRAINT `ck_PhieuDieuChuyen_7` CHECK (ngayHoanTat IS NULL OR ngayHoanTat >= ngayYeuCau),
  CONSTRAINT `ck_PhieuDieuChuyen_8` CHECK (trangThai NOT IN ('Đã hoàn tất', 'Hoàn tất') OR (soLuongThucChuyen IS NOT NULL AND soLuongThucChuyen > 0 AND maNhanVienThucHien IS NOT NULL AND ngayHoanTat IS NOT NULL)),
  CONSTRAINT `ck_PhieuDieuChuyen_9` CHECK (soLuongThucChuyen IS NULL OR soLuongThucChuyen <= soLuongDuKien),
  CONSTRAINT `ck_PhieuDieuChuyen_10` CHECK (ngayDuyet IS NULL OR ngayDuyet >= ngayYeuCau),
  CONSTRAINT `ck_PhieuDieuChuyen_11` CHECK (trangThai NOT IN ('Đã duyệt', 'Đã từ chối') OR (maNhanVienDuyet IS NOT NULL AND ngayDuyet IS NOT NULL)),
  CONSTRAINT `ck_PhieuDieuChuyen_12` CHECK (trangThai <> 'Đã từ chối' OR (lyDoTuChoi IS NOT NULL AND CHAR_LENGTH(TRIM(lyDoTuChoi)) > 0)),
  CONSTRAINT `ck_PhieuDieuChuyen_13` CHECK (maNhanVienDuyet IS NULL OR maNhanVienDuyet <> maNhanVienYeuCau),
  CONSTRAINT `fk_PhieuDieuChuyen_1` FOREIGN KEY (`maLoHang`) REFERENCES `LoHang`(`maLoHang`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuDieuChuyen_2` FOREIGN KEY (`maViTriNguon`) REFERENCES `ViTriLuuTru`(`maViTri`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuDieuChuyen_3` FOREIGN KEY (`maViTriDich`) REFERENCES `ViTriLuuTru`(`maViTri`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuDieuChuyen_4` FOREIGN KEY (`maNhanVienYeuCau`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuDieuChuyen_5` FOREIGN KEY (`maNhanVienThucHien`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuDieuChuyen_6` FOREIGN KEY (`maNhanVienDuyet`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_PDC_trangThai (trangThai, ngayYeuCau)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [23] DonHang
CREATE TABLE IF NOT EXISTS `DonHang` (
  `maDonHang` VARCHAR(12) NOT NULL,
  `tenKhachHang` NVARCHAR(120) NOT NULL,
  `soDienThoai` VARCHAR(15) NULL,
  `diaChiGiao` NVARCHAR(200) NULL,
  `ngayDatHang` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `ngayGiaoDuKien` DATE NOT NULL,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Chờ xuất kho',
  PRIMARY KEY (`maDonHang`),
  CONSTRAINT `ck_DonHang_1` CHECK (maDonHang REGEXP '^DH[0-9]{10}$'),
  CONSTRAINT `ck_DonHang_2` CHECK (CHAR_LENGTH(TRIM(tenKhachHang)) > 0),
  CONSTRAINT `ck_DonHang_3` CHECK (soDienThoai IS NULL OR CHAR_LENGTH(TRIM(soDienThoai)) > 0),
  CONSTRAINT `ck_DonHang_4` CHECK (trangThai IN ('Chờ xuất kho', 'Đang xuất kho', 'Đã xuất đủ', 'Đã hủy')),
  CONSTRAINT `ck_DonHang_5` CHECK (ngayGiaoDuKien >= DATE(ngayDatHang)),
  INDEX idx_DonHang_trangThai (trangThai, ngayGiaoDuKien)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [24] ChiTietDonHang
CREATE TABLE IF NOT EXISTS `ChiTietDonHang` (
  `maChiTietDonHang` BIGINT NOT NULL AUTO_INCREMENT,
  `maDonHang` VARCHAR(12) NOT NULL,
  `maHangHoa` VARCHAR(10) NOT NULL,
  `soLuongDat` DOUBLE NOT NULL,
  `soLuongDaXuat` DOUBLE NOT NULL DEFAULT 0.00,
  `donViTinh` VARCHAR(5) NOT NULL,
  PRIMARY KEY (`maChiTietDonHang`),
  CONSTRAINT `uq_ChiTietDonHang_1` UNIQUE (`maDonHang`, `maHangHoa`),
  CONSTRAINT `ck_ChiTietDonHang_1` CHECK (soLuongDat > 0),
  CONSTRAINT `ck_ChiTietDonHang_2` CHECK (soLuongDaXuat >= 0),
  CONSTRAINT `ck_ChiTietDonHang_3` CHECK (donViTinh IN ('kg','bao','thùng')),
  CONSTRAINT `ck_ChiTietDonHang_4` CHECK (soLuongDaXuat <= soLuongDat),
  CONSTRAINT `fk_ChiTietDonHang_1` FOREIGN KEY (`maDonHang`) REFERENCES `DonHang`(`maDonHang`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_ChiTietDonHang_2` FOREIGN KEY (`maHangHoa`) REFERENCES `HangHoa`(`maHangHoa`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [25] KeHoachSanXuat
CREATE TABLE IF NOT EXISTS `KeHoachSanXuat` (
  `maKeHoach` VARCHAR(14) NOT NULL,
  `maXuong` VARCHAR(9) NOT NULL,
  `ngayBatDau` DATE NOT NULL,
  `ngayKetThuc` DATE NOT NULL,
  `trangThai` NVARCHAR(19) NOT NULL DEFAULT 'Chờ cấp nguyên liệu',
  `ghiChu` NVARCHAR(255) NULL,
  PRIMARY KEY (`maKeHoach`),
  CONSTRAINT `ck_KeHoachSanXuat_1` CHECK (maKeHoach REGEXP '^KHSX[0-9]{10}$'),
  CONSTRAINT `ck_KeHoachSanXuat_2` CHECK (ngayKetThuc >= ngayBatDau),
  CONSTRAINT `ck_KeHoachSanXuat_3` CHECK (trangThai IN ('Chờ cấp nguyên liệu', 'Đang sản xuất', 'Đã hoàn thành', 'Đã hủy')),
  CONSTRAINT `fk_KeHoachSanXuat_1` FOREIGN KEY (`maXuong`) REFERENCES `XuongSanXuat`(`maXuong`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_KHSX_trangThai (trangThai, ngayBatDau)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [26] ChiTietKeHoachSanXuat
CREATE TABLE IF NOT EXISTS `ChiTietKeHoachSanXuat` (
  `maChiTietKeHoach` BIGINT NOT NULL AUTO_INCREMENT,
  `maKeHoach` VARCHAR(14) NOT NULL,
  `maHangHoa` VARCHAR(10) NOT NULL,
  `loaiDong` NVARCHAR(20) NOT NULL,
  `soLuongKeHoach` DOUBLE NOT NULL,
  `soLuongThucTe` DOUBLE NOT NULL DEFAULT 0.00,
  `donViTinh` VARCHAR(5) NOT NULL,
  PRIMARY KEY (`maChiTietKeHoach`),
  CONSTRAINT `uq_ChiTietKeHoachSan_1` UNIQUE (`maKeHoach`, `maHangHoa`, `loaiDong`),
  CONSTRAINT `ck_ChiTietKeHoachSan_1` CHECK (loaiDong IN ('Nguyên liệu cần cấp','Thành phẩm dự kiến')),
  CONSTRAINT `ck_ChiTietKeHoachSan_2` CHECK (soLuongKeHoach > 0),
  CONSTRAINT `ck_ChiTietKeHoachSan_3` CHECK (soLuongThucTe >= 0),
  CONSTRAINT `ck_ChiTietKeHoachSan_4` CHECK (donViTinh IN ('kg','bao','thùng')),
  CONSTRAINT `fk_ChiTietKeHoachSan_1` FOREIGN KEY (`maKeHoach`) REFERENCES `KeHoachSanXuat`(`maKeHoach`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_ChiTietKeHoachSan_2` FOREIGN KEY (`maHangHoa`) REFERENCES `HangHoa`(`maHangHoa`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [27] PhieuYeuCauXuatKho
CREATE TABLE IF NOT EXISTS `PhieuYeuCauXuatKho` (
  `maYeuCauXuat` VARCHAR(14) NOT NULL,
  `loaiYeuCauXuat` NVARCHAR(15) NOT NULL,
  `maDonHang` VARCHAR(12) NULL,
  `maKeHoach` VARCHAR(14) NULL,
  `maNhanVienLap` VARCHAR(8) NOT NULL,
  `maNhanVienDuyet` VARCHAR(8) NULL,
  `ngayYeuCau` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `ngayDuyet` DATETIME NULL,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Chờ duyệt',
  `lyDoXuat` NVARCHAR(200) NULL,
  `lyDoTuChoi` VARCHAR(200) NULL,
  PRIMARY KEY (`maYeuCauXuat`),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_1` CHECK (maYeuCauXuat REGEXP '^YCXK[0-9]{10}$'),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_2` CHECK (loaiYeuCauXuat IN ('Xuất bán','Xuất sản xuất','Xuất trả NCC','Xuất hủy')),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_3` CHECK (trangThai IN ('Chờ duyệt', 'Đã duyệt', 'Đã từ chối', 'Đang giữ chỗ', 'Đang xuất', 'Đã xuất kho', 'Đã hủy')),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_4` CHECK ((loaiYeuCauXuat = 'Xuất bán' AND maDonHang IS NOT NULL AND maKeHoach IS NULL) OR (loaiYeuCauXuat = 'Xuất sản xuất' AND maDonHang IS NULL AND maKeHoach IS NOT NULL) OR (loaiYeuCauXuat IN ('Xuất trả NCC','Xuất hủy') AND maDonHang IS NULL AND maKeHoach IS NULL)),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_5` CHECK (ngayDuyet IS NULL OR ngayDuyet >= ngayYeuCau),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_6` CHECK (trangThai IN ('Chờ duyệt', 'Đã hủy') OR (maNhanVienDuyet IS NOT NULL AND ngayDuyet IS NOT NULL)),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_7` CHECK (loaiYeuCauXuat NOT IN ('Xuất trả NCC','Xuất hủy') OR (lyDoXuat IS NOT NULL AND CHAR_LENGTH(TRIM(lyDoXuat)) > 0)),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_8` CHECK (trangThai <> 'Đã từ chối' OR (lyDoTuChoi IS NOT NULL AND CHAR_LENGTH(TRIM(lyDoTuChoi)) > 0)),
  CONSTRAINT `fk_PhieuYeuCauXuatKh_1` FOREIGN KEY (`maDonHang`) REFERENCES `DonHang`(`maDonHang`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuYeuCauXuatKh_2` FOREIGN KEY (`maKeHoach`) REFERENCES `KeHoachSanXuat`(`maKeHoach`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuYeuCauXuatKh_3` FOREIGN KEY (`maNhanVienLap`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuYeuCauXuatKh_4` FOREIGN KEY (`maNhanVienDuyet`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_PYCXK_trangThai (trangThai, ngayYeuCau)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [28] ChiTietYeuCauXuatKho
CREATE TABLE IF NOT EXISTS `ChiTietYeuCauXuatKho` (
  `maChiTietYeuCauXuat` BIGINT NOT NULL AUTO_INCREMENT,
  `maYeuCauXuat` VARCHAR(14) NOT NULL,
  `maHangHoa` VARCHAR(10) NOT NULL,
  `soLuongYeuCau` DOUBLE NOT NULL,
  `soLuongDaGiu` DOUBLE NOT NULL DEFAULT 0.00,
  `soLuongThucXuat` DOUBLE NOT NULL DEFAULT 0.00,
  `donViTinh` VARCHAR(5) NOT NULL,
  PRIMARY KEY (`maChiTietYeuCauXuat`),
  CONSTRAINT `uq_ChiTietYeuCauXuat_1` UNIQUE (`maYeuCauXuat`, `maHangHoa`),
  CONSTRAINT `ck_ChiTietYeuCauXuat_1` CHECK (soLuongYeuCau > 0),
  CONSTRAINT `ck_ChiTietYeuCauXuat_2` CHECK (soLuongDaGiu >= 0),
  CONSTRAINT `ck_ChiTietYeuCauXuat_3` CHECK (soLuongThucXuat >= 0),
  CONSTRAINT `ck_ChiTietYeuCauXuat_4` CHECK (donViTinh IN ('kg','bao','thùng')),
  CONSTRAINT `ck_ChiTietYeuCauXuat_5` CHECK (soLuongDaGiu + soLuongThucXuat <= soLuongYeuCau),
  CONSTRAINT `fk_ChiTietYeuCauXuat_1` FOREIGN KEY (`maYeuCauXuat`) REFERENCES `PhieuYeuCauXuatKho`(`maYeuCauXuat`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_ChiTietYeuCauXuat_2` FOREIGN KEY (`maHangHoa`) REFERENCES `HangHoa`(`maHangHoa`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [29] DeXuatLoHang
CREATE TABLE IF NOT EXISTS `DeXuatLoHang` (
  `maDeXuat` VARCHAR(16) NOT NULL,
  `maYeuCauXuat` VARCHAR(14) NOT NULL,
  `maLoHang` VARCHAR(12) NOT NULL,
  `maViTri` VARCHAR(14) NOT NULL,
  `soLuongDeXuat` DOUBLE NOT NULL,
  `soLuongThucLay` DOUBLE NULL,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Đã giữ chỗ',
  `ngayDeXuat` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`maDeXuat`),
  CONSTRAINT `uq_DeXuatLoHang_1` UNIQUE (`maYeuCauXuat`, `maLoHang`, `maViTri`),
  CONSTRAINT `ck_DeXuatLoHang_1` CHECK (maDeXuat REGEXP '^DXLH[0-9]{12}$'),
  CONSTRAINT `ck_DeXuatLoHang_2` CHECK (soLuongDeXuat > 0),
  CONSTRAINT `ck_DeXuatLoHang_3` CHECK (soLuongThucLay >= 0),
  CONSTRAINT `ck_DeXuatLoHang_4` CHECK (trangThai IN ('Đã giữ chỗ', 'Đã xuất', 'Đã giải phóng')),
  CONSTRAINT `ck_DeXuatLoHang_5` CHECK (soLuongThucLay IS NULL OR soLuongThucLay <= soLuongDeXuat),
  CONSTRAINT `ck_DeXuatLoHang_6` CHECK (trangThai <> 'Đã xuất' OR (soLuongThucLay IS NOT NULL AND soLuongThucLay > 0)),
  CONSTRAINT `fk_DeXuatLoHang_1` FOREIGN KEY (`maYeuCauXuat`) REFERENCES `PhieuYeuCauXuatKho`(`maYeuCauXuat`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_DeXuatLoHang_2` FOREIGN KEY (`maLoHang`) REFERENCES `LoHang`(`maLoHang`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_DeXuatLoHang_3` FOREIGN KEY (`maViTri`) REFERENCES `ViTriLuuTru`(`maViTri`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_DXLH_lo_vitri (maLoHang, maViTri, trangThai),
  INDEX idx_DXLH_yc_tt    (maYeuCauXuat, trangThai)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [30] PhieuXuatKho
CREATE TABLE IF NOT EXISTS `PhieuXuatKho` (
  `maPhieuXuat` VARCHAR(13) NOT NULL,
  `maYeuCauXuat` VARCHAR(14) NOT NULL,
  `maKho` VARCHAR(7) NOT NULL,
  `maNhanVienThuKho` VARCHAR(8) NOT NULL,
  `ngayXuatKho` DATETIME NULL,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Đang bốc hàng',
  `ghiChu` NVARCHAR(255) NULL,
  PRIMARY KEY (`maPhieuXuat`),
  CONSTRAINT `ck_PhieuXuatKho_1` CHECK (maPhieuXuat REGEXP '^PXK[0-9]{10}$'),
  CONSTRAINT `ck_PhieuXuatKho_2` CHECK (trangThai IN ('Đang bốc hàng', 'Đã xuất kho', 'Đã hủy')),
  CONSTRAINT `ck_PhieuXuatKho_3` CHECK ((trangThai = 'Đã xuất kho' AND ngayXuatKho IS NOT NULL) OR (trangThai IN ('Đang bốc hàng', 'Đang bốc hàng', 'Đã hủy', 'Đã hủy') AND ngayXuatKho IS NULL)),
  CONSTRAINT `fk_PhieuXuatKho_1` FOREIGN KEY (`maYeuCauXuat`) REFERENCES `PhieuYeuCauXuatKho`(`maYeuCauXuat`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuXuatKho_2` FOREIGN KEY (`maKho`) REFERENCES `Kho`(`maKho`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuXuatKho_3` FOREIGN KEY (`maNhanVienThuKho`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_PXK_ngay (ngayXuatKho, trangThai)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [31] ChiTietPhieuXuatKho
CREATE TABLE IF NOT EXISTS `ChiTietPhieuXuatKho` (
  `maChiTietPhieuXuat` BIGINT NOT NULL AUTO_INCREMENT,
  `maPhieuXuat` VARCHAR(13) NOT NULL,
  `maLoHang` VARCHAR(12) NOT NULL,
  `maViTri` VARCHAR(14) NOT NULL,
  `soLuongXuat` DOUBLE NOT NULL,
  `donViTinh` VARCHAR(5) NOT NULL,
  `heSoQuyDoiApDung` DOUBLE NOT NULL DEFAULT 1.00,
  `soLuongChuanKg` DOUBLE GENERATED ALWAYS AS (soLuongXuat * heSoQuyDoiApDung) STORED,
  PRIMARY KEY (`maChiTietPhieuXuat`),
  CONSTRAINT `uq_ChiTietPhieuXuatK_1` UNIQUE (`maPhieuXuat`, `maLoHang`, `maViTri`),
  CONSTRAINT `ck_ChiTietPhieuXuatK_1` CHECK (soLuongXuat > 0),
  CONSTRAINT `ck_ChiTietPhieuXuatK_2` CHECK (donViTinh IN ('kg', 'bao', 'thùng')),
  CONSTRAINT `ck_ChiTietPhieuXuatK_3` CHECK (heSoQuyDoiApDung > 0),
  CONSTRAINT `ck_ChiTietPhieuXuatK_4` CHECK (donViTinh <> 'kg' OR heSoQuyDoiApDung = 1),
  CONSTRAINT `fk_ChiTietPhieuXuatK_1` FOREIGN KEY (`maPhieuXuat`) REFERENCES `PhieuXuatKho`(`maPhieuXuat`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_ChiTietPhieuXuatK_2` FOREIGN KEY (`maLoHang`) REFERENCES `LoHang`(`maLoHang`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_ChiTietPhieuXuatK_3` FOREIGN KEY (`maViTri`) REFERENCES `ViTriLuuTru`(`maViTri`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [32] BienBanKiemKe
CREATE TABLE IF NOT EXISTS `BienBanKiemKe` (
  `maBienBanKiemKe` VARCHAR(14) NOT NULL,
  `maKho` VARCHAR(7) NOT NULL,
  `maKhuVuc` VARCHAR(8) NULL,
  `maViTri` VARCHAR(14) NULL,
  `maNhanVienTruongDoan` VARCHAR(8) NOT NULL,
  `ngayBatDau` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `ngayKetThuc` DATETIME NULL,
  `loaiKiemKe` NVARCHAR(15) NOT NULL,
  `trangThai` NVARCHAR(19) NOT NULL DEFAULT 'Đang kiểm kê',
  `ghiChu` NVARCHAR(255) NULL,
  PRIMARY KEY (`maBienBanKiemKe`),
  CONSTRAINT `ck_BienBanKiemKe_1` CHECK (maBienBanKiemKe REGEXP '^BBKK[0-9]{10}$'),
-- Chấp nhận cả mã chuẩn của code (DinhKy/DotXuat/TheoMatHang) và nhãn cũ trong dữ liệu mẫu.
  CONSTRAINT `ck_BienBanKiemKe_2` CHECK (loaiKiemKe IN ('Định kỳ','Đột xuất','Theo mặt hàng','DinhKy','DotXuat','TheoMatHang')),
-- Chấp nhận cả mã chuẩn của code (Chờ xử lý/Đang xử lý/Hoàn tất/Từ chối) và nhãn cũ trong dữ liệu mẫu.
  CONSTRAINT `ck_BienBanKiemKe_3` CHECK (trangThai IN ('Đang kiểm kê', 'Đã hoàn thành', 'Đã duyệt điều chỉnh', 'Đã hủy', 'Chờ xử lý', 'Đang xử lý', 'Hoàn tất', 'Từ chối')),
  CONSTRAINT `ck_BienBanKiemKe_4` CHECK (ngayKetThuc IS NULL OR ngayKetThuc >= ngayBatDau),
  CONSTRAINT `ck_BienBanKiemKe_5` CHECK ((trangThai IN ('Đã hoàn thành', 'Hoàn tất') AND ngayKetThuc IS NOT NULL) OR (trangThai IN ('Đang kiểm kê', 'Đã duyệt điều chỉnh', 'Đã hủy', 'Chờ xử lý', 'Đang xử lý', 'Từ chối') AND ngayKetThuc IS NULL)),
  CONSTRAINT `fk_BienBanKiemKe_1` FOREIGN KEY (`maKho`) REFERENCES `Kho`(`maKho`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_BienBanKiemKe_2` FOREIGN KEY (`maKhuVuc`) REFERENCES `KhuVuc`(`maKhuVuc`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_BienBanKiemKe_3` FOREIGN KEY (`maNhanVienTruongDoan`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_BienBanKiemKe_4` FOREIGN KEY (`maViTri`) REFERENCES `ViTriLuuTru`(`maViTri`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_BBKK_trangThai (trangThai, ngayBatDau),
  INDEX idx_BBKK_vitri (maViTri)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [33] KetQuaKiemKe
CREATE TABLE IF NOT EXISTS `KetQuaKiemKe` (
  `maKetQuaKiemKe` VARCHAR(16) NOT NULL,
  `maBienBanKiemKe` VARCHAR(14) NOT NULL,
  `maLoHang` VARCHAR(12) NOT NULL,
  `maViTri` VARCHAR(14) NOT NULL,
  `soLuongSoSach` DOUBLE NOT NULL,
  `soLuongThucTe` DOUBLE NOT NULL,
  `chenhLech` DOUBLE GENERATED ALWAYS AS (soLuongThucTe - soLuongSoSach) STORED,
  `maNhanVienKiemKe` VARCHAR(8) NOT NULL,
  `ghiChu` NVARCHAR(255) NULL,
  PRIMARY KEY (`maKetQuaKiemKe`),
  CONSTRAINT `uq_KetQuaKiemKe_1` UNIQUE (`maBienBanKiemKe`, `maLoHang`, `maViTri`),
  CONSTRAINT `ck_KetQuaKiemKe_1` CHECK (maKetQuaKiemKe REGEXP '^KQKK[0-9]{12}$'),
  CONSTRAINT `ck_KetQuaKiemKe_2` CHECK (soLuongSoSach >= 0),
  CONSTRAINT `ck_KetQuaKiemKe_3` CHECK (soLuongThucTe >= 0),
  CONSTRAINT `fk_KetQuaKiemKe_1` FOREIGN KEY (`maBienBanKiemKe`) REFERENCES `BienBanKiemKe`(`maBienBanKiemKe`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_KetQuaKiemKe_2` FOREIGN KEY (`maLoHang`) REFERENCES `LoHang`(`maLoHang`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_KetQuaKiemKe_3` FOREIGN KEY (`maViTri`) REFERENCES `ViTriLuuTru`(`maViTri`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_KetQuaKiemKe_4` FOREIGN KEY (`maNhanVienKiemKe`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [34] ChenhLechKiemKe
CREATE TABLE IF NOT EXISTS `ChenhLechKiemKe` (
  `maChenhLech` VARCHAR(16) NOT NULL,
  `maKetQuaKiemKe` VARCHAR(16) NOT NULL,
  `loaiChenhLech` VARCHAR(20) NOT NULL,
  `soLuongChenhLech` DOUBLE NOT NULL,
  `nguyenNhan` NVARCHAR(20) NULL,
  `moTaChiTiet` NVARCHAR(255) NULL,
  PRIMARY KEY (`maChenhLech`),
  CONSTRAINT `uq_ChenhLechKiemKe_1` UNIQUE (`maKetQuaKiemKe`),
  CONSTRAINT `ck_ChenhLechKiemKe_1` CHECK (maChenhLech REGEXP '^CLKK[0-9]{12}$'),
  CONSTRAINT `ck_ChenhLechKiemKe_2` CHECK (loaiChenhLech IN ('Thừa', 'Thiếu', 'Không chênh lệch')),
  CONSTRAINT `ck_ChenhLechKiemKe_3` CHECK (soLuongChenhLech >= 0),
  CONSTRAINT `ck_ChenhLechKiemKe_4` CHECK (nguyenNhan IS NULL OR nguyenNhan IN ('Hao hụt', 'Sai sót', 'Thất thoát', 'Chưa cập nhật', 'HaoHut', 'SaiSot', 'ThatThoat', 'ChuaCapNhat')),
  CONSTRAINT `ck_ChenhLechKiemKe_5` CHECK ((loaiChenhLech = 'Không chênh lệch' AND soLuongChenhLech = 0) OR (loaiChenhLech IN ('Thừa', 'Thiếu') AND soLuongChenhLech > 0)),
  CONSTRAINT `ck_ChenhLechKiemKe_6` CHECK ((loaiChenhLech = 'Không chênh lệch' AND nguyenNhan IS NULL) OR (loaiChenhLech IN ('Thừa', 'Thiếu') AND nguyenNhan IS NOT NULL)),
  CONSTRAINT `ck_ChenhLechKiemKe_7` CHECK (nguyenNhan <> 'Khác' OR (moTaChiTiet IS NOT NULL AND CHAR_LENGTH(TRIM(moTaChiTiet)) > 0)),
  CONSTRAINT `fk_ChenhLechKiemKe_1` FOREIGN KEY (`maKetQuaKiemKe`) REFERENCES `KetQuaKiemKe`(`maKetQuaKiemKe`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [37] HangBatThuong
CREATE TABLE IF NOT EXISTS `HangBatThuong` (
  `maHangBatThuong` VARCHAR(13) NOT NULL,
  `maLoHang` VARCHAR(12) NOT NULL,
  `maViTri` VARCHAR(14) NOT NULL,
  `loaiBatThuong` NVARCHAR(20) NOT NULL,
  `soLuong` DOUBLE NOT NULL,
  `maNhanVienPhatHien` VARCHAR(8) NOT NULL,
  `ngayPhatHien` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `hinhAnhMinhChung` VARCHAR(255) NULL,
  `trangThai` NVARCHAR(20) NOT NULL DEFAULT 'Đang cách ly',
  `moTa` NVARCHAR(255) NULL,
  PRIMARY KEY (`maHangBatThuong`),
  CONSTRAINT `ck_HangBatThuong_1` CHECK (maHangBatThuong REGEXP '^HBT[0-9]{10}$'),
  CONSTRAINT `ck_HangBatThuong_2` CHECK (loaiBatThuong IN ('Rách vỡ', 'Hư hỏng', 'Hết hạn', 'Ẩm mốc', 'Nhiễm bẩn', 'Sai quy cách', 'Côn trùng')),
  CONSTRAINT `ck_HangBatThuong_3` CHECK (soLuong > 0),
  CONSTRAINT `ck_HangBatThuong_4` CHECK (trangThai IN ('Đã ghi nhận', 'Đang cách ly', 'Đang xử lý', 'Đã xử lý', 'Đã thanh lý')),
  CONSTRAINT `ck_HangBatThuong_5` CHECK (loaiBatThuong <> 'Khác' OR (moTa IS NOT NULL AND CHAR_LENGTH(TRIM(moTa)) > 0)),
  CONSTRAINT `fk_HangBatThuong_1` FOREIGN KEY (`maLoHang`) REFERENCES `LoHang`(`maLoHang`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_HangBatThuong_2` FOREIGN KEY (`maViTri`) REFERENCES `ViTriLuuTru`(`maViTri`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_HangBatThuong_3` FOREIGN KEY (`maNhanVienPhatHien`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_HBT_trangThai (trangThai, ngayPhatHien)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [35] PhuongAnXuLy
CREATE TABLE IF NOT EXISTS `PhuongAnXuLy` (
  `maPhuongAn` VARCHAR(14) NOT NULL,
  `maChenhLech` VARCHAR(16) NULL,
  `maHangBatThuong` VARCHAR(13) NULL,
  `bienPhapXuLy` NVARCHAR(23) NOT NULL,
  `moTa` NVARCHAR(255) NULL,
  `maNhanVienDeXuat` VARCHAR(8) NOT NULL,
  `maNhanVienPheDuyet` VARCHAR(8) NULL,
  `ngayDeXuat` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `ngayPheDuyet` DATETIME NULL,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Chờ phê duyệt',
  `yKienPheDuyet` NVARCHAR(255) NULL,
  PRIMARY KEY (`maPhuongAn`),
  CONSTRAINT `ck_PhuongAnXuLy_1` CHECK (maPhuongAn REGEXP '^PAXL[0-9]{10}$'),
  CONSTRAINT `ck_PhuongAnXuLy_2` CHECK (bienPhapXuLy IN ('Điều chỉnh sổ sách tăng','Điều chỉnh sổ sách giảm','Ghi nhận hao hụt','Xuất trả nhà cung cấp','Tiêu hủy','Hạ cấp chất lượng','DieuChinhSoSachTang','DieuChinhSoSachGiam','GhiNhanHaoHut','XuatTraNhaCungCap','TieuHuy','HaCapChatLuong')),
  CONSTRAINT `ck_PhuongAnXuLy_3` CHECK (trangThai IN ('Chờ phê duyệt', 'Đã phê duyệt', 'Đã từ chối', 'Đã thi hành', 'Đã hủy', 'Chờ xử lý', 'Đang xử lý', 'Hoàn tất', 'Từ chối')),
  CONSTRAINT `ck_PhuongAnXuLy_4` CHECK ((maChenhLech IS NOT NULL AND maHangBatThuong IS NULL) OR (maChenhLech IS NULL AND maHangBatThuong IS NOT NULL)),
  CONSTRAINT `ck_PhuongAnXuLy_5` CHECK (ngayPheDuyet IS NULL OR ngayPheDuyet >= ngayDeXuat),
  CONSTRAINT `ck_PhuongAnXuLy_6` CHECK ((trangThai IN ('Chờ phê duyệt', 'Chờ xử lý') AND maNhanVienPheDuyet IS NULL AND ngayPheDuyet IS NULL) OR (trangThai IN ('Đã phê duyệt', 'Đã thi hành', 'Đã từ chối', 'Đã hủy', 'Đang xử lý', 'Hoàn tất', 'Từ chối') AND maNhanVienPheDuyet IS NOT NULL AND ngayPheDuyet IS NOT NULL)),
  CONSTRAINT `ck_PhuongAnXuLy_7` CHECK (trangThai NOT IN ('Đã từ chối', 'Từ chối') OR (yKienPheDuyet IS NOT NULL AND CHAR_LENGTH(TRIM(yKienPheDuyet)) > 0)),
  CONSTRAINT `fk_PhuongAnXuLy_1` FOREIGN KEY (`maChenhLech`) REFERENCES `ChenhLechKiemKe`(`maChenhLech`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhuongAnXuLy_2` FOREIGN KEY (`maHangBatThuong`) REFERENCES `HangBatThuong`(`maHangBatThuong`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhuongAnXuLy_3` FOREIGN KEY (`maNhanVienDeXuat`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhuongAnXuLy_4` FOREIGN KEY (`maNhanVienPheDuyet`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX idx_PAXL_trangThai (trangThai, ngayDeXuat)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [36] PhieuDieuChinhTonKho
CREATE TABLE IF NOT EXISTS `PhieuDieuChinhTonKho` (
  `maPhieuDieuChinh` VARCHAR(15) NOT NULL,
  `maPhuongAn` VARCHAR(14) NOT NULL,
  `maLoHang` VARCHAR(12) NOT NULL,
  `maViTri` VARCHAR(14) NOT NULL,
  `loaiDieuChinh` NVARCHAR(5) NOT NULL,
  `soLuongDieuChinh` DOUBLE NOT NULL,
  `maNhanVienThiHanh` VARCHAR(8) NOT NULL,
  `ngayThiHanh` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Đã thi hành',
  `ghiChu` NVARCHAR(255) NULL,
  PRIMARY KEY (`maPhieuDieuChinh`),
  CONSTRAINT `ck_PhieuDieuChinhTon_1` CHECK (maPhieuDieuChinh REGEXP '^PDCTK[0-9]{10}$'),
  CONSTRAINT `ck_PhieuDieuChinhTon_2` CHECK (loaiDieuChinh IN ('Tăng', 'Giảm', 'Tang', 'Giam')),
  CONSTRAINT `ck_PhieuDieuChinhTon_3` CHECK (soLuongDieuChinh > 0),
  CONSTRAINT `ck_PhieuDieuChinhTon_4` CHECK (trangThai IN ('Đã thi hành', 'Đã hủy', 'Hoàn tất')),
  CONSTRAINT `fk_PhieuDieuChinhTon_1` FOREIGN KEY (`maPhuongAn`) REFERENCES `PhuongAnXuLy`(`maPhuongAn`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuDieuChinhTon_2` FOREIGN KEY (`maLoHang`) REFERENCES `LoHang`(`maLoHang`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuDieuChinhTon_3` FOREIGN KEY (`maViTri`) REFERENCES `ViTriLuuTru`(`maViTri`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhieuDieuChinhTon_4` FOREIGN KEY (`maNhanVienThiHanh`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [38] BienBanTraHang
CREATE TABLE IF NOT EXISTS `BienBanTraHang` (
  `maBienBanTraHang` VARCHAR(14) NOT NULL,
  `maLoHang` VARCHAR(12) NOT NULL,
  `maPhieuGiao` VARCHAR(12) NULL,
  `soLuongTra` DOUBLE NOT NULL,
  `maNhanVienLap` VARCHAR(8) NOT NULL,
  `ngayTraHang` DATETIME NULL,
  `lyDoTraHang` NVARCHAR(200) NOT NULL,
  `daiDienNhaCungCap` NVARCHAR(60) NULL,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Chờ xuất trả',
  PRIMARY KEY (`maBienBanTraHang`),
  CONSTRAINT `ck_BienBanTraHang_1` CHECK (maBienBanTraHang REGEXP '^BBTH[0-9]{10}$'),
  CONSTRAINT `ck_BienBanTraHang_2` CHECK (soLuongTra > 0),
  CONSTRAINT `ck_BienBanTraHang_3` CHECK (CHAR_LENGTH(TRIM(lyDoTraHang)) > 0),
  CONSTRAINT `ck_BienBanTraHang_4` CHECK (trangThai IN ('Chờ xuất trả', 'Đã trả hàng', 'Bị từ chối nhận', 'Đã hủy')),
  CONSTRAINT `ck_BienBanTraHang_5` CHECK ((trangThai = 'Đã trả hàng' AND ngayTraHang IS NOT NULL) OR (trangThai IN ('Chờ xuất trả', 'Bị từ chối nhận', 'Đã hủy') AND ngayTraHang IS NULL)),
  CONSTRAINT `fk_BienBanTraHang_1` FOREIGN KEY (`maLoHang`) REFERENCES `LoHang`(`maLoHang`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_BienBanTraHang_2` FOREIGN KEY (`maPhieuGiao`) REFERENCES `PhieuGiaoNCC`(`maPhieuGiao`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_BienBanTraHang_3` FOREIGN KEY (`maNhanVienLap`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [39] PhamViKiemKe — phạm vi VỊ TRÍ của một biên bản kiểm kê + dấu "đã kiểm tra".
-- Có dòng ở đây không có nghĩa là vị trí có hàng: đây là danh sách vị trí phải đi kiểm tra,
-- nhờ đó biểu diễn được "vị trí trống đã kiểm tra" (khác với "chưa kiểm tra").
CREATE TABLE IF NOT EXISTS `PhamViKiemKe` (
  `maPhamVi` BIGINT NOT NULL AUTO_INCREMENT,
  `maBienBanKiemKe` VARCHAR(14) NOT NULL,
  `maViTri` VARCHAR(14) NOT NULL,
  `trangThaiKiemTra` NVARCHAR(15) NOT NULL DEFAULT 'Chưa kiểm tra',
  `maNhanVienKiemTra` VARCHAR(8) NULL,
  `thoiDiemKiemTra` DATETIME NULL,
  PRIMARY KEY (`maPhamVi`),
  CONSTRAINT `uq_PhamViKiemKe_1` UNIQUE (`maBienBanKiemKe`, `maViTri`),
  CONSTRAINT `ck_PhamViKiemKe_1` CHECK (`trangThaiKiemTra` IN ('Chưa kiểm tra', 'Đã kiểm tra')),
  CONSTRAINT `ck_PhamViKiemKe_2` CHECK (
    (`trangThaiKiemTra` = 'Chưa kiểm tra' AND `maNhanVienKiemTra` IS NULL AND `thoiDiemKiemTra` IS NULL)
    OR (`trangThaiKiemTra` = 'Đã kiểm tra' AND `maNhanVienKiemTra` IS NOT NULL AND `thoiDiemKiemTra` IS NOT NULL)
  ),
  CONSTRAINT `fk_PhamViKiemKe_1` FOREIGN KEY (`maBienBanKiemKe`) REFERENCES `BienBanKiemKe`(`maBienBanKiemKe`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhamViKiemKe_2` FOREIGN KEY (`maViTri`) REFERENCES `ViTriLuuTru`(`maViTri`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhamViKiemKe_3` FOREIGN KEY (`maNhanVienKiemTra`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX `idx_PhamViKiemKe_trangThai` (`maBienBanKiemKe`, `trangThaiKiemTra`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- [40] SnapshotTonKhoKiemKe — số lượng sổ sách ĐÓNG BĂNG tại thời điểm lập biên bản kiểm kê.
-- Gồm cả dòng TonKho có soLuongTon = 0 để phân biệt "đã kiểm, thực tế 0" với "chưa kiểm".
CREATE TABLE IF NOT EXISTS `SnapshotTonKhoKiemKe` (
  `maSnapshot` BIGINT NOT NULL AUTO_INCREMENT,
  `maBienBanKiemKe` VARCHAR(14) NOT NULL,
  `maLoHang` VARCHAR(12) NOT NULL,
  `maViTri` VARCHAR(14) NOT NULL,
  `soLuongTon` DOUBLE NOT NULL,
  `soLuongDaGiu` DOUBLE NOT NULL DEFAULT 0,
  PRIMARY KEY (`maSnapshot`),
  CONSTRAINT `uq_SnapshotTonKhoKiemKe_1` UNIQUE (`maBienBanKiemKe`, `maLoHang`, `maViTri`),
  CONSTRAINT `ck_SnapshotTonKhoKiemKe_1` CHECK (`soLuongTon` >= 0),
  CONSTRAINT `ck_SnapshotTonKhoKiemKe_2` CHECK (`soLuongDaGiu` >= 0 AND `soLuongDaGiu` <= `soLuongTon`),
  CONSTRAINT `fk_SnapshotTonKhoKiemKe_1` FOREIGN KEY (`maBienBanKiemKe`) REFERENCES `BienBanKiemKe`(`maBienBanKiemKe`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_SnapshotTonKhoKiemKe_2` FOREIGN KEY (`maLoHang`) REFERENCES `LoHang`(`maLoHang`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_SnapshotTonKhoKiemKe_3` FOREIGN KEY (`maViTri`) REFERENCES `ViTriLuuTru`(`maViTri`) ON DELETE RESTRICT ON UPDATE RESTRICT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- LichSuBienDongTonKho: chi INSERT, cam UPDATE/DELETE (append-only).
-- DROP/TRUNCATE khong bi ngan boi trigger: han che quyen bang tai khoan ung dung.
DROP TRIGGER IF EXISTS `trg_LSBD_no_update`;
DROP TRIGGER IF EXISTS `trg_LSBD_no_delete`;

DELIMITER $$
CREATE TRIGGER `trg_LSBD_no_update`
BEFORE UPDATE ON `LichSuBienDongTonKho`
FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'LichSuBienDongTonKho chi cho phep INSERT, cam UPDATE';
END$$
CREATE TRIGGER `trg_LSBD_no_delete`
BEFORE DELETE ON `LichSuBienDongTonKho`
FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'LichSuBienDongTonKho chi cho phep INSERT, cam DELETE';
END$$
DELIMITER ;

-- #####################################################################
-- # PHẦN: seed_data.sql
-- #####################################################################
-- =====================================================================
-- FeedWare - DỮ LIỆU MẪU (seed_data.sql)
-- Chạy SAU schema.sql, TRƯỚC thong-bao.sql. Chỉ 3 tệp này là đủ để
-- dựng CSDL đầy đủ; không còn file migration riêng lẻ.
-- Lưu ý: 7 vị trí kệ (VT010101010001, VT010102010002, VT010201010003,
-- VT010202010004, VT010201010045, VT010202010046, VT010102010020) đã
-- được đặt sucChuaToiDa bằng tồn thực tế + dự phòng, để không vi phạm
-- ràng buộc sức chứa của Module 3.
-- =====================================================================
USE `feed_wms`;

SET NAMES utf8mb4;

START TRANSACTION;

-- [01/38] Kho | 6 dong
-- 6 kho vật lý đại diện toàn bộ hoạt động nhà máy thức ăn chăn nuôi
INSERT INTO `Kho` (`maKho`, `tenKho`, `diaChi`, `loaiKho`, `trangThai`) VALUES
  ('K010001', 'Kho nguyên liệu', 'Lô A1-A4, Đường Số 2, KCN Tân Tạo, Q. Bình Tân, TP.HCM', 'Nguyên liệu', 'Đang hoạt động'),
  ('K020001', 'Kho thành phẩm', 'Lô B1-B3, Đường Số 2, KCN Tân Tạo, Q. Bình Tân, TP.HCM', 'Thành phẩm', 'Đang hoạt động'),
  ('K030001', 'Kho phụ gia', 'Lô C1-C2, Đường Số 3, KCN Tân Tạo, Q. Bình Tân, TP.HCM', 'Phụ gia', 'Đang hoạt động'),
  ('K040001', 'Kho bao bì', 'Lô D1, Đường Số 3, KCN Tân Tạo, Q. Bình Tân, TP.HCM', 'Bao bì', 'Đang hoạt động'),
  ('K050001', 'Trung tâm phân phối', 'Khu C, Cụm Logistics KCN Đức Hòa 1, H. Đức Hòa, Long An', 'Tổng hợp', 'Đang hoạt động'),
  ('K060001', 'Kho hàng lỗi', 'Khu E, Đường Số 3, KCN Tân Tạo, Q. Bình Tân, TP.HCM', 'Hàng lỗi', 'Đang hoạt động');

-- [02/38] NhanVien | 23 dong
-- 5 vai trò theo chuẩn schema: Quản trị viên, Ban giám đốc, Quản lý kho, Nhân viên kho, Nhân viên QC
-- Phân quyền maKho: Quản lý kho và Nhân viên kho bắt buộc có maKho; các vai trò khác maKho = NULL
INSERT INTO `NhanVien` (`maNhanVien`, `hoTen`, `soDienThoai`, `email`, `chucVu`, `vaiTro`, `trangThai`, `maKho`) VALUES
  ('NV000001', 'Nguyễn Hoàng Minh', '0910000001', 'minh.nguyen@feedwms.vn', 'Quản trị hệ thống', 'Quản trị viên', 'Đang làm việc', NULL),
  ('NV000002', 'Trần Quốc Huy', '0910000002', 'huy.tran@feedwms.vn', 'Giám đốc', 'Ban giám đốc', 'Đang làm việc', NULL),
  ('NV000003', 'Lê Thị Thanh Mai', '0910000003', 'mai.le@feedwms.vn', 'Quản lý vận hành', 'Ban giám đốc', 'Đang làm việc', NULL),
  ('NV000004', 'Phạm Văn Tuấn', '0910000004', 'tuan.pham@feedwms.vn', 'Quản lý kho nguyên liệu', 'Quản lý kho', 'Đang làm việc', 'K010001'),
  ('NV000005', 'Nguyễn Thành Đạt', '0910000005', 'dat.nguyen@feedwms.vn', 'Quản lý kho thành phẩm', 'Quản lý kho', 'Đang làm việc', 'K020001'),
  ('NV000006', 'Trần Minh Đức', '0910000006', 'duc.tran@feedwms.vn', 'Quản lý kho phụ gia', 'Quản lý kho', 'Đang làm việc', 'K030001'),
  ('NV000007', 'Lê Văn Phúc', '0910000007', 'phuc.le@feedwms.vn', 'Quản lý kho bao bì', 'Quản lý kho', 'Đang làm việc', 'K040001'),
  ('NV000008', 'Võ Thanh Tùng', '0910000008', 'tung.vo@feedwms.vn', 'Quản lý trung tâm phân phối', 'Quản lý kho', 'Đang làm việc', 'K050001'),
  ('NV000009', 'Nguyễn Văn Nam', '0910000009', 'nam.nguyen@feedwms.vn', 'Nhân viên tiếp nhận nguyên liệu', 'Nhân viên kho', 'Đang làm việc', 'K010001'),
  ('NV000010', 'Trần Quốc Bảo', '0910000010', 'bao.tran@feedwms.vn', 'Nhân viên lưu trữ nguyên liệu', 'Nhân viên kho', 'Đang làm việc', 'K010001'),
  ('NV000011', 'Lê Minh Khang', '0910000011', 'khang.le@feedwms.vn', 'Nhân viên nhập kho thành phẩm', 'Nhân viên kho', 'Đang làm việc', 'K020001'),
  ('NV000012', 'Phạm Quốc Anh', '0910000012', 'anh.pham@feedwms.vn', 'Nhân viên xuất kho thành phẩm', 'Nhân viên kho', 'Đang làm việc', 'K020001'),
  ('NV000013', 'Nguyễn Đức Thịnh', '0910000013', 'thinh.nguyen@feedwms.vn', 'Nhân viên kho phụ gia', 'Nhân viên kho', 'Đang làm việc', 'K030001'),
  ('NV000014', 'Trần Văn Long', '0910000014', 'long.tran@feedwms.vn', 'Nhân viên kho phụ gia', 'Nhân viên kho', 'Đang làm việc', 'K030001'),
  ('NV000015', 'Lê Quốc Cường', '0910000015', 'cuong.le@feedwms.vn', 'Nhân viên kho bao bì', 'Nhân viên kho', 'Đang làm việc', 'K040001'),
  ('NV000016', 'Nguyễn Thành Công', '0910000016', 'cong.nguyen@feedwms.vn', 'Nhân viên kho bao bì', 'Nhân viên kho', 'Đang làm việc', 'K040001'),
  ('NV000017', 'Phạm Minh Quân', '0910000017', 'quan.pham@feedwms.vn', 'Nhân viên điều phối phân phối', 'Nhân viên kho', 'Đang làm việc', 'K050001'),
  ('NV000018', 'Nguyễn Thị Thu Hà', '0910000018', 'ha.nguyen@feedwms.vn', 'Nhân viên QC nguyên liệu', 'Nhân viên QC', 'Đang làm việc', NULL),
  ('NV000019', 'Trần Thị Ngọc Anh', '0910000019', 'anh.tran@feedwms.vn', 'Nhân viên QC thành phẩm', 'Nhân viên QC', 'Đang làm việc', NULL),
  ('NV000020', 'Lê Hoàng Phương', '0910000020', 'phuong.le@feedwms.vn', 'Nhân viên QC phụ gia', 'Nhân viên QC', 'Đang làm việc', NULL),
  ('NV000021', 'Nguyễn Hải Nam', '0988999901', 'nam.kho.loi@example.com', 'Quản lý kho hàng lỗi', 'Quản lý kho', 'Đang làm việc', 'K060001'),
  ('NV000022', 'Trần Thị Hạnh', '0988999902', 'hanh.kho.loi@example.com', 'Nhân viên xử lý hàng lỗi', 'Nhân viên kho', 'Đang làm việc', 'K060001'),
  ('NV000023', 'Lê Quang Huy', '0988999903', 'huy.kho.loi@example.com', 'Nhân viên xuất hàng lỗi', 'Nhân viên kho', 'Đang làm việc', 'K060001');

-- [03/38] TaiKhoan | 23 dong
-- Mỗi nhân viên có đúng 1 tài khoản (1-1), mật khẩu mặc định 123456 (băm Bcrypt), trạng thái Đang hoạt động
INSERT INTO `TaiKhoan` (`maTaiKhoan`, `tenDangNhap`, `matKhau`, `trangThai`, `maNhanVien`, `lanDangNhapCuoi`) VALUES
  ('TK000001', 'admin', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000001', '2026-10-27 08:30:00'),
  ('TK000002', 'giamdoc', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000002', '2026-10-27 09:00:00'),
  ('TK000003', 'qlvanhanh', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000003', '2026-10-27 09:15:00'),
  ('TK000004', 'qlkho01', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000004', '2026-10-27 07:45:00'),
  ('TK000005', 'qlkho02', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000005', '2026-10-27 08:00:00'),
  ('TK000006', 'qlkho03', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000006', '2026-10-27 08:10:00'),
  ('TK000007', 'qlkho04', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000007', '2026-10-27 08:20:00'),
  ('TK000008', 'qlkho05', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000008', '2026-10-27 08:30:00'),
  ('TK000009', 'kho01_nv01', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000009', '2026-10-27 07:30:00'),
  ('TK000010', 'kho01_nv02', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000010', '2026-10-27 07:35:00'),
  ('TK000011', 'kho02_nv01', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000011', '2026-10-27 07:40:00'),
  ('TK000012', 'kho02_nv02', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000012', '2026-10-27 07:45:00'),
  ('TK000013', 'kho03_nv01', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000013', '2026-10-27 07:50:00'),
  ('TK000014', 'kho03_nv02', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000014', '2026-10-27 07:55:00'),
  ('TK000015', 'kho04_nv01', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000015', '2026-10-27 08:00:00'),
  ('TK000016', 'kho04_nv02', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000016', '2026-10-27 08:05:00'),
  ('TK000017', 'kho05_nv01', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000017', '2026-10-27 08:10:00'),
  ('TK000018', 'qc01', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000018', '2026-10-27 08:15:00'),
  ('TK000019', 'qc02', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000019', '2026-10-27 08:20:00'),
  ('TK000020', 'qc03', '$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO', 'Đang hoạt động', 'NV000020', '2026-10-27 08:25:00'),
  ('TK000021', 'qlkho06', '$2y$12$gwuQDCe98cHrZimAxCgF4.XvW8EfFdopcMFEqNeBLaBFeObGMf9h6', 'Đang hoạt động', 'NV000021', '2026-10-27 08:20:00'),
  ('TK000022', 'kho06_nv01', '$2y$12$7SIV2bxE0OWDFhCEU4G0oeFDg51f1/qcQ7nfiLXv/kw3g22vvHKiO', 'Đang hoạt động', 'NV000022', '2026-10-27 08:22:00'),
  ('TK000023', 'kho06_nv02', '$2y$12$NPzg.HweFeO5kp.06Oqk8uf04yqBA5hljS02OeP3lEKGotKhi28Fi', 'Đang hoạt động', 'NV000023', '2026-10-27 08:40:00');

-- [04/38] NhaCungCap | 12 dong
INSERT INTO `NhaCungCap` (`maNCC`, `tenNCC`, `diaChi`, `soDienThoai`, `email`, `maSoThue`, `trangThai`) VALUES
  ('NCC000001', 'Công ty TNHH Cargill Việt Nam', 'Lô 29, KCN Biên Hòa 2, Phường Long Bình Tân, TP. Biên Hòa, Tỉnh Đồng Nai', '02513836525', 'cargill_vietnam@cargill.com', '3600233178', 'Đang giao dịch'),
  ('NCC000002', 'Công ty TNHH Olam Global Agri Việt Nam', 'CCN Kiến Thành, Ấp 3, Xã Long Cang, Huyện Cần Đước, Tỉnh Long An', '02723726768', NULL, '1101991479', 'Đang giao dịch'),
  ('NCC000003', 'Công ty TNHH Thương mại và Chế biến Louis Dreyfus Company Việt Nam', 'Lô A11, KCN Trà Đa, Xã Trà Đa, TP. Pleiku, Tỉnh Gia Lai', '02693735118', NULL, '5900424466', 'Đang giao dịch'),
  ('NCC000004', 'Công ty TNHH Wilmar Marketing CLV', 'Tầng 10, Tòa nhà CornerStone, 16 Phan Chu Trinh, Quận Hoàn Kiếm, TP. Hà Nội', '02437669726', 'info-clv@wilmar.com.vn', '0104128741', 'Đang giao dịch'),
  ('NCC000005', 'Công ty TNHH Nutreco International (Trouw Nutrition Việt Nam)', 'Tầng 6, Alpha Tower, 151-153 Nguyễn Đình Chiểu, Phường Võ Thị Sáu, Quận 3, TP.HCM', '02835262313', 'trouwnutritionvn@nutreco.com', '0302283675', 'Đang giao dịch'),
  ('NCC000006', 'Công ty TNHH Alltech Việt Nam', 'Lô 246/2, Đường 12, KCN Amata, Phường Long Bình, TP. Biên Hòa, Tỉnh Đồng Nai', '02513936521', 'vietnam@alltech.com', '3600840221', 'Đang giao dịch'),
  ('NCC000007', 'Công ty TNHH Evonik Việt Nam', 'Lầu 17, Vincom Center, 72 Lê Thánh Tôn, Phường Bến Nghé, Quận 1, TP.HCM', '02835285631', NULL, '0312135210', 'Đang giao dịch'),
  ('NCC000008', 'Công ty TNHH BASF Việt Nam', 'Tầng 23, Deutsches Haus, 33 Lê Duẩn, Phường Bến Nghé, Quận 1, TP.HCM', '02838243833', NULL, '3700238204', 'Đang giao dịch'),
  ('NCC000009', 'Công ty TNHH Brenntag Việt Nam', '120 Hoàng Hoa Thám, Phường 7, Quận Bình Thạnh, TP.HCM', '02839975050', 'info-vietnam@brenntag-asia.com', '0310474190', 'Đang giao dịch'),
  ('NCC000010', 'Công ty TNHH Bao bì Hương Sen', 'Lô B2, KCN Nguyễn Đức Cảnh, Phường Tiền Phong, TP. Thái Bình, Tỉnh Thái Bình', '02273847367', 'contact@huongsenpackaging.com', '1000341403', 'Đang giao dịch'),
  ('NCC000011', 'Công ty TNHH Thương mại và Dịch vụ Hiếu Linh (PP Woven Bag Vietnam)', 'Km 14, Quốc Lộ 1A, Xã Ngọc Hồi, Huyện Thanh Trì, TP. Hà Nội', '0868883517', 'info@ppwovenbagsvietnam.com', '0101745577', 'Đang giao dịch'),
  ('NCC000012', 'Công ty Cổ phần Nhựa Tân Đại Hưng', '414 Lầu 5, Đường Lũy Bán Bích, Phường Hòa Thạnh, Quận Tân Phú, TP.HCM', '02839737277', 'tandaihung@tandaihungplastic.com', '0302760102', 'Đang giao dịch');

-- [05/38] XuongSanXuat | 3 dong
INSERT INTO `XuongSanXuat` (`maXuong`, `tenXuong`, `diaDiem`, `nguoiPhuTrach`, `soDienThoai`, `trangThai`) VALUES
  ('XSX000001', 'Nhà máy De Heus Bình Dương', 'Lô G_2_CN, KCN Mỹ Phước, Phường Mỹ Phước, TP. Bến Cát, Tỉnh Bình Dương', NULL, '02743558380', 'Đang hoạt động'),
  ('XSX000002', 'Nhà máy De Heus Đồng Nai', 'Lô F1, F2, F7, F8, KCN Dầu Giây, Xã Dầu Giây, Huyện Thống Nhất, Tỉnh Đồng Nai', NULL, '02513772159', 'Đang hoạt động'),
  ('XSX000003', 'Nhà máy De Heus Premix Đồng Nai', 'Đường số 4, KCN Sông Mây, Xã Bình Minh, Huyện Trảng Bom, Tỉnh Đồng Nai', NULL, '02513772300', 'Đang hoạt động');

-- [06/38] HangHoa | 120 dong
-- 5 loại hàng hóa chuẩn nghiệp vụ Feed WMS: 36 NguyenLieu, 30 ThanhPham, 18 BanThanhPham, 18 BaoBi, 18 PhuGia
INSERT INTO `HangHoa` (`maHangHoa`, `tenHangHoa`, `loaiHangHoa`, `donViTinhChuan`, `heSoQuyDoi`, `moTa`, `dieuKienBaoQuan`, `hanSuDungTieuChuanNgay`, `trangThai`) VALUES
  ('HH01000001', 'Ngô hạt vàng', 'Nguyên liệu', 'kg', 1, 'Ngô vàng nguyên hạt dùng phối trộn thức ăn chăn nuôi, độ ẩm tiêu chuẩn <= 14%', 'Silo hoặc kho khô ráo, thông thoáng, chống ẩm mốc', 180, 'Đang kinh doanh'),
  ('HH01000002', 'Cám gạo', 'Nguyên liệu', 'kg', 1, 'Cám gạo giàu chất xơ, vitamin và khoáng chất, độ ẩm <= 12%', 'Để nơi khô ráo, tránh ánh nắng trực tiếp và độ ẩm cao', 120, 'Đang kinh doanh'),
  ('HH01000003', 'Tấm gạo', 'Nguyên liệu', 'kg', 1, 'Tấm gạo sạch nguồn tinh bột dễ tiêu hóa cho gia súc, gia cầm', 'Khô thoáng, kiểm soát côn trùng định kỳ', 180, 'Đang kinh doanh'),
  ('HH01000004', 'Bột mì', 'Nguyên liệu', 'kg', 1, 'Bột mì công nghiệp cung cấp năng lượng và tăng độ kết dính viên thức ăn', 'Khô mát, nhiệt độ dưới 30°C, tránh ẩm ướt', 180, 'Đang kinh doanh'),
  ('HH01000005', 'Sắn lát khô', 'Nguyên liệu', 'kg', 1, 'Sắn lát phơi sấy khô giàu tinh bột, cung cấp năng lượng thô', 'Kho thông gió tự nhiên, chống ẩm mốc', 180, 'Đang kinh doanh'),
  ('HH01000006', 'Bột sắn', 'Nguyên liệu', 'kg', 1, 'Bột củ sắn nghiền mịn dùng làm chất kết dính và tạo năng lượng', 'Bảo quản nơi khô ráo, tránh ánh nắng và ẩm ướt', 180, 'Đang kinh doanh'),
  ('HH01000007', 'Khô đậu tương', 'Nguyên liệu', 'kg', 1, 'Khô dầu đậu tương ép trích ly giàu protein thực vật, độ đạm >= 46%', 'Kho thoáng khí, để trên pallet cách mặt sàn tối thiểu 15cm', 180, 'Đang kinh doanh'),
  ('HH01000008', 'Khô cải dầu', 'Nguyên liệu', 'kg', 1, 'Bã hạt cải dầu sau trích ly giàu protein và khoáng chất, đạm 36-38%', 'Kho râm mát, khô ráo, thông gió tốt', 180, 'Đang kinh doanh'),
  ('HH01000009', 'Khô hướng dương', 'Nguyên liệu', 'kg', 1, 'Bã khô hạt hướng dương bổ sung đạm và chất xơ tiêu hóa cho gia súc', 'Nơi khô thoáng, chống ẩm mốc và côn trùng', 180, 'Đang kinh doanh'),
  ('HH01000010', 'Bột cá', 'Nguyên liệu', 'kg', 1, 'Bột cá biển sấy khô giàu protein và axit amin thiết yếu, độ đạm >= 60%', 'Kho mát 20-25°C, kín gió, tránh nắng trực tiếp', 120, 'Đang kinh doanh'),
  ('HH01000011', 'Bột thịt xương', 'Nguyên liệu', 'kg', 1, 'Bột đạm động vật bổ sung canxi, phospho và protein, đạm >= 50%', 'Kho khô ráo, thoáng khí, kiểm soát động vật hại', 120, 'Đang kinh doanh'),
  ('HH01000012', 'Bột phụ phẩm gia cầm', 'Nguyên liệu', 'kg', 1, 'Bột chế biến từ phụ phẩm gia cầm giàu đạm và năng lượng, đạm >= 60%', 'Kho mát, che chắn kỹ, tránh ẩm mốc', 120, 'Đang kinh doanh'),
  ('HH01000013', 'Dầu đậu nành', 'Nguyên liệu', 'kg', 1, 'Dầu thực vật thô từ hạt đậu nành bổ sung lipid và năng lượng', 'Bồn chuyên dụng hoặc phuy kín, tránh ánh nắng và oxy hóa', 240, 'Đang kinh doanh'),
  ('HH01000014', 'Dầu cọ', 'Nguyên liệu', 'kg', 1, 'Dầu cọ thô giàu axit béo bổ sung năng lượng cao trong khẩu phần', 'Bồn ủ ấm chuyên dụng hoặc phuy kín, nhiệt độ thích hợp', 240, 'Đang kinh doanh'),
  ('HH01000015', 'Tinh bột bắp', 'Nguyên liệu', 'kg', 1, 'Tinh bột bắp tinh khiết cung cấp năng lượng tiêu hóa nhanh', 'Kho khô ráo, kê pallet, chống ẩm mốc', 365, 'Đang kinh doanh'),
  ('HH01000016', 'Bột đá vôi', 'Nguyên liệu', 'kg', 1, 'Canxi cacbonat tự nhiên nghiền mịn bổ sung canxi cho vật nuôi', 'Nơi khô ráo, kê cao trên pallet, tránh dột nước', 730, 'Đang kinh doanh'),
  ('HH01000017', 'Dicalcium phosphate', 'Nguyên liệu', 'kg', 1, 'Khoáng vô cơ bổ sung đồng thời canxi và phospho hữu dụng cao', 'Kho khô thoáng, tránh ẩm ướt vón cục', 730, 'Đang kinh doanh'),
  ('HH01000018', 'Muối công nghiệp', 'Nguyên liệu', 'kg', 1, 'Natri clorua tinh khiết dùng cân bằng điện giải và vị giác cho vật nuôi', 'Kho khô ráo tuyệt đối, kê pallet kín, chống chảy nước', 730, 'Đang kinh doanh'),
  ('HH01000019', 'Lúa mì hạt', 'Nguyên liệu', 'kg', 1, 'Hạt lúa mì nguyên cám nhập khẩu giàu năng lượng và protein thực vật', 'Silo chứa hoặc kho khô mát, thông gió chống sâu mọt', 180, 'Đang kinh doanh'),
  ('HH01000020', 'Cám mì', 'Nguyên liệu', 'kg', 1, 'Phụ phẩm vỏ cám lúa mì giàu chất xơ tiêu hóa cho gia súc', 'Để nơi khô ráo, kê pallet cách sàn tối thiểu 15cm', 150, 'Đang kinh doanh'),
  ('HH01000021', 'Khô đậu phộng', 'Nguyên liệu', 'kg', 1, 'Bã ép hạt lạc giàu đạm thực vật và axit béo chưa no, đạm >= 45%', 'Kho thoáng khí, tránh ẩm mốc sinh độc tố aflatoxin', 120, 'Đang kinh doanh'),
  ('HH01000022', 'Khô dừa', 'Nguyên liệu', 'kg', 1, 'Cơm dừa sau trích ly dầu bổ sung xơ và chất béo thơm ngon cho bò thịt', 'Kho khô ráo, che chắn côn trùng và động vật gặm nhấm', 180, 'Đang kinh doanh'),
  ('HH01000023', 'Bột huyết', 'Nguyên liệu', 'kg', 1, 'Máu động vật sấy phun chân không giàu lysine và protein cao cấp, đạm >= 80%', 'Kho mát < 25°C, bao bì ép kín tránh hút ẩm', 180, 'Đang kinh doanh'),
  ('HH01000024', 'Bột lông vũ', 'Nguyên liệu', 'kg', 1, 'Lông gia cầm thủy phân áp suất cao giàu cystine và protein đậm đặc', 'Khô ráo, bao bì buộc kín chống ẩm và bốc mùi', 180, 'Đang kinh doanh'),
  ('HH01000025', 'Bột xương', 'Nguyên liệu', 'kg', 1, 'Xương động vật hấp sấy nghiền mịn bổ sung canxi và phospho tự nhiên', 'Kho khô thoáng, kê pallet ngăn nắp', 365, 'Đang kinh doanh'),
  ('HH01000026', 'Dầu cá', 'Nguyên liệu', 'kg', 1, 'Dầu cá biển nguyên chất giàu Omega-3, EPA, DHA tăng năng lượng khẩu phần', 'Bồn chuyên dụng hoặc phuy kín, tránh ánh nắng trực tiếp', 180, 'Đang kinh doanh'),
  ('HH01000027', 'Mật rỉ đường', 'Nguyên liệu', 'kg', 1, 'Phụ phẩm mía đường dạng lỏng đậm đặc tạo vị ngọt và tăng độ kết dính viên', 'Bồn chứa composite hoặc phuy kín, tránh nước mưa', 365, 'Đang kinh doanh'),
  ('HH01000028', 'Bột gluten bắp', 'Nguyên liệu', 'kg', 1, 'Protein ngô cô đặc giàu methionine và sắc tố vàng tự nhiên, đạm >= 60%', 'Kho thoáng khí, trên pallet khô ráo', 180, 'Đang kinh doanh'),
  ('HH01000029', 'Khô DDGS', 'Nguyên liệu', 'kg', 1, 'Bã hèm rượu khô sau lên men ngũ cốc giàu đạm, xơ tiêu hóa và nấm men', 'Kho thông gió tốt, kiểm tra chống tự bốc nóng', 180, 'Đang kinh doanh'),
  ('HH01000030', 'Đậu nành nguyên hạt', 'Nguyên liệu', 'kg', 1, 'Hạt đậu nành thô giàu protein và chất béo tự nhiên dùng ép đùn nhiệt', 'Kho silo khô ráo, kiểm soát độ ẩm <= 13%', 180, 'Đang kinh doanh'),
  ('HH01000031', 'Khô đậu tương lên men', 'Nguyên liệu', 'kg', 1, 'Bột đậu nành lên men vi sinh phân cắt kháng dinh dưỡng, đạm tiêu hóa cao', 'Kho mát sạch, bao bì kín chống ẩm mốc', 180, 'Đang kinh doanh'),
  ('HH01000032', 'Bột gluten mì', 'Nguyên liệu', 'kg', 1, 'Đạm lúa mì tinh chế có tính đàn hồi cao, làm chất kết dính thức ăn thủy sản', 'Kho khô thoáng mát, tránh ẩm ướt', 365, 'Đang kinh doanh'),
  ('HH01000033', 'Bột huyết tương', 'Nguyên liệu', 'kg', 1, 'Huyết tương sấy phun giàu kháng thể tự nhiên immunoglobulin cho heo con', 'Kho mát 18-22°C, bao màng nhôm kín', 180, 'Đang kinh doanh'),
  ('HH01000034', 'Bột vỏ tôm', 'Nguyên liệu', 'kg', 1, 'Vỏ phụ phẩm tôm sấy khô giàu chitin, đạm và chất dẫn dụ bắt mồi cho thủy sản', 'Kho khô thoáng, tránh ẩm thấp', 180, 'Đang kinh doanh'),
  ('HH01000035', 'Dầu cám gạo', 'Nguyên liệu', 'kg', 1, 'Dầu thực vật trích ly từ cám gạo giàu gamma-oryzanol và axit béo thiết yếu', 'Bồn kín hoặc phuy tiêu chuẩn, nhiệt độ thường', 240, 'Đang kinh doanh'),
  ('HH01000036', 'Bột đá phosphate', 'Nguyên liệu', 'kg', 1, 'Khoáng phosphate tự nhiên nghiền mịn cung cấp phospho và canxi vô cơ bền vững', 'Kho khô ráo, kê pallet, tránh dột nước', 730, 'Đang kinh doanh'),
  ('HH02000001', 'Thức ăn heo con tập ăn', 'Thành phẩm', 'kg', 20, 'Thức ăn dạng hạt xốp dễ tiêu hóa cho heo con từ 7 ngày tuổi đến cai sữa, bao 20 kg', 'Kho mát sạch, để trên pallet, tránh ẩm ướt', 90, 'Đang kinh doanh'),
  ('HH02000002', 'Thức ăn heo con sau cai sữa', 'Thành phẩm', 'kg', 25, 'Thức ăn hỗn hợp giàu kháng thể và men tiêu hóa cho heo con sau cai sữa, bao 25 kg', 'Kho thông thoáng, khô ráo, tránh ánh nắng trực tiếp', 90, 'Đang kinh doanh'),
  ('HH02000003', 'Thức ăn heo thịt giai đoạn đầu', 'Thành phẩm', 'kg', 25, 'Thức ăn dạng viên cân đối dinh dưỡng giúp heo tăng trưởng khung xương, bao 25 kg', 'Khô ráo, thoáng mát, xếp tối đa 10 lớp bao', 90, 'Đang kinh doanh'),
  ('HH02000004', 'Thức ăn heo thịt giai đoạn cuối', 'Thành phẩm', 'kg', 25, 'Thức ăn dạng viên tăng tỷ lệ nạc và tối ưu hệ số FCR trước xuất chuồng, bao 25 kg', 'Nơi khô ráo, thoáng mát, chống chuột bọ xâm nhập', 90, 'Đang kinh doanh'),
  ('HH02000005', 'Thức ăn heo nái mang thai', 'Thành phẩm', 'kg', 25, 'Thức ăn dạng viên kiểm soát năng lượng duy trì thể trạng nái chửa, bao 25 kg', 'Khô ráo, thông thoáng, kê cách tường 30cm', 90, 'Đang kinh doanh'),
  ('HH02000006', 'Thức ăn heo nái nuôi con', 'Thành phẩm', 'kg', 25, 'Thức ăn giàu năng lượng và protein kích thích tiết sữa nuôi con, bao 25 kg', 'Kho sạch sẽ, thoáng mát, tránh ẩm mốc', 90, 'Đang kinh doanh'),
  ('HH02000007', 'Thức ăn gà thịt giai đoạn đầu', 'Thành phẩm', 'kg', 25, 'Thức ăn dạng mảnh dinh dưỡng cao cho gà con từ 1 đến 21 ngày tuổi, bao 25 kg', 'Kho khô ráo, thoáng khí, kiểm soát độ ẩm', 90, 'Đang kinh doanh'),
  ('HH02000008', 'Thức ăn gà thịt giai đoạn cuối', 'Thành phẩm', 'kg', 25, 'Thức ăn viên tối ưu tăng trọng, tạo màu lông và thịt săn chắc, bao 25 kg', 'Nơi râm mát, khô thoáng, tránh mưa dột', 90, 'Đang kinh doanh'),
  ('HH02000009', 'Thức ăn gà đẻ', 'Thành phẩm', 'kg', 25, 'Thức ăn viên tăng cường canxi và vi khoáng giúp vỏ trứng dày, bao 25 kg', 'Kho mát mẻ, khô ráo, kiểm soát ẩm <= 75%', 90, 'Đang kinh doanh'),
  ('HH02000010', 'Thức ăn vịt thịt', 'Thành phẩm', 'kg', 25, 'Thức ăn viên ép đùn kích thích tiêu hóa tăng trọng nhanh cho vịt thịt, bao 25 kg', 'Bảo quản nơi khô ráo, bao bì kín chống hút ẩm', 90, 'Đang kinh doanh'),
  ('HH02000011', 'Thức ăn vịt đẻ', 'Thành phẩm', 'kg', 25, 'Thức ăn viên kéo dài chu kỳ khai thác và duy trì tỷ lệ đẻ cao, bao 25 kg', 'Thông thoáng, khô ráo, cách ly động vật hại', 90, 'Đang kinh doanh'),
  ('HH02000012', 'Thức ăn bò sữa', 'Thành phẩm', 'kg', 40, 'Thức ăn viên giàu xơ tiêu hóa và khoáng kích thích tuyến sữa cao sản, bao 40 kg', 'Sạch sẽ, không mùi lạ, bảo quản trên pallet', 120, 'Đang kinh doanh'),
  ('HH02000013', 'Thức ăn bò thịt', 'Thành phẩm', 'kg', 40, 'Thức ăn viên vỗ béo tăng cơ bắp nhanh cho bò thịt xuất chuồng, bao 40 kg', 'Kho khô ráo, sàn kê pallet, thoáng mát', 120, 'Đang kinh doanh'),
  ('HH02000014', 'Thức ăn cá tra', 'Thành phẩm', 'kg', 25, 'Thức ăn viên nổi 28% đạm chuyên dụng nuôi cá tra, basa xuất khẩu, bao 25 kg', 'Thoáng mát, bao xếp gọn gàng trên pallet', 90, 'Đang kinh doanh'),
  ('HH02000015', 'Thức ăn cá rô phi', 'Thành phẩm', 'kg', 25, 'Thức ăn viên nổi cân đối đạm và lipid cho cá rô phi, diêu hồng, bao 25 kg', 'Nơi khô mát, tránh nắng mưa trực tiếp', 90, 'Đang kinh doanh'),
  ('HH02000016', 'Thức ăn heo thịt tăng trưởng', 'Thành phẩm', 'kg', 25, 'Thức ăn viên dinh dưỡng cân bằng cho heo thịt giai đoạn phát triển trọng lượng 30-60kg, bao 25 kg', 'Kho thoáng mát, kê trên pallet gỗ/nhựa', 90, 'Đang kinh doanh'),
  ('HH02000017', 'Thức ăn heo nái hậu bị', 'Thành phẩm', 'kg', 25, 'Thức ăn chuyên biệt giúp nái hậu bị phát triển cơ quan sinh sản và thể trạng tốt, bao 25 kg', 'Nơi khô ráo, thoáng mát, tránh ẩm', 90, 'Đang kinh doanh'),
  ('HH02000018', 'Thức ăn heo đực giống', 'Thành phẩm', 'kg', 25, 'Thức ăn bổ sung kẽm hữu cơ và selen nâng cao chất lượng tinh dịch heo đực giống, bao 25 kg', 'Kho sạch sẽ, thoáng gió, kiểm soát nhiệt độ', 90, 'Đang kinh doanh'),
  ('HH02000019', 'Thức ăn gà thịt tăng trưởng', 'Thành phẩm', 'kg', 25, 'Thức ăn viên kích cỡ chuẩn cho gà thịt giai đoạn tăng trọng từ 22 đến 42 ngày tuổi, bao 25 kg', 'Nơi khô thoáng, chống chuột bọ xâm nhập', 90, 'Đang kinh doanh'),
  ('HH02000020', 'Thức ăn gà hậu bị', 'Thành phẩm', 'kg', 25, 'Thức ăn khống chế thể trọng giúp gà hậu bị đồng đều và thành thục sinh dục đúng tuổi, bao 25 kg', 'Khô ráo, kê pallet cách tường 30cm', 90, 'Đang kinh doanh'),
  ('HH02000021', 'Thức ăn gà giống', 'Thành phẩm', 'kg', 25, 'Thức ăn tăng cường vitamin E và khoáng chelate nâng cao tỷ lệ phôi và ấp nở, bao 25 kg', 'Kho râm mát, khô ráo, bao bì kín', 90, 'Đang kinh doanh'),
  ('HH02000022', 'Thức ăn vịt con', 'Thành phẩm', 'kg', 25, 'Thức ăn mảnh nhỏ giàu đạm tiêu hóa cao cho vịt con từ 1 đến 14 ngày tuổi, bao 25 kg', 'Kho sạch mát, chống ẩm mốc', 90, 'Đang kinh doanh'),
  ('HH02000023', 'Thức ăn bò bê', 'Thành phẩm', 'kg', 40, 'Thức ăn hỗn hợp tập ăn kích thích dạ cỏ phát triển sớm cho bê con sau cai sữa, bao 40 kg', 'Nơi cao ráo, kê pallet, tránh nước dột', 120, 'Đang kinh doanh'),
  ('HH02000024', 'Thức ăn tôm thẻ chân trắng', 'Thành phẩm', 'kg', 20, 'Thức ăn viên chìm độ bền nước cao, đạm 38% cho tôm thẻ nuôi thâm canh, bao 20 kg', 'Kho mát < 25°C, bao bì ép màng chống ẩm', 90, 'Đang kinh doanh'),
  ('HH02000025', 'Thức ăn cá rô phi tăng trưởng', 'Thành phẩm', 'kg', 25, 'Thức ăn viên nổi tăng trọng nhanh, giảm mỡ nội tạng cho cá rô phi nuôi thương phẩm, bao 25 kg', 'Khô ráo, thoáng mát, bao bì kín', 90, 'Đang kinh doanh'),
  ('HH02000026', 'Thức ăn heo con cai sữa', 'Thành phẩm', 'kg', 20, 'Thức ăn hạt vi viên giàu đạm huyết tương phòng ngừa tiêu chảy heo con mới tách mẹ, bao 20 kg', 'Kho mát sạch, phòng chống gặm nhấm', 90, 'Đang kinh doanh'),
  ('HH02000027', 'Thức ăn gà thịt siêu trọng', 'Thành phẩm', 'kg', 25, 'Thức ăn viên năng lượng cao rút ngắn thời gian nuôi xuất chuồng cho gà thịt công nghiệp, bao 25 kg', 'Kho thoáng khí, tránh ẩm', 90, 'Đang kinh doanh'),
  ('HH02000028', 'Thức ăn vịt thịt tăng trưởng', 'Thành phẩm', 'kg', 25, 'Thức ăn viên nổi cỡ vừa tối ưu hóa chỉ số FCR cho vịt thịt giai đoạn vỗ béo, bao 25 kg', 'Nơi khô thoáng, xếp gọn trên pallet', 90, 'Đang kinh doanh'),
  ('HH02000029', 'Thức ăn bò sữa tiết sữa', 'Thành phẩm', 'kg', 40, 'Thức ăn viên đậm đặc cân bằng đạm thoát qua dạ cỏ tăng sản lượng sữa hàng ngày, bao 40 kg', 'Khô thoáng, tránh nắng mưa trực tiếp', 120, 'Đang kinh doanh'),
  ('HH02000030', 'Thức ăn tôm thẻ tăng trưởng', 'Thành phẩm', 'kg', 20, 'Thức ăn viên chìm kích thước 1.4-1.8mm giàu phospholipid thúc đẩy tôm lột xác, bao 20 kg', 'Kho lạnh mát, bảo quản tiêu chuẩn thủy sản', 90, 'Đang kinh doanh'),
  ('HH03000001', 'Hỗn hợp sau cân', 'Bán thành phẩm', 'kg', 1, 'Nguyên liệu thô sau cân định lượng mẻ trộn thuộc dây chuyền thức ăn gia súc, gia cầm', 'Thùng trung gian hoặc silo đệm trong ca làm việc', 15, 'Đang kinh doanh'),
  ('HH03000002', 'Hỗn hợp ngũ cốc sau nghiền', 'Bán thành phẩm', 'kg', 1, 'Bắp, tấm, cám sau máy nghiền búa thô thuộc dây chuyền thức ăn gia súc, gia cầm', 'Silo đệm kín, chống đọng ẩm và bụi mịn', 15, 'Đang kinh doanh'),
  ('HH03000003', 'Hỗn hợp đạm sau nghiền', 'Bán thành phẩm', 'kg', 1, 'Khô đậu tương, bột cá, bột thịt nghiền tơi xốp thuộc dây chuyền thức ăn gia súc, gia cầm', 'Silo trung gian phân xưởng, nhiệt độ bình thường', 15, 'Đang kinh doanh'),
  ('HH03000004', 'Hỗn hợp sau phối trộn', 'Bán thành phẩm', 'kg', 1, 'Hỗn hợp nguyên liệu và vi lượng sau máy trộn mẻ trục ngang thuộc dây chuyền thức ăn gia súc, gia cầm', 'Phễu cấp liệu máy ép viên, chuyển tiếp liên tục', 15, 'Đang kinh doanh'),
  ('HH03000005', 'Hỗn hợp premix nền', 'Bán thành phẩm', 'kg', 1, 'Hỗn hợp basemix vi khoáng phối trộn sơ bộ thuộc dây chuyền thức ăn gia súc, gia cầm', 'Thùng inox hoặc bao kín, kho khô mát tránh biến tính', 30, 'Đang kinh doanh'),
  ('HH03000006', 'Hỗn hợp trước ép viên', 'Bán thành phẩm', 'kg', 1, 'Bột phối trộn qua buồng điều hòa nhiệt hơi nước trước ép khuôn thuộc dây chuyền thức ăn gia súc, gia cầm', 'Buồng nạp máy ép viên, chuyển tiếp tức thời', 7, 'Đang kinh doanh'),
  ('HH03000007', 'Thức ăn viên sau ép', 'Bán thành phẩm', 'kg', 1, 'Viên cám ép qua khuôn nén cơ học còn nóng ẩm thuộc dây chuyền thức ăn gia súc, gia cầm', 'Băng tải chịu nhiệt chuyển tiếp buồng làm mát', 7, 'Đang kinh doanh'),
  ('HH03000008', 'Thức ăn viên sau sấy', 'Bán thành phẩm', 'kg', 1, 'Viên cám qua buồng sấy giảm ẩm an toàn thuộc dây chuyền thức ăn gia súc, gia cầm', 'Chuyền dẫn băng tải sang buồng làm nguội', 7, 'Đang kinh doanh'),
  ('HH03000009', 'Thức ăn viên sau làm nguội', 'Bán thành phẩm', 'kg', 1, 'Viên thức ăn hạ nhiệt qua tháp làm mát đứng trước khi đóng bao thuộc dây chuyền thức ăn gia súc, gia cầm', 'Silo thành phẩm chờ đóng bao, khô thoáng', 15, 'Đang kinh doanh'),
  ('HH03000010', 'Hỗn hợp sau định lượng', 'Bán thành phẩm', 'kg', 1, 'Mẻ phối liệu cân tự động độ chính xác cao thuộc dây chuyền thức ăn thủy sản', 'Thùng cân định lượng tự động trong phân xưởng', 15, 'Đang kinh doanh'),
  ('HH03000011', 'Hỗn hợp sau nghiền mịn', 'Bán thành phẩm', 'kg', 1, 'Bột nghiền siêu mịn sàng 0.5mm đạt độ mịn cao thuộc dây chuyền thức ăn thủy sản', 'Silo đệm khí động học kín chống hút ẩm', 15, 'Đang kinh doanh'),
  ('HH03000012', 'Hỗn hợp sau phối trộn', 'Bán thành phẩm', 'kg', 1, 'Hỗn hợp sau máy trộn trục đôi chuyên dụng trước khi ép đùn thuộc dây chuyền thức ăn thủy sản', 'Phễu trung chuyển nạp máy ép đùn mở rộng', 15, 'Đang kinh doanh'),
  ('HH03000013', 'Hỗn hợp trước ép viên', 'Bán thành phẩm', 'kg', 1, 'Bột sau tiền điều nhiệt áp suất hơi nạp đầu ép đùn extruder thuộc dây chuyền thức ăn thủy sản', 'Phễu cấp liệu liên tục đầu máy ép đùn', 7, 'Đang kinh doanh'),
  ('HH03000014', 'Thức ăn viên sau ép', 'Bán thành phẩm', 'kg', 1, 'Viên cám sau công nghệ ép đùn giãn nở cắt khuôn tốc độ cao thuộc dây chuyền thức ăn thủy sản', 'Hệ thống vận chuyển khí động học sang buồng sấy', 7, 'Đang kinh doanh'),
  ('HH03000015', 'Thức ăn viên sau sấy', 'Bán thành phẩm', 'kg', 1, 'Viên cám sau hệ thống sấy tầng sôi đa tầng kiểm soát độ ẩm thuộc dây chuyền thức ăn thủy sản', 'Băng tải dẫn sang máy phủ áo chân không', 7, 'Đang kinh doanh'),
  ('HH03000016', 'Hỗn hợp sau trộn vi lượng', 'Bán thành phẩm', 'kg', 1, 'Hỗn hợp phụ gia, khoáng, enzyme bổ sung chuyên biệt thuộc dây chuyền thức ăn thủy sản', 'Thùng chứa chuyên dụng phòng pha chế vi lượng', 30, 'Đang kinh doanh'),
  ('HH03000017', 'Thức ăn viên sau làm nguội', 'Bán thành phẩm', 'kg', 1, 'Viên cám sau tháp làm mát ngược chiều ổn định cấu trúc viên thuộc dây chuyền thức ăn thủy sản', 'Phễu trung gian trước công đoạn phủ màng bọc', 15, 'Đang kinh doanh'),
  ('HH03000018', 'Thức ăn viên sau phủ áo', 'Bán thành phẩm', 'kg', 1, 'Viên thức ăn sau công nghệ phủ áo chân không dầu cá và chất dẫn dụ thuộc dây chuyền thủy sản', 'Silo chờ đóng gói bao bì thành phẩm', 15, 'Đang kinh doanh'),
  ('HH04000001', 'Bao PP dệt 25 kg', 'Bao bì', 'kg', 0.12, 'Vỏ bao PP dệt tải trọng 25 kg dùng đóng gói thức ăn gia súc gia cầm (vỏ ~0.12 kg/bao)', 'Kê pallet gọn gàng, tránh ánh nắng và nguồn nhiệt', NULL, 'Đang kinh doanh'),
  ('HH04000002', 'Bao PP dệt 40 kg', 'Bao bì', 'kg', 0.65, 'Vỏ bao PP dệt chịu tải 40 kg đóng gói cám bò và cá tra (định mức ~0.65 kg/đơn vị)', 'Khô ráo, che chắn bụi bẩn và tia UV', NULL, 'Đang kinh doanh'),
  ('HH04000003', 'Bao BOPP in màng', 'Bao bì', 'kg', 0.15, 'Vỏ bao màng phức hợp BOPP in ống đồng cao cấp chống ẩm (vỏ ~0.15 kg/bao)', 'Nơi khô ráo, tránh vật sắc nhọn và đè nén quá tải', NULL, 'Đang kinh doanh'),
  ('HH04000004', 'Bao jumbo', 'Bao bì', 'kg', 2.5, 'Bao Jumbo FIBC 4 quai nâng miệng nạp đáy xả tải trọng 1000 kg (vỏ ~2.50 kg/bao)', 'Xếp ngay ngắn trên kệ, tránh dính dầu mỡ hóa chất', NULL, 'Đang kinh doanh'),
  ('HH04000005', 'Bao PE lót trong', 'Bao bì', 'kg', 0.05, 'Túi nilon PE dẻo dùng lót trong bao 25 kg ngăn ẩm và chống bay mùi (vỏ ~0.05 kg/bao)', 'Bọc kín, tránh bụi bẩn và nơi có nhiệt độ cao', NULL, 'Đang kinh doanh'),
  ('HH04000006', 'Bao ghép màng nhiều lớp', 'Bao bì', 'kg', 0.2, 'Bao phức hợp màng nhôm giấy nhiều lớp bảo quản premix và phụ gia (vỏ ~0.20 kg/bao)', 'Khô ráo tuyệt đối, kê trên pallet nhựa', NULL, 'Đang kinh doanh'),
  ('HH04000007', 'Thùng carton 5 lớp nhỏ', 'Bao bì', 'kg', 0.4, 'Thùng carton 5 lớp sóng BC cỡ nhỏ đóng gói hộp phụ gia (vỏ ~0.40 kg/thùng)', 'Kho khô ráo, che chắn chống ẩm và dột nước', NULL, 'Đang kinh doanh'),
  ('HH04000008', 'Thùng carton 5 lớp vừa', 'Bao bì', 'kg', 0.65, 'Thùng carton 5 lớp sóng cỡ trung đựng chai lọ premix vi lượng (vỏ ~0.65 kg/thùng)', 'Kho thoáng mát, xếp không quá 5 lớp thùng', NULL, 'Đang kinh doanh'),
  ('HH04000009', 'Thùng carton 5 lớp lớn', 'Bao bì', 'kg', 0.9, 'Thùng carton 5 lớp cỡ lớn chịu lực cao dùng đóng gói tổng hợp (vỏ ~0.90 kg/thùng)', 'Nơi cao ráo, cách sàn 15cm, PCCC nghiêm ngặt', NULL, 'Đang kinh doanh'),
  ('HH04000010', 'Bao PP dệt 10 kg', 'Bao bì', 'kg', 0.08, 'Vỏ bao PP dệt tải trọng 10 kg dùng đóng gói thức ăn đậm đặc, con giống (vỏ ~0.08 kg/bao)', 'Xếp gọn gàng trên kệ pallet, tránh xa nguồn nhiệt', NULL, 'Đang kinh doanh'),
  ('HH04000011', 'Bao PP dệt 50 kg', 'Bao bì', 'kg', 0.18, 'Vỏ bao PP dệt khổ lớn chịu tải 50 kg đóng gói nguyên liệu thô và cám bò (vỏ ~0.18 kg/bao)', 'Kho khô ráo thoáng mát, chống bụi bẩn', NULL, 'Đang kinh doanh'),
  ('HH04000012', 'Bao BOPP ghép màng', 'Bao bì', 'kg', 0.16, 'Vỏ bao phức hợp ghép màng bóng BOPP chất lượng cao chống thẩm thấu (vỏ ~0.16 kg/bao)', 'Nơi râm mát, tránh ánh nắng chiếu trực tiếp', NULL, 'Đang kinh doanh'),
  ('HH04000013', 'Bao PE lót trong', 'Bao bì', 'kg', 0.09, 'Túi nilon PE lót trong khổ lớn dùng cho bao 40–50 kg ngăn ẩm và chống rò rỉ (vỏ ~0.09 kg/bao)', 'Bọc kín trong túi bảo hộ, tránh bụi bặm', NULL, 'Đang kinh doanh'),
  ('HH04000014', 'Thùng carton 3 lớp', 'Bao bì', 'kg', 0.3, 'Thùng carton sóng 3 lớp trọng lượng nhẹ dùng đóng gói vật tư phụ gia nhỏ (vỏ ~0.30 kg/thùng)', 'Kho khô ráo tuyệt đối, kê cao cách mặt sàn', NULL, 'Đang kinh doanh'),
  ('HH04000015', 'Màng PE quấn pallet', 'Bao bì', 'kg', 3, 'Cuộn màng nhựa căng PE dẻo quấn cố định khối hàng pallet chống ẩm bụi (~3.0 kg/cuộn)', 'Kho râm mát, dựng đứng hoặc xếp ngang giá kệ', NULL, 'Đang kinh doanh'),
  ('HH04000016', 'Bao PP tráng PE', 'Bao bì', 'kg', 0.22, 'Vỏ bao vải PP dệt phủ một lớp tráng keo PE tăng cường chống rách và ẩm (vỏ ~0.22 kg/bao)', 'Nơi khô thoáng, xếp ngay ngắn trên kệ kho', NULL, 'Đang kinh doanh'),
  ('HH04000017', 'Bao giấy nhiều lớp', 'Bao bì', 'kg', 0.35, 'Bao giấy Kraft tự nhiên 3-4 lớp thân thiện môi trường đóng gói premix (vỏ ~0.35 kg/bao)', 'Kho khô ráo tuyệt đối, chống ẩm ướt dột nước', NULL, 'Đang kinh doanh'),
  ('HH04000018', 'Chỉ may bao', 'Bao bì', 'kg', 1, 'Chỉ may công nghiệp dùng đóng miệng bao thức ăn chăn nuôi', 'Nơi khô ráo, sạch sẽ, tránh ẩm và bụi bẩn', NULL, 'Đang kinh doanh'),
  ('HH05000001', 'Premix vitamin heo', 'Phụ gia', 'kg', 25, 'Hỗn hợp vi khoáng và vitamin thiết yếu cho heo các giai đoạn (bao 25 kg)', 'Kho mát < 25°C, tránh ánh sáng trực tiếp, chống ẩm', 180, 'Đang kinh doanh'),
  ('HH05000002', 'Premix vitamin gia cầm', 'Phụ gia', 'kg', 5, 'Hỗn hợp vitamin và khoáng hòa tan chuyên biệt cho gà vịt (thùng 5 kg)', 'Kho lạnh mát 15-22°C, đậy kín sau khi sử dụng', 180, 'Đang kinh doanh'),
  ('HH05000003', 'Premix vitamin thủy sản', 'Phụ gia', 'kg', 25, 'Hỗn hợp vi lượng bền trong nước cho cá tra và tôm (bao 25 kg)', 'Kho mát, đậy kín bao bì tránh hút ẩm', 180, 'Đang kinh doanh'),
  ('HH05000004', 'Lysine', 'Phụ gia', 'kg', 25, 'L-Lysine HCl 98.5% axit amin thiết yếu tổng hợp cân bằng đạm (bao 25 kg)', 'Râm mát, kín khí, tránh không khí ẩm gây vón', 730, 'Đang kinh doanh'),
  ('HH05000005', 'Methionine', 'Phụ gia', 'kg', 25, 'DL-Methionine 99% axit amin gốc lưu huỳnh kích thích tăng trọng (bao 25 kg)', 'Khô ráo, thoáng khí, nhiệt độ phòng tiêu chuẩn', 730, 'Đang kinh doanh'),
  ('HH05000006', 'Enzyme phytase', 'Phụ gia', 'kg', 25, 'Enzyme sinh học giải phóng phospho hữu cơ từ thực vật, tăng hấp thu (bao 25 kg)', 'Kho mát < 25°C, tránh nhiệt cao làm mất hoạt tính men', 365, 'Đang kinh doanh'),
  ('HH05000007', 'Enzyme xylanase', 'Phụ gia', 'kg', 25, 'Enzyme phân giải chất xơ hòa tan giảm độ nhớt đường ruột vật nuôi (bao 25 kg)', 'Kho khô mát, tránh ẩm ướt và ánh nắng trực tiếp', 365, 'Đang kinh doanh'),
  ('HH05000008', 'Probiotic', 'Phụ gia', 'kg', 25, 'Bào tử men vi sinh có ích chịu nhiệt ổn định hệ vi sinh đường ruột (bao 25 kg)', 'Kho mát < 25°C, bao bì ép kín tránh ẩm mốc', 365, 'Đang kinh doanh'),
  ('HH05000009', 'Chất chống oxy hóa', 'Phụ gia', 'kg', 25, 'Hợp chất ngăn ngừa ôi thiu lipid, bảo vệ vitamin và chất béo trong thức ăn (bao 25 kg)', 'Kho khô ráo, thoáng khí, đậy kín sau mở bao', 365, 'Đang kinh doanh'),
  ('HH05000010', 'Threonine', 'Phụ gia', 'kg', 25, 'L-Threonine 98.5% axit amin giới hạn duy trì chức năng niêm mạc ruột (bao 25 kg)', 'Kho râm mát, thông gió tốt, đậy kín miệng bao', 730, 'Đang kinh doanh'),
  ('HH05000011', 'Tryptophan', 'Phụ gia', 'kg', 25, 'L-Tryptophan 98% axit amin thiết yếu kích thích thèm ăn và giảm stress (bao 25 kg)', 'Kho mát mẻ, tránh ánh nắng chiếu trực tiếp', 730, 'Đang kinh doanh'),
  ('HH05000012', 'Choline chloride', 'Phụ gia', 'kg', 25, 'Choline chloride 60% dạng hạt bột hỗ trợ chuyển hóa chất béo tại gan (bao 25 kg)', 'Khô ráo tuyệt đối, chống hút ẩm vón cục', 365, 'Đang kinh doanh'),
  ('HH05000013', 'Vitamin C', 'Phụ gia', 'kg', 25, 'Axit ascorbic dạng bọc chống oxy hóa nâng cao sức đề kháng cho vật nuôi (bao 25 kg)', 'Kho lạnh mát < 20°C, bao bì tráng bạc cản sáng', 365, 'Đang kinh doanh'),
  ('HH05000014', 'Chất hấp phụ độc tố', 'Phụ gia', 'kg', 25, 'Khoáng sét tự nhiên liên kết chọn lọc và đào thải độc tố nấm mốc (bao 25 kg)', 'Kho khô thoáng, kê pallet cách sàn', 730, 'Đang kinh doanh'),
  ('HH05000015', 'Chất chống nấm mốc', 'Phụ gia', 'kg', 25, 'Hợp chất muối propionate ức chế bào tử nấm mốc sinh sôi trong cám (bao 25 kg)', 'Kho khô ráo, đậy kín sau khi sử dụng', 365, 'Đang kinh doanh'),
  ('HH05000016', 'Betaine', 'Phụ gia', 'kg', 25, 'Betaine hydrochloride 98% điều hòa áp suất thẩm thấu và tích lũy nạc (bao 25 kg)', 'Khô mát, chống hút ẩm cực tốt, bao kín', 730, 'Đang kinh doanh'),
  ('HH05000017', 'Axit hữu cơ', 'Phụ gia', 'kg', 25, 'Hỗn hợp axit citric, formic, lactic hạ pH đường tiêu hóa diệt khuẩn hại (bao 25 kg)', 'Nơi râm mát, thông gió tự nhiên, tránh nắng', 365, 'Đang kinh doanh'),
  ('HH05000018', 'Chất tạo màu', 'Phụ gia', 'kg', 25, 'Sắc tố tự nhiên chiết xuất cúc vạn thọ tạo màu vàng lòng đỏ trứng và da gà (bao 25 kg)', 'Kho mát kín gió, giữ trong bao nhôm kín tránh bay màu', 365, 'Đang kinh doanh');

-- [07/38] KhuVuc | 18 dong
-- 16 khu vực phân bổ chuẩn mực trên 5 kho vật lý
INSERT INTO `KhuVuc` (`maKhuVuc`, `maKho`, `tenKhuVuc`, `loaiKhuVuc`, `trangThai`, `moTa`) VALUES
  ('KV020001', 'K010001', 'Khu tiếp nhận nguyên liệu', 'Tiếp nhận tạm', 'Đang hoạt động', 'Sàn đệm tiếp nhận xe hàng nguyên liệu'),
  ('KV010001', 'K010001', 'Khu lưu trữ nguyên liệu', 'Lưu trữ chính', 'Đang hoạt động', 'Hệ thống ô kệ lưu trữ nông sản thô'),
  ('KV030001', 'K010001', 'Khu cách ly nguyên liệu', 'Cách ly', 'Đang hoạt động', 'Khu vực cách ly hàng lỗi nguyên liệu'),
  ('KV020002', 'K020001', 'Khu tiếp nhận thành phẩm', 'Tiếp nhận tạm', 'Đang hoạt động', 'Sàn tiếp nhận thức ăn ép viên từ xưởng'),
  ('KV010002', 'K020001', 'Khu lưu trữ thành phẩm', 'Lưu trữ chính', 'Đang hoạt động', 'Kệ lưu trữ thức ăn chăn nuôi đóng bao'),
  ('KV040001', 'K020001', 'Khu đóng gói thành phẩm', 'Đóng gói', 'Đang hoạt động', 'Khu vực may bao và bọc màng pallet'),
  ('KV050001', 'K020001', 'Khu tập kết xuất hàng', 'Xuất hàng', 'Đang hoạt động', 'Sàn tập kết cửa xuất hàng thành phẩm'),
  ('KV020003', 'K030001', 'Khu tiếp nhận phụ gia', 'Tiếp nhận tạm', 'Đang hoạt động', 'Sàn tiếp nhận premix và vi lượng'),
  ('KV010003', 'K030001', 'Khu lưu trữ phụ gia', 'Lưu trữ chính', 'Đang hoạt động', 'Kệ kho mát bảo quản phụ gia và vitamin'),
  ('KV030002', 'K030001', 'Khu cách ly phụ gia', 'Cách ly', 'Đang hoạt động', 'Khu vực cách ly phụ gia quá hạn ẩm mốc'),
  ('KV020004', 'K040001', 'Khu tiếp nhận bao bì', 'Tiếp nhận tạm', 'Đang hoạt động', 'Sàn tiếp nhận vỏ bao và chỉ may'),
  ('KV010004', 'K040001', 'Khu lưu trữ bao bì', 'Lưu trữ chính', 'Đang hoạt động', 'Kệ lưu trữ vỏ bao PP và thùng carton'),
  ('KV050002', 'K040001', 'Khu tập kết xuất bao bì', 'Xuất hàng', 'Đang hoạt động', 'Sàn xuất cấp vỏ bao cho xưởng sản xuất'),
  ('KV020005', 'K050001', 'Khu tiếp nhận hàng phân phối', 'Tiếp nhận tạm', 'Đang hoạt động', 'Sàn tiếp nhận trung chuyển từ nhà máy'),
  ('KV010005', 'K050001', 'Khu lưu trữ hàng phân phối', 'Lưu trữ chính', 'Đang hoạt động', 'Kệ hỗn hợp lưu trữ hàng phân phối'),
  ('KV050003', 'K050001', 'Khu xuất hàng phân phối', 'Xuất hàng', 'Đang hoạt động', 'Cửa xuất hàng phân phối cho đại lý'),
  ('KV030099', 'K060001', 'Khu cách ly hàng lỗi', 'Cách ly', 'Đang hoạt động', 'Lưu giữ hàng chờ đánh giá và xử lý'),
  ('KV050099', 'K060001', 'Khu xuất trả và tiêu hủy', 'Xuất hàng', 'Đang hoạt động', 'Tập kết hàng lỗi chờ xuất trả hoặc tiêu hủy');

-- [08/38] ViTriLuuTru | 98 dong
-- 96 vị trí (3 kệ x 2 tầng cho 5 khu lưu trữ chính; 6 vị trí mặt sàn cho 11 khu vực còn lại)
INSERT INTO `ViTriLuuTru` (`maViTri`, `tenViTri`, `maKhuVuc`, `day`, `ke`, `tang`, `o`, `sucChuaToiDa`, `trangThai`) VALUES
  ('VT010101010001', 'Kệ 01 - Tầng 01 - Ô 01', 'KV010001', '01', '01', '01', '01', 52000, 'Đang chứa hàng'),
  ('VT010102010002', 'Kệ 01 - Tầng 02 - Ô 01', 'KV010001', '01', '01', '02', '01', 32000, 'Đang chứa hàng'),
  ('VT010201010003', 'Kệ 02 - Tầng 01 - Ô 01', 'KV010001', '01', '02', '01', '01', 48000, 'Đang chứa hàng'),
  ('VT010202010004', 'Kệ 02 - Tầng 02 - Ô 01', 'KV010001', '01', '02', '02', '01', 28000, 'Đang chứa hàng'),
  ('VT010301010005', 'Kệ 03 - Tầng 01 - Ô 01', 'KV010001', '01', '03', '01', '01', 8000, 'Đang chứa hàng'),
  ('VT010302010006', 'Kệ 03 - Tầng 02 - Ô 01', 'KV010001', '01', '03', '02', '01', 8000, 'Đang chứa hàng'),
  ('VT010000010007', 'Sàn - Ô 01', 'KV020001', '01', '00', '00', '01', 10000, 'Đang để trống'),
  ('VT010000020008', 'Sàn - Ô 02', 'KV020001', '01', '00', '00', '02', 10000, 'Đang để trống'),
  ('VT010000030009', 'Sàn - Ô 03', 'KV020001', '01', '00', '00', '03', 10000, 'Đang để trống'),
  ('VT010000040010', 'Sàn - Ô 04', 'KV020001', '01', '00', '00', '04', 10000, 'Đang để trống'),
  ('VT010000050011', 'Sàn - Ô 05', 'KV020001', '01', '00', '00', '05', 10000, 'Đang để trống'),
  ('VT010000060012', 'Sàn - Ô 06', 'KV020001', '01', '00', '00', '06', 10000, 'Đang để trống'),
  ('VT010000010013', 'Sàn - Ô 01', 'KV030001', '01', '00', '00', '01', 2000, 'Đang chứa hàng'),
  ('VT010000020014', 'Sàn - Ô 02', 'KV030001', '01', '00', '00', '02', 2000, 'Đang để trống'),
  ('VT010000030015', 'Sàn - Ô 03', 'KV030001', '01', '00', '00', '03', 2000, 'Đang để trống'),
  ('VT010000040016', 'Sàn - Ô 04', 'KV030001', '01', '00', '00', '04', 2000, 'Đang để trống'),
  ('VT010000050017', 'Sàn - Ô 05', 'KV030001', '01', '00', '00', '05', 2000, 'Đang để trống'),
  ('VT010000060018', 'Sàn - Ô 06', 'KV030001', '01', '00', '00', '06', 2000, 'Đang để trống'),
  ('VT010101010019', 'Kệ 01 - Tầng 01 - Ô 01', 'KV010002', '01', '01', '01', '01', 5000, 'Đang chứa hàng'),
  ('VT010102010020', 'Kệ 01 - Tầng 02 - Ô 01', 'KV010002', '01', '01', '02', '01', 6000, 'Đang chứa hàng'),
  ('VT010201010021', 'Kệ 02 - Tầng 01 - Ô 01', 'KV010002', '01', '02', '01', '01', 5000, 'Đang chứa hàng'),
  ('VT010202010022', 'Kệ 02 - Tầng 02 - Ô 01', 'KV010002', '01', '02', '02', '01', 5000, 'Đang chứa hàng'),
  ('VT010301010023', 'Kệ 03 - Tầng 01 - Ô 01', 'KV010002', '01', '03', '01', '01', 5000, 'Đang chứa hàng'),
  ('VT010302010024', 'Kệ 03 - Tầng 02 - Ô 01', 'KV010002', '01', '03', '02', '01', 5000, 'Đang chứa hàng'),
  ('VT010000010025', 'Sàn - Ô 01', 'KV020002', '01', '00', '00', '01', 8000, 'Đang để trống'),
  ('VT010000020026', 'Sàn - Ô 02', 'KV020002', '01', '00', '00', '02', 8000, 'Đang để trống'),
  ('VT010000030027', 'Sàn - Ô 03', 'KV020002', '01', '00', '00', '03', 8000, 'Đang để trống'),
  ('VT010000040028', 'Sàn - Ô 04', 'KV020002', '01', '00', '00', '04', 8000, 'Đang để trống'),
  ('VT010000050029', 'Sàn - Ô 05', 'KV020002', '01', '00', '00', '05', 8000, 'Đang để trống'),
  ('VT010000060030', 'Sàn - Ô 06', 'KV020002', '01', '00', '00', '06', 8000, 'Đang để trống'),
  ('VT010000010031', 'Sàn - Ô 01', 'KV040001', '01', '00', '00', '01', 2000, 'Đang để trống'),
  ('VT010000020032', 'Sàn - Ô 02', 'KV040001', '01', '00', '00', '02', 2000, 'Đang để trống'),
  ('VT010000030033', 'Sàn - Ô 03', 'KV040001', '01', '00', '00', '03', 2000, 'Đang để trống'),
  ('VT010000040034', 'Sàn - Ô 04', 'KV040001', '01', '00', '00', '04', 2000, 'Đang để trống'),
  ('VT010000050035', 'Sàn - Ô 05', 'KV040001', '01', '00', '00', '05', 2000, 'Đang để trống'),
  ('VT010000060036', 'Sàn - Ô 06', 'KV040001', '01', '00', '00', '06', 2000, 'Đang để trống'),
  ('VT010000010037', 'Sàn - Ô 01', 'KV050001', '01', '00', '00', '01', 8000, 'Đang để trống'),
  ('VT010000020038', 'Sàn - Ô 02', 'KV050001', '01', '00', '00', '02', 8000, 'Đang để trống'),
  ('VT010000030039', 'Sàn - Ô 03', 'KV050001', '01', '00', '00', '03', 8000, 'Đang để trống'),
  ('VT010000040040', 'Sàn - Ô 04', 'KV050001', '01', '00', '00', '04', 8000, 'Đang để trống'),
  ('VT010000050041', 'Sàn - Ô 05', 'KV050001', '01', '00', '00', '05', 8000, 'Đang để trống'),
  ('VT010000060042', 'Sàn - Ô 06', 'KV050001', '01', '00', '00', '06', 8000, 'Đang để trống'),
  ('VT010101010043', 'Kệ 01 - Tầng 01 - Ô 01', 'KV010003', '01', '01', '01', '01', 4000, 'Đang chứa hàng'),
  ('VT010102010044', 'Kệ 01 - Tầng 02 - Ô 01', 'KV010003', '01', '01', '02', '01', 4000, 'Đang chứa hàng'),
  ('VT010201010045', 'Kệ 02 - Tầng 01 - Ô 01', 'KV010003', '01', '02', '01', '01', 27000, 'Đang chứa hàng'),
  ('VT010202010046', 'Kệ 02 - Tầng 02 - Ô 01', 'KV010003', '01', '02', '02', '01', 27000, 'Đang chứa hàng'),
  ('VT010301010047', 'Kệ 03 - Tầng 01 - Ô 01', 'KV010003', '01', '03', '01', '01', 4000, 'Đang để trống'),
  ('VT010302010048', 'Kệ 03 - Tầng 02 - Ô 01', 'KV010003', '01', '03', '02', '01', 4000, 'Đang để trống'),
  ('VT010000010049', 'Sàn - Ô 01', 'KV020003', '01', '00', '00', '01', 2000, 'Đang để trống'),
  ('VT010000020050', 'Sàn - Ô 02', 'KV020003', '01', '00', '00', '02', 2000, 'Đang để trống'),
  ('VT010000030051', 'Sàn - Ô 03', 'KV020003', '01', '00', '00', '03', 2000, 'Đang để trống'),
  ('VT010000040052', 'Sàn - Ô 04', 'KV020003', '01', '00', '00', '04', 2000, 'Đang để trống'),
  ('VT010000050053', 'Sàn - Ô 05', 'KV020003', '01', '00', '00', '05', 2000, 'Đang để trống'),
  ('VT010000060054', 'Sàn - Ô 06', 'KV020003', '01', '00', '00', '06', 2000, 'Đang để trống'),
  ('VT010000010055', 'Sàn - Ô 01', 'KV030002', '01', '00', '00', '01', 1000, 'Đang để trống'),
  ('VT010000020056', 'Sàn - Ô 02', 'KV030002', '01', '00', '00', '02', 1000, 'Đang để trống'),
  ('VT010000030057', 'Sàn - Ô 03', 'KV030002', '01', '00', '00', '03', 1000, 'Đang để trống'),
  ('VT010000040058', 'Sàn - Ô 04', 'KV030002', '01', '00', '00', '04', 1000, 'Đang để trống'),
  ('VT010000050059', 'Sàn - Ô 05', 'KV030002', '01', '00', '00', '05', 1000, 'Đang để trống'),
  ('VT010000060060', 'Sàn - Ô 06', 'KV030002', '01', '00', '00', '06', 1000, 'Đang để trống'),
  ('VT010101010061', 'Kệ 01 - Tầng 01 - Ô 01', 'KV010004', '01', '01', '01', '01', 2000, 'Đang chứa hàng'),
  ('VT010102010062', 'Kệ 01 - Tầng 02 - Ô 01', 'KV010004', '01', '01', '02', '01', 2000, 'Đang chứa hàng'),
  ('VT010201010063', 'Kệ 02 - Tầng 01 - Ô 01', 'KV010004', '01', '02', '01', '01', 2000, 'Đang chứa hàng'),
  ('VT010202010064', 'Kệ 02 - Tầng 02 - Ô 01', 'KV010004', '01', '02', '02', '01', 2000, 'Đang chứa hàng'),
  ('VT010301010065', 'Kệ 03 - Tầng 01 - Ô 01', 'KV010004', '01', '03', '01', '01', 2000, 'Đang để trống'),
  ('VT010302010066', 'Kệ 03 - Tầng 02 - Ô 01', 'KV010004', '01', '03', '02', '01', 2000, 'Đang để trống'),
  ('VT010000010067', 'Sàn - Ô 01', 'KV020004', '01', '00', '00', '01', 3000, 'Đang để trống'),
  ('VT010000020068', 'Sàn - Ô 02', 'KV020004', '01', '00', '00', '02', 3000, 'Đang để trống'),
  ('VT010000030069', 'Sàn - Ô 03', 'KV020004', '01', '00', '00', '03', 3000, 'Đang để trống'),
  ('VT010000040070', 'Sàn - Ô 04', 'KV020004', '01', '00', '00', '04', 3000, 'Đang để trống'),
  ('VT010000050071', 'Sàn - Ô 05', 'KV020004', '01', '00', '00', '05', 3000, 'Đang để trống'),
  ('VT010000060072', 'Sàn - Ô 06', 'KV020004', '01', '00', '00', '06', 3000, 'Đang để trống'),
  ('VT010000010073', 'Sàn - Ô 01', 'KV050002', '01', '00', '00', '01', 3000, 'Đang để trống'),
  ('VT010000020074', 'Sàn - Ô 02', 'KV050002', '01', '00', '00', '02', 3000, 'Đang để trống'),
  ('VT010000030075', 'Sàn - Ô 03', 'KV050002', '01', '00', '00', '03', 3000, 'Đang để trống'),
  ('VT010000040076', 'Sàn - Ô 04', 'KV050002', '01', '00', '00', '04', 3000, 'Đang để trống'),
  ('VT010000050077', 'Sàn - Ô 05', 'KV050002', '01', '00', '00', '05', 3000, 'Đang để trống'),
  ('VT010000060078', 'Sàn - Ô 06', 'KV050002', '01', '00', '00', '06', 3000, 'Đang để trống'),
  ('VT010101010079', 'Kệ 01 - Tầng 01 - Ô 01', 'KV010005', '01', '01', '01', '01', 8000, 'Đang chứa hàng'),
  ('VT010102010080', 'Kệ 01 - Tầng 02 - Ô 01', 'KV010005', '01', '01', '02', '01', 8000, 'Đang chứa hàng'),
  ('VT010201010081', 'Kệ 02 - Tầng 01 - Ô 01', 'KV010005', '01', '02', '01', '01', 8000, 'Đang chứa hàng'),
  ('VT010202010082', 'Kệ 02 - Tầng 02 - Ô 01', 'KV010005', '01', '02', '02', '01', 8000, 'Đang chứa hàng'),
  ('VT010301010083', 'Kệ 03 - Tầng 01 - Ô 01', 'KV010005', '01', '03', '01', '01', 8000, 'Đang chứa hàng'),
  ('VT010302010084', 'Kệ 03 - Tầng 02 - Ô 01', 'KV010005', '01', '03', '02', '01', 8000, 'Đang để trống'),
  ('VT010000010085', 'Sàn - Ô 01', 'KV020005', '01', '00', '00', '01', 15000, 'Đang để trống'),
  ('VT010000020086', 'Sàn - Ô 02', 'KV020005', '01', '00', '00', '02', 15000, 'Đang để trống'),
  ('VT010000030087', 'Sàn - Ô 03', 'KV020005', '01', '00', '00', '03', 15000, 'Đang để trống'),
  ('VT010000040088', 'Sàn - Ô 04', 'KV020005', '01', '00', '00', '04', 15000, 'Đang để trống'),
  ('VT010000050089', 'Sàn - Ô 05', 'KV020005', '01', '00', '00', '05', 15000, 'Đang để trống'),
  ('VT010000060090', 'Sàn - Ô 06', 'KV020005', '01', '00', '00', '06', 15000, 'Đang để trống'),
  ('VT010000010091', 'Sàn - Ô 01', 'KV050003', '01', '00', '00', '01', 12000, 'Đang để trống'),
  ('VT010000020092', 'Sàn - Ô 02', 'KV050003', '01', '00', '00', '02', 12000, 'Đang để trống'),
  ('VT010000030093', 'Sàn - Ô 03', 'KV050003', '01', '00', '00', '03', 12000, 'Đang để trống'),
  ('VT010000040094', 'Sàn - Ô 04', 'KV050003', '01', '00', '00', '04', 12000, 'Đang để trống'),
  ('VT010000050095', 'Sàn - Ô 05', 'KV050003', '01', '00', '00', '05', 12000, 'Đang để trống'),
  ('VT010000060096', 'Sàn - Ô 06', 'KV050003', '01', '00', '00', '06', 12000, 'Đang để trống'),
  ('VT060000010001', 'Ô sàn cách ly hàng lỗi 01', 'KV030099', '06', '00', '00', '01', 3000, 'Đang để trống'),
  ('VT060000020002', 'Ô sàn xuất hàng lỗi 02', 'KV050099', '06', '00', '00', '02', 3000, 'Đang để trống');

-- [09/38] PhieuGiaoNCC | 43 dong
-- Có đủ ChoTiepNhan/DangTiepNhan/DaTiepNhan/TuChoi/Huy
INSERT INTO `PhieuGiaoNCC` (`maPhieuGiao`, `maNCC`, `soHoaDonNCC`, `ngayGiao`, `nguoiGiao`, `soBienSoXe`, `trangThai`, `ghiChu`, `ngayTao`) VALUES
  ('PG2611010001', 'NCC000001', 'HD-RAWMAIN-2026', '2026-10-18', 'Tài xế giao rawMain', '60C-123.45', 'Đã tiếp nhận', 'Giao ngô hạt và khô đậu tương - đã nhận', '2026-10-18 07:30:00'),
  ('PG2611020001', 'NCC000002', 'HD-RAWEXTRA-2026', '2026-10-19', 'Tài xế giao rawExtra', '60C-123.45', 'Đã tiếp nhận', 'Giao cám gạo, bột cá và lô gần hết hạn', '2026-10-19 07:30:00'),
  ('PG2611020002', 'NCC000003', 'HD-ADDITIVE-2026', '2026-10-19', 'Tài xế giao additive', '60C-123.45', 'Đã tiếp nhận', 'Giao phụ gia, có lô chờ tái kiểm', '2026-10-19 07:30:00'),
  ('PG2611030001', 'NCC000004', 'HD-PACKAGING-2026', '2026-10-20', 'Tài xế giao packaging', '60C-123.45', 'Đã tiếp nhận', 'Giao bao và thùng carton', '2026-10-20 07:30:00'),
  ('PG2611030002', 'NCC000001', 'HD-NEWRAW-2026', '2026-10-20', 'Tài xế giao newRaw', '60C-123.45', 'Đã tiếp nhận', 'Giao nguyên liệu có nhiều lô cùng SKU', '2026-10-20 07:30:00'),
  ('PG2611040001', 'NCC000005', 'HD-REJECTED-2026', '2026-10-21', 'Tài xế giao rejected', '60C-123.45', 'Đã từ chối', 'Không nhận lô kém chất lượng', '2026-10-21 07:30:00'),
  ('PG2611050001', 'NCC000006', 'HD-PARTIAL-2026', '2026-10-22', 'Tài xế giao partial', '60C-123.45', 'Đang tiếp nhận', 'Đang cân đo thực nhận từng phần', '2026-10-22 07:30:00'),
  ('PG2611060001', 'NCC000006', 'HD-WAITING-2026', '2026-10-23', 'Tài xế giao waiting', '60C-123.45', 'Chờ tiếp nhận', 'Xe đang xếp lịch vào cửa nhận', '2026-10-23 07:30:00'),
  ('PG2611060002', 'NCC000005', NULL, '2026-10-23', 'Tài xế giao canceled', '60C-123.45', 'Đã hủy', 'Nhà cung cấp hủy chuyến', '2026-10-23 07:30:00'),
  ('PG2610050010', 'NCC000001', 'HD-PG2610050010', '2026-10-05', 'Tài xế giao hàng', '29C-10011', 'Đã tiếp nhận', 'Giao hàng theo hợp đồng nguyên liệu/vật tư', '2026-10-05 07:30:00'),
  ('PG2610060011', 'NCC000002', 'HD-PG2610060011', '2026-10-06', 'Tài xế giao hàng', '29C-10012', 'Đã tiếp nhận', 'Giao hàng theo hợp đồng nguyên liệu/vật tư', '2026-10-06 07:30:00'),
  ('PG2610080012', 'NCC000003', 'HD-PG2610080012', '2026-10-08', 'Tài xế giao hàng', '29C-10013', 'Đã tiếp nhận', 'Giao hàng theo hợp đồng nguyên liệu/vật tư', '2026-10-08 07:30:00'),
  ('PG2610100013', 'NCC000004', 'HD-PG2610100013', '2026-10-10', 'Tài xế giao hàng', '29C-10014', 'Đã tiếp nhận', 'Giao hàng theo hợp đồng nguyên liệu/vật tư', '2026-10-10 07:30:00'),
  ('PG2610120014', 'NCC000005', 'HD-PG2610120014', '2026-10-12', 'Tài xế giao hàng', '29C-10015', 'Đã tiếp nhận', 'Giao hàng theo hợp đồng nguyên liệu/vật tư', '2026-10-12 07:30:00'),
  ('PG2610200015', 'NCC000011', 'HD-PG2610200015', '2026-10-20', 'Tài xế giao hàng', '29C-10016', 'Đã tiếp nhận', 'Giao hàng theo hợp đồng nguyên liệu/vật tư', '2026-10-20 07:30:00'),
  ('PG2610210016', 'NCC000012', 'HD-PG2610210016', '2026-10-21', 'Tài xế giao hàng', '29C-10017', 'Đã tiếp nhận', 'Giao hàng theo hợp đồng nguyên liệu/vật tư', '2026-10-21 07:30:00'),
  ('PG2610230017', 'NCC000009', 'HD-PG2610230017', '2026-10-23', 'Tài xế giao hàng', '29C-10018', 'Đã tiếp nhận', 'Giao hàng theo hợp đồng nguyên liệu/vật tư', '2026-10-23 07:30:00'),
  ('PG2610220018', 'NCC000007', 'HD-PG2610220018', '2026-10-22', 'Tài xế giao hàng', '29C-10019', 'Đã tiếp nhận', 'Giao hàng theo hợp đồng nguyên liệu/vật tư', '2026-10-22 07:30:00'),
  ('PG2610220019', 'NCC000008', 'HD-PG2610220019', '2026-10-22', 'Tài xế giao hàng', '29C-10020', 'Đã tiếp nhận', 'Giao hàng theo hợp đồng nguyên liệu/vật tư', '2026-10-22 07:30:00'),
  ('PG2610230020', 'NCC000010', 'HD-PG2610230020', '2026-10-23', 'Tài xế giao hàng', '29C-10021', 'Đã tiếp nhận', 'Giao hàng theo hợp đồng nguyên liệu/vật tư', '2026-10-23 07:30:00'),
  ('PG2610240001', 'NCC000001', 'HD-FEFO-01', '2026-10-24', 'Tài xế Cargill', '29C-88881', 'Đã tiếp nhận', 'Giao hàng lô ngô hạn ngắn phục vụ demo FEFO', '2026-10-24 07:30:00'),
  ('PG2610250001', 'NCC000001', 'HD-CHOQC-01', '2026-10-25', 'Tài xế giao hàng', '29C-99901', 'Đang tiếp nhận', 'Xe hàng vừa tới cổng, chờ phòng Lab phân tích', '2026-10-25 08:00:00'),
  ('PG2610240002', 'NCC000002', 'HD-REJECT-01', '2026-10-24', 'Tài xế giao hàng', '29C-99902', 'Đã từ chối', 'Từ chối nhận hàng do không đạt tiêu chuẩn an toàn', '2026-10-24 08:00:00'),
    ('PG2607040001', 'NCC000001', 'HD-2607-01', '2026-07-04', 'Tài xế NCC000001', '60C-110.21', 'Đã tiếp nhận', 'Giao Ngô hạt vàng Mỹ và Khô đậu nành Brazil', '2026-07-04 07:30:00'),
    ('PG2607070002', 'NCC000002', 'HD-2607-02', '2026-07-07', 'Tài xế NCC000002', '60C-120.21', 'Đã tiếp nhận', 'Giao Bột mì lúa mì và Bột cá biển 60% đạm', '2026-07-07 07:30:00'),
    ('PG2607100003', 'NCC000003', 'HD-2607-03', '2026-07-10', 'Tài xế NCC000003', '60C-130.21', 'Đã tiếp nhận', 'Giao L-Lysine HCL 98.5% và DL-Methionine 99%', '2026-07-10 07:30:00'),
    ('PG2607130004', 'NCC000004', 'HD-2607-04', '2026-07-13', 'Tài xế NCC000004', '60C-140.21', 'Đã tiếp nhận', 'Giao Bao PP dệt 25kg trắng và Bao PP tráng màng 50kg', '2026-07-13 07:30:00'),
    ('PG2608040001', 'NCC000003', 'HD-2608-01', '2026-08-04', 'Tài xế NCC000003', '60C-110.22', 'Đã tiếp nhận', 'Giao Ngô hạt vàng Mỹ và Khô đậu nành Brazil', '2026-08-04 07:30:00'),
    ('PG2608070002', 'NCC000004', 'HD-2608-02', '2026-08-07', 'Tài xế NCC000004', '60C-120.22', 'Đã tiếp nhận', 'Giao Bột mì lúa mì và Bột cá biển 60% đạm', '2026-08-07 07:30:00'),
    ('PG2608100003', 'NCC000005', 'HD-2608-03', '2026-08-10', 'Tài xế NCC000005', '60C-130.22', 'Đã tiếp nhận', 'Giao L-Lysine HCL 98.5% và DL-Methionine 99%', '2026-08-10 07:30:00'),
    ('PG2608130004', 'NCC000006', 'HD-2608-04', '2026-08-13', 'Tài xế NCC000006', '60C-140.22', 'Đã tiếp nhận', 'Giao Bao PP dệt 25kg trắng và Bao PP tráng màng 50kg', '2026-08-13 07:30:00'),
    ('PG2609040001', 'NCC000005', 'HD-2609-01', '2026-09-04', 'Tài xế NCC000005', '60C-110.23', 'Đã tiếp nhận', 'Giao Ngô hạt vàng Mỹ và Khô đậu nành Brazil', '2026-09-04 07:30:00'),
    ('PG2609070002', 'NCC000006', 'HD-2609-02', '2026-09-07', 'Tài xế NCC000006', '60C-120.23', 'Đã tiếp nhận', 'Giao Bột mì lúa mì và Bột cá biển 60% đạm', '2026-09-07 07:30:00'),
    ('PG2609100003', 'NCC000007', 'HD-2609-03', '2026-09-10', 'Tài xế NCC000007', '60C-130.23', 'Đã tiếp nhận', 'Giao L-Lysine HCL 98.5% và DL-Methionine 99%', '2026-09-10 07:30:00'),
    ('PG2609130004', 'NCC000008', 'HD-2609-04', '2026-09-13', 'Tài xế NCC000008', '60C-140.23', 'Đã tiếp nhận', 'Giao Bao PP dệt 25kg trắng và Bao PP tráng màng 50kg', '2026-09-13 07:30:00'),
    ('PG2610047001', 'NCC000007', 'HD-2610-01', '2026-10-04', 'Tài xế NCC000007', '60C-110.24', 'Đã tiếp nhận', 'Giao Ngô hạt vàng Mỹ và Khô đậu nành Brazil', '2026-10-04 07:30:00'),
    ('PG2610077002', 'NCC000008', 'HD-2610-02', '2026-10-07', 'Tài xế NCC000008', '60C-120.24', 'Đã tiếp nhận', 'Giao Bột mì lúa mì và Bột cá biển 60% đạm', '2026-10-07 07:30:00'),
    ('PG2610107003', 'NCC000009', 'HD-2610-03', '2026-10-10', 'Tài xế NCC000009', '60C-130.24', 'Đã tiếp nhận', 'Giao L-Lysine HCL 98.5% và DL-Methionine 99%', '2026-10-10 07:30:00'),
    ('PG2610137004', 'NCC000010', 'HD-2610-04', '2026-10-13', 'Tài xế NCC000010', '60C-140.24', 'Đã tiếp nhận', 'Giao Bao PP dệt 25kg trắng và Bao PP tráng màng 50kg', '2026-10-13 07:30:00'),
    ('PG2611048001', 'NCC000009', 'HD-2611-01', '2026-11-04', 'Tài xế NCC000009', '60C-110.25', 'Đã tiếp nhận', 'Giao Ngô hạt vàng Mỹ và Khô đậu nành Brazil', '2026-11-04 07:30:00'),
    ('PG2611078002', 'NCC000010', 'HD-2611-02', '2026-11-07', 'Tài xế NCC000010', '60C-120.25', 'Đã tiếp nhận', 'Giao Bột mì lúa mì và Bột cá biển 60% đạm', '2026-11-07 07:30:00'),
    ('PG2611108003', 'NCC000011', 'HD-2611-03', '2026-11-10', 'Tài xế NCC000011', '60C-130.25', 'Đã tiếp nhận', 'Giao L-Lysine HCL 98.5% và DL-Methionine 99%', '2026-11-10 07:30:00'),
    ('PG2611138004', 'NCC000012', 'HD-2611-04', '2026-11-13', 'Tài xế NCC000012', '60C-140.25', 'Đã tiếp nhận', 'Giao Bao PP dệt 25kg trắng và Bao PP tráng màng 50kg', '2026-11-13 07:30:00');

-- [10/38] ChiTietPhieuGiaoNCC | 81 dong
INSERT INTO `ChiTietPhieuGiaoNCC` (`maPhieuGiao`, `maHangHoa`, `soLoNCC`, `ngaySanXuatNCC`, `hanSuDungNCC`, `soLuongGiao`, `soLuongThucNhan`, `donViTinh`, `heSoQuyDoiApDung`) VALUES
  ('PG2611010001', 'HH01000001', 'NGO-2611-A', '2026-10-01', '2027-02-01', 12000, 12000, 'kg', 1),
  ('PG2611010001', 'HH01000001', 'NGO-2611-B', '2026-10-01', '2027-02-01', 1000, 1000, 'kg', 1),
  ('PG2611010001', 'HH01000002', 'DAU-2611-A', '2026-10-01', '2027-02-01', 100, 100, 'bao', 50),
  ('PG2611020001', 'HH01000003', 'GAO-2611-A', '2026-10-01', '2027-02-01', 80, 80, 'bao', 40),
  ('PG2611020001', 'HH01000004', 'BOTCA-2611-A', '2026-10-01', '2027-02-01', 40, 40, 'bao', 25),
  ('PG2611020001', 'HH01000001', 'NGO-HSD-CU', '2026-07-01', '2026-10-20', 300, 300, 'kg', 1),
  ('PG2611020001', 'HH01000002', 'DAU-KHONGDAT', '2026-10-01', '2027-02-01', 5, 0, 'bao', 50),
  ('PG2611020002', 'HH05000001', 'PREMIX-2611-A', '2026-10-01', '2027-02-01', 100, 100, 'bao', 25),
  ('PG2611020002', 'HH05000002', 'MEN-2611-A', '2026-10-01', '2027-02-01', 80, 80, 'thùng', 5),
  ('PG2611020002', 'HH05000003', 'CHONGMOC-TAIKIEM', '2026-10-01', '2027-02-01', 120, NULL, 'kg', 1),
  ('PG2611030001', 'HH04000001', 'BAO-2611-A', '2026-10-01', '2027-02-01', 1000, 1000, 'bao', 0.12),
  ('PG2611030001', 'HH04000002', 'THUNG-2611-A', '2026-10-01', '2027-02-01', 400, 400, 'thùng', 0.65),
  ('PG2611030002', 'HH01000001', 'NGO-2611-CANHAN', '2026-09-15', '2026-11-17', 500, 500, 'kg', 1),
  ('PG2611030002', 'HH01000001', 'NGO-2611-XUATHET', '2026-10-01', '2026-11-11', 250, 250, 'kg', 1),
  ('PG2611030002', 'HH01000001', 'NGO-2611-DUPHONG', '2026-10-01', '2027-02-01', 2000, 2000, 'kg', 1),
  ('PG2611040001', 'HH01000002', 'DAU-LOI-2611', '2026-10-01', '2027-02-01', 6, 0, 'bao', 50),
  ('PG2611050001', 'HH01000003', 'GAO-CHO-CAN', '2026-10-01', '2027-02-01', 12, NULL, 'bao', 40),
  ('PG2611050001', 'HH01000004', NULL, '2026-10-01', '2027-02-01', 10, 5, 'bao', 25),
  ('PG2611060001', 'HH01000002', 'DAU-CHO-XE', '2026-10-01', '2027-02-01', 15, NULL, 'bao', 50),
  ('PG2610050010', 'HH01000005', 'SAN-2610-01', '2026-09-20', '2027-03-20', 2000, 2000, 'kg', 1),
  ('PG2610050010', 'HH01000015', 'BAP-2610-01', '2026-09-22', '2027-03-22', 2000, 2000, 'kg', 1),
  ('PG2610060011', 'HH01000006', 'BOTSAN-2610-01', '2026-09-25', '2027-03-25', 2000, 2000, 'kg', 1),
  ('PG2610080012', 'HH01000007', 'DAUTUONG-2610-01', '2026-09-26', '2027-03-26', 3000, 3000, 'kg', 1),
  ('PG2610100013', 'HH01000008', 'CAIDAU-2610-01', '2026-09-28', '2027-03-28', 2000, 2000, 'kg', 1),
  ('PG2610100013', 'HH01000009', 'HUONGDUONG-2610-01', '2026-09-28', '2027-03-28', 1500, 1500, 'kg', 1),
  ('PG2610100013', 'HH01000013', 'DAUNANH-2610-01', '2026-09-29', '2027-03-29', 2000, 2000, 'kg', 1),
  ('PG2610100013', 'HH01000014', 'DAUCO-2610-01', '2026-09-29', '2027-03-29', 2000, 2000, 'kg', 1),
  ('PG2610120014', 'HH01000010', 'BOTCA-2610-01', '2026-09-30', '2027-01-30', 3000, 3000, 'kg', 1),
  ('PG2610120014', 'HH01000011', 'THITXUONG-2610-01', '2026-09-30', '2027-01-30', 2000, 2000, 'kg', 1),
  ('PG2610120014', 'HH01000012', 'GIACAM-2610-01', '2026-09-30', '2027-01-30', 1500, 1500, 'kg', 1),
  ('PG2610200015', 'HH04000004', 'JUMBO-2610-01', '2026-10-15', '2028-10-15', 500, 500, 'bao', 2.5),
  ('PG2610210016', 'HH04000005', 'PE25-2610-01', '2026-10-16', '2028-10-16', 20000, 20000, 'bao', 0.05),
  ('PG2610210016', 'HH04000007', 'CARTON-2610-01', '2026-10-16', '2028-10-16', 2500, 2500, 'thùng', 0.4),
  ('PG2610210016', 'HH04000018', 'CHIMAY-2610-01', '2026-10-16', '2028-10-16', 1200, 1200, 'kg', 1),
  ('PG2610230017', 'HH05000003', 'PREMIX-TS-2610', '2026-10-19', '2027-04-19', 40, 40, 'bao', 25),
  ('PG2610220018', 'HH05000004', 'LYS-2610-01', '2026-10-18', '2027-04-18', 80, 80, 'bao', 25),
  ('PG2610220019', 'HH05000005', 'MET-2610-01', '2026-10-18', '2027-04-18', 80, 80, 'bao', 25),
  ('PG2610230020', 'HH05000006', 'PHYTASE-2610-01', '2026-10-19', '2027-04-19', 60, 60, 'bao', 25),
  ('PG2610240001', 'HH01000001', 'NGO-FEFO-2610', '2026-06-01', '2026-11-28', 500, 500, 'kg', 1),
  ('PG2610250001', 'HH01000001', 'NGO-CHOQC-01', '2026-09-25', '2027-03-25', 1000, 1000, 'kg', 1),
  ('PG2610240002', 'HH01000002', 'CAM-REJECT-01', '2026-09-20', '2027-01-20', 500, 500, 'kg', 1),
    ('PG2607040001', 'HH01000001', 'LOT-2607-01', '2026-07-01', '2027-01-01', 10000, 10000, 'kg', 1),
    ('PG2607040001', 'HH01000002', 'LOT-2607-02', '2026-07-01', '2027-01-01', 5000, 5000, 'kg', 1),
    ('PG2607070002', 'HH01000003', 'LOT-2607-03', '2026-07-01', '2027-01-01', 8000, 8000, 'kg', 1),
    ('PG2607070002', 'HH01000004', 'LOT-2607-04', '2026-07-01', '2027-01-01', 4000, 4000, 'kg', 1),
    ('PG2607100003', 'HH05000004', 'LOT-2607-01', '2026-07-01', '2027-01-01', 200, 200, 'bao', 25),
    ('PG2607100003', 'HH05000005', 'LOT-2607-02', '2026-07-01', '2027-01-01', 150, 150, 'bao', 25),
    ('PG2607130004', 'HH05000001', 'LOT-2607-01', '2026-07-01', '2027-01-01', 5000, 5000, 'bao', 1),
    ('PG2607130004', 'HH05000002', 'LOT-2607-02', '2026-07-01', '2027-01-01', 3000, 3000, 'bao', 1),
    ('PG2608040001', 'HH01000001', 'LOT-2608-01', '2026-08-01', '2027-02-01', 10000, 10000, 'kg', 1),
    ('PG2608040001', 'HH01000002', 'LOT-2608-02', '2026-08-01', '2027-02-01', 5000, 5000, 'kg', 1),
    ('PG2608070002', 'HH01000003', 'LOT-2608-03', '2026-08-01', '2027-02-01', 8000, 8000, 'kg', 1),
    ('PG2608070002', 'HH01000004', 'LOT-2608-04', '2026-08-01', '2027-02-01', 4000, 4000, 'kg', 1),
    ('PG2608100003', 'HH05000004', 'LOT-2608-01', '2026-08-01', '2027-02-01', 200, 200, 'bao', 25),
    ('PG2608100003', 'HH05000005', 'LOT-2608-02', '2026-08-01', '2027-02-01', 150, 150, 'bao', 25),
    ('PG2608130004', 'HH05000001', 'LOT-2608-01', '2026-08-01', '2027-02-01', 5000, 5000, 'bao', 1),
    ('PG2608130004', 'HH05000002', 'LOT-2608-02', '2026-08-01', '2027-02-01', 3000, 3000, 'bao', 1),
    ('PG2609040001', 'HH01000001', 'LOT-2609-01', '2026-09-01', '2027-03-01', 10000, 10000, 'kg', 1),
    ('PG2609040001', 'HH01000002', 'LOT-2609-02', '2026-09-01', '2027-03-01', 5000, 5000, 'kg', 1),
    ('PG2609070002', 'HH01000003', 'LOT-2609-03', '2026-09-01', '2027-03-01', 8000, 8000, 'kg', 1),
    ('PG2609070002', 'HH01000004', 'LOT-2609-04', '2026-09-01', '2027-03-01', 4000, 4000, 'kg', 1),
    ('PG2609100003', 'HH05000004', 'LOT-2609-01', '2026-09-01', '2027-03-01', 200, 200, 'bao', 25),
    ('PG2609100003', 'HH05000005', 'LOT-2609-02', '2026-09-01', '2027-03-01', 150, 150, 'bao', 25),
    ('PG2609130004', 'HH05000001', 'LOT-2609-01', '2026-09-01', '2027-03-01', 5000, 5000, 'bao', 1),
    ('PG2609130004', 'HH05000002', 'LOT-2609-02', '2026-09-01', '2027-03-01', 3000, 3000, 'bao', 1),
    ('PG2610047001', 'HH01000001', 'LOT-2610-01', '2026-10-01', '2027-04-01', 10000, 10000, 'kg', 1),
    ('PG2610047001', 'HH01000002', 'LOT-2610-02', '2026-10-01', '2027-04-01', 5000, 5000, 'kg', 1),
    ('PG2610077002', 'HH01000003', 'LOT-2610-03', '2026-10-01', '2027-04-01', 8000, 8000, 'kg', 1),
    ('PG2610077002', 'HH01000004', 'LOT-2610-04', '2026-10-01', '2027-04-01', 4000, 4000, 'kg', 1),
    ('PG2610107003', 'HH05000004', 'LOT-2610-01', '2026-10-01', '2027-04-01', 200, 200, 'bao', 25),
    ('PG2610107003', 'HH05000005', 'LOT-2610-02', '2026-10-01', '2027-04-01', 150, 150, 'bao', 25),
    ('PG2610137004', 'HH05000001', 'LOT-2610-01', '2026-10-01', '2027-04-01', 5000, 5000, 'bao', 1),
    ('PG2610137004', 'HH05000002', 'LOT-2610-02', '2026-10-01', '2027-04-01', 3000, 3000, 'bao', 1),
    ('PG2611048001', 'HH01000001', 'LOT-2611-01', '2026-11-01', '2027-05-01', 10000, 10000, 'kg', 1),
    ('PG2611048001', 'HH01000002', 'LOT-2611-02', '2026-11-01', '2027-05-01', 5000, 5000, 'kg', 1),
    ('PG2611078002', 'HH01000003', 'LOT-2611-03', '2026-11-01', '2027-05-01', 8000, 8000, 'kg', 1),
    ('PG2611078002', 'HH01000004', 'LOT-2611-04', '2026-11-01', '2027-05-01', 4000, 4000, 'kg', 1),
    ('PG2611108003', 'HH05000004', 'LOT-2611-01', '2026-11-01', '2027-05-01', 200, 200, 'bao', 25),
    ('PG2611108003', 'HH05000005', 'LOT-2611-02', '2026-11-01', '2027-05-01', 150, 150, 'bao', 25),
    ('PG2611138004', 'HH05000001', 'LOT-2611-01', '2026-11-01', '2027-05-01', 5000, 5000, 'bao', 1),
    ('PG2611138004', 'HH05000002', 'LOT-2611-02', '2026-11-01', '2027-05-01', 3000, 3000, 'bao', 1);

-- [11/38] PhieuTiepNhan | 57 dong
-- Nguồn NCC xor nguồn xưởng, đủ 5 trạng thái
INSERT INTO `PhieuTiepNhan` (`maPhieuTiepNhan`, `maPhieuGiao`, `maXuong`, `maViTriTam`, `maNhanVienTiepNhan`, `ngayTiepNhan`, `trangThai`, `ghiChu`) VALUES
  ('PTN2611010001', 'PG2611010001', NULL, 'VT010000010007', 'NV000009', '2026-10-18 09:30:00', 'Đã kiểm định', 'Tiếp nhận thử nghiệm: fromRawMain'),
  ('PTN2611020001', 'PG2611020001', NULL, 'VT010000010007', 'NV000009', '2026-10-19 09:30:00', 'Đã kiểm định', 'Tiếp nhận thử nghiệm: fromRawExtra'),
  ('PTN2611020002', 'PG2611020002', NULL, 'VT010000010049', 'NV000013', '2026-10-19 09:30:00', 'Đã kiểm định', 'Tiếp nhận thử nghiệm: fromAdditive'),
  ('PTN2611030001', 'PG2611030001', NULL, 'VT010000010067', 'NV000015', '2026-10-20 09:30:00', 'Đã kiểm định', 'Tiếp nhận thử nghiệm: fromPackaging'),
  ('PTN2611030002', 'PG2611030002', NULL, 'VT010000010007', 'NV000009', '2026-10-20 09:30:00', 'Đã kiểm định', 'Tiếp nhận thử nghiệm: fromNewRaw'),
  ('PTN2611040001', 'PG2611040001', NULL, 'VT010000010007', 'NV000009', '2026-10-21 09:30:00', 'Đã từ chối tiếp nhận', 'Tiếp nhận thử nghiệm: fromRejected'),
  ('PTN2611050001', 'PG2611050001', NULL, 'VT010000010007', 'NV000009', '2026-10-22 09:30:00', 'Đang kiểm định', 'Tiếp nhận thử nghiệm: fromPartial'),
  ('PTN2611060001', 'PG2611060001', NULL, 'VT010000010007', 'NV000009', '2026-10-23 09:30:00', 'Chờ kiểm định', 'Tiếp nhận thử nghiệm: fromWaiting'),
  ('PTN2611050002', NULL, 'XSX000001', 'VT010000010025', 'NV000011', '2026-10-22 09:30:00', 'Đã kiểm định', 'Tiếp nhận thử nghiệm: fromFactory1'),
  ('PTN2611050003', NULL, 'XSX000002', 'VT010000010025', 'NV000011', '2026-10-22 09:30:00', 'Đã kiểm định', 'Tiếp nhận thử nghiệm: fromFactory2'),
  ('PTN2611060002', NULL, 'XSX000003', 'VT010000010025', 'NV000011', '2026-10-23 09:30:00', 'Đã hủy', 'Tiếp nhận thử nghiệm: factoryCanceled'),
  ('PTN2610050012', 'PG2610050010', NULL, 'VT010000010049', 'NV000013', '2026-10-05 08:30:00', 'Đã kiểm định', 'Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),
  ('PTN2610060013', 'PG2610060011', NULL, 'VT010000010049', 'NV000013', '2026-10-06 08:30:00', 'Đã kiểm định', 'Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),
  ('PTN2610080014', 'PG2610080012', NULL, 'VT010000010049', 'NV000013', '2026-10-08 08:30:00', 'Đã kiểm định', 'Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),
  ('PTN2610100015', 'PG2610100013', NULL, 'VT010000010049', 'NV000013', '2026-10-10 08:30:00', 'Đã kiểm định', 'Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),
  ('PTN2610120016', 'PG2610120014', NULL, 'VT010000010049', 'NV000013', '2026-10-12 08:30:00', 'Đã kiểm định', 'Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),
  ('PTN2610200017', 'PG2610200015', NULL, 'VT010000010049', 'NV000013', '2026-10-20 08:30:00', 'Đã kiểm định', 'Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),
  ('PTN2610210018', 'PG2610210016', NULL, 'VT010000010049', 'NV000013', '2026-10-21 08:30:00', 'Đã kiểm định', 'Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),
  ('PTN2610230019', 'PG2610230017', NULL, 'VT010000010049', 'NV000013', '2026-10-23 08:30:00', 'Đã kiểm định', 'Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),
  ('PTN2610220020', 'PG2610220018', NULL, 'VT010000010049', 'NV000013', '2026-10-22 08:30:00', 'Đã kiểm định', 'Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),
  ('PTN2610220021', 'PG2610220019', NULL, 'VT010000010049', 'NV000013', '2026-10-22 08:30:00', 'Đã kiểm định', 'Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),
  ('PTN2610230022', 'PG2610230020', NULL, 'VT010000010049', 'NV000013', '2026-10-23 08:30:00', 'Đã kiểm định', 'Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),
  ('PTN2610140023', NULL, 'XSX000001', 'VT010000010085', 'NV000017', '2026-10-14 08:30:00', 'Đã kiểm định', 'Tiếp nhận thành phẩm/bán thành phẩm từ xưởng sản xuất'),
  ('PTN2610150024', NULL, 'XSX000001', 'VT010000010085', 'NV000017', '2026-10-15 08:30:00', 'Đã kiểm định', 'Tiếp nhận thành phẩm/bán thành phẩm từ xưởng sản xuất'),
  ('PTN2610160025', NULL, 'XSX000001', 'VT010000010085', 'NV000017', '2026-10-16 08:30:00', 'Đã kiểm định', 'Tiếp nhận thành phẩm/bán thành phẩm từ xưởng sản xuất'),
  ('PTN2610170026', NULL, 'XSX000001', 'VT010000010085', 'NV000017', '2026-10-17 08:30:00', 'Đã kiểm định', 'Tiếp nhận thành phẩm/bán thành phẩm từ xưởng sản xuất'),
  ('PTN2610180027', NULL, 'XSX000002', 'VT010000010085', 'NV000017', '2026-10-18 08:30:00', 'Đã kiểm định', 'Tiếp nhận thành phẩm/bán thành phẩm từ xưởng sản xuất'),
  ('PTN2610190028', NULL, 'XSX000001', 'VT010000010085', 'NV000017', '2026-10-19 08:30:00', 'Đã kiểm định', 'Tiếp nhận thành phẩm/bán thành phẩm từ xưởng sản xuất'),
  ('PTN2610240001', 'PG2610240001', NULL, 'VT010000010007', 'NV000009', '2026-10-24 08:30:00', 'Đã kiểm định', 'Tiếp nhận lô ngô cận hạn, ưu tiên xuất sớm theo FEFO'),
  ('PTN2610240002', NULL, 'XSX000001', 'VT010000010025', 'NV000011', '2026-10-24 08:30:00', 'Đã kiểm định', 'Tiếp nhận mẻ cám heo con cận hạn demo FEFO'),
  ('PTN2610250001', 'PG2610250001', NULL, 'VT010000010007', 'NV000009', '2026-10-25 08:30:00', 'Đang kiểm định', 'Hàng nằm tại sàn đệm tiếp nhận, chưa nhập kho'),
  ('PTN2610240003', 'PG2610240002', NULL, 'VT010000010007', 'NV000009', '2026-10-24 08:30:00', 'Đã từ chối tiếp nhận', 'Đã lập biên bản không đạt chất lượng KCS'),
    ('PTN2607040001', 'PG2607040001', NULL, 'VT010000010007', 'NV000009', '2026-07-04 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000001'),
    ('PTN2607070002', 'PG2607070002', NULL, 'VT010000020008', 'NV000009', '2026-07-07 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000002'),
    ('PTN2607100003', 'PG2607100003', NULL, 'VT010000010049', 'NV000013', '2026-07-10 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000003'),
    ('PTN2607130004', 'PG2607130004', NULL, 'VT010000010049', 'NV000013', '2026-07-13 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000004'),
    ('PTN2607160090', NULL, 'XSX000002', 'VT010000010025', 'NV000011', '2026-07-16 08:00:00', 'Đã kiểm định', 'Tiếp nhận thành phẩm từ XSX000002'),
    ('PTN2608040001', 'PG2608040001', NULL, 'VT010000010007', 'NV000009', '2026-08-04 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000003'),
    ('PTN2608070002', 'PG2608070002', NULL, 'VT010000020008', 'NV000009', '2026-08-07 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000004'),
    ('PTN2608100003', 'PG2608100003', NULL, 'VT010000010049', 'NV000013', '2026-08-10 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000005'),
    ('PTN2608130004', 'PG2608130004', NULL, 'VT010000010049', 'NV000013', '2026-08-13 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000006'),
    ('PTN2608160090', NULL, 'XSX000003', 'VT010000010025', 'NV000011', '2026-08-16 08:00:00', 'Đã kiểm định', 'Tiếp nhận thành phẩm từ XSX000003'),
    ('PTN2609040001', 'PG2609040001', NULL, 'VT010000010007', 'NV000009', '2026-09-04 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000005'),
    ('PTN2609070002', 'PG2609070002', NULL, 'VT010000020008', 'NV000009', '2026-09-07 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000006'),
    ('PTN2609100003', 'PG2609100003', NULL, 'VT010000010049', 'NV000013', '2026-09-10 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000007'),
    ('PTN2609130004', 'PG2609130004', NULL, 'VT010000010049', 'NV000013', '2026-09-13 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000008'),
    ('PTN2609160090', NULL, 'XSX000001', 'VT010000010025', 'NV000011', '2026-09-16 08:00:00', 'Đã kiểm định', 'Tiếp nhận thành phẩm từ XSX000001'),
    ('PTN2610047001', 'PG2610047001', NULL, 'VT010000010007', 'NV000009', '2026-10-04 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000007'),
    ('PTN2610077002', 'PG2610077002', NULL, 'VT010000020008', 'NV000009', '2026-10-07 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000008'),
    ('PTN2610107003', 'PG2610107003', NULL, 'VT010000010049', 'NV000013', '2026-10-10 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000009'),
    ('PTN2610137004', 'PG2610137004', NULL, 'VT010000010049', 'NV000013', '2026-10-13 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000010'),
    ('PTN2610167090', NULL, 'XSX000002', 'VT010000010025', 'NV000011', '2026-10-16 08:00:00', 'Đã kiểm định', 'Tiếp nhận thành phẩm từ XSX000002'),
    ('PTN2611048001', 'PG2611048001', NULL, 'VT010000010007', 'NV000009', '2026-11-04 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000009'),
    ('PTN2611078002', 'PG2611078002', NULL, 'VT010000020008', 'NV000009', '2026-11-07 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000010'),
    ('PTN2611108003', 'PG2611108003', NULL, 'VT010000010049', 'NV000013', '2026-11-10 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000011'),
    ('PTN2611138004', 'PG2611138004', NULL, 'VT010000010049', 'NV000013', '2026-11-13 08:30:00', 'Đã kiểm định', 'Tiếp nhận hàng từ NCC000012'),
    ('PTN2611168090', NULL, 'XSX000003', 'VT010000010025', 'NV000011', '2026-11-16 08:00:00', 'Đã kiểm định', 'Tiếp nhận thành phẩm từ XSX000003');

-- [12/38] LoHang | 96 dong
-- Đủ 4 trạng thái QC và 5 trạng thái vòng đời; hạn sử dụng tính từ ngày sản xuất
INSERT INTO `LoHang` (`maLoHang`, `maHangHoa`, `maPhieuTiepNhan`, `soLoNhaCungCap`, `ngaySanXuat`, `ngayHetHan`, `soLuongBanDau`, `trangThaiQC`, `trangThaiVongDoi`, `ngayTao`) VALUES
  ('LO2611010001', 'HH01000001', 'PTN2611010001', 'NGO-2611-A', '2026-10-01', '2027-04-01', 12000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-18 10:00:00'),
  ('LO2611010002', 'HH01000001', 'PTN2611010001', 'NGO-2611-B', '2026-09-01', '2026-12-15', 1000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-18 10:00:00'),
  ('LO2611010003', 'HH01000002', 'PTN2611010001', 'DAU-2611-A', '2026-10-15', '2027-04-15', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-18 10:00:00'),
  ('LO2611020001', 'HH01000003', 'PTN2611020001', 'GAO-2611-A', '2026-10-20', '2027-01-20', 3200, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-19 10:00:00'),
  ('LO2611020002', 'HH01000004', 'PTN2611020001', 'BOTCA-2611-A', '2026-10-25', '2027-01-25', 1000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-19 10:00:00'),
  ('LO2611020003', 'HH01000001', 'PTN2611020001', 'NGO-HSD-CU', '2026-07-01', '2026-10-20', 300, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-19 10:00:00'),
  ('LO2611020004', 'HH01000002', 'PTN2611020001', 'DAU-KHONGDAT', '2026-09-03', '2027-01-03', 250, 'Đã kiểm tra không đạt', 'Đã tạo', '2026-10-19 10:00:00'),
  ('LO2611020005', 'HH05000001', 'PTN2611020002', 'PREMIX-2611-A', '2026-10-20', '2027-04-20', 2500, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-19 10:00:00'),
  ('LO2611020006', 'HH05000002', 'PTN2611020002', 'MEN-2611-A', '2026-10-18', '2027-02-18', 400, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-19 10:00:00'),
  ('LO2611020007', 'HH05000003', 'PTN2611020002', 'CHONGMOC-TAIKIEM', '2026-10-18', '2027-01-18', 120, 'Chờ kiểm tra', 'Đã tạo', '2026-10-19 10:00:00'),
  ('LO2611030001', 'HH04000001', 'PTN2611030001', 'BAO-2611-A', '2026-10-25', '2028-01-25', 120, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-20 10:00:00'),
  ('LO2611030002', 'HH04000002', 'PTN2611030001', 'THUNG-2611-A', '2026-10-25', '2028-01-25', 260, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-20 10:00:00'),
  ('LO2611030003', 'HH01000001', 'PTN2611030002', 'NGO-2611-CANHAN', '2026-09-15', '2026-11-17', 500, 'Đã đạt chuẩn', 'Đã xuất hết', '2026-10-20 10:00:00'),
  ('LO2611030004', 'HH01000001', 'PTN2611030002', 'NGO-2611-XUATHET', '2026-10-15', '2026-11-11', 250, 'Đã đạt chuẩn', 'Đã xuất hết', '2026-10-20 10:00:00'),
  ('LO2611030005', 'HH01000001', 'PTN2611030002', 'NGO-2611-DUPHONG', '2026-10-16', '2027-03-16', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-20 10:00:00'),
  ('LO2611040001', 'HH01000002', 'PTN2611040001', 'DAU-LOI-2611', '2026-10-10', '2027-04-10', 300, 'Đã kiểm tra không đạt', 'Đã xuất hết', '2026-10-21 10:00:00'),
  ('LO2611050001', 'HH01000003', 'PTN2611050001', 'GAO-CHO-CAN', '2026-10-19', '2027-02-19', 480, 'Chờ kiểm tra', 'Đã tạo', '2026-10-22 10:00:00'),
  ('LO2611050002', 'HH02000001', 'PTN2611050002', NULL, '2026-10-21', '2027-02-04', 4000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-22 10:00:00'),
  ('LO2611050003', 'HH02000002', 'PTN2611050002', NULL, '2026-10-21', '2027-03-04', 3000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-22 10:00:00'),
  ('LO2611050004', 'HH03000001', 'PTN2611050003', NULL, '2026-10-22', '2026-12-05', 600, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-22 10:00:00'),
  ('LO2611050005', 'HH03000001', 'PTN2611050003', NULL, '2026-10-22', '2026-12-05', 50, 'Đã đạt chuẩn', 'Đã tiêu hủy', '2026-10-22 10:00:00'),
  ('LO2611060001', 'HH02000001', 'PTN2611050002', NULL, '2026-10-22', '2027-02-05', 100, 'Đã đạt chuẩn', 'Đã tạo', '2026-10-23 10:00:00'),
  ('LO2611060002', 'HH01000004', 'PTN2611050001', NULL, '2026-10-19', '2027-01-19', 125, 'Chờ kiểm tra', 'Đã tạo', '2026-10-23 10:00:00'),
  ('LO2610050024', 'HH01000005', 'PTN2610050012', 'SAN-2610-01', '2026-09-20', '2027-03-20', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-05 09:00:00'),
  ('LO2610050025', 'HH01000015', 'PTN2610050012', 'BAP-2610-01', '2026-09-22', '2027-03-22', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-05 09:00:00'),
  ('LO2610060026', 'HH01000006', 'PTN2610060013', 'BOTSAN-2610-01', '2026-09-25', '2027-03-25', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-06 09:00:00'),
  ('LO2610080027', 'HH01000007', 'PTN2610080014', 'DAUTUONG-2610-01', '2026-09-26', '2027-03-26', 3000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-08 09:00:00'),
  ('LO2610100028', 'HH01000008', 'PTN2610100015', 'CAIDAU-2610-01', '2026-09-28', '2027-03-28', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-10 09:00:00'),
  ('LO2610100029', 'HH01000009', 'PTN2610100015', 'HUONGDUONG-2610-01', '2026-09-28', '2027-03-28', 1500, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-10 09:00:00'),
  ('LO2610100030', 'HH01000013', 'PTN2610100015', 'DAUNANH-2610-01', '2026-09-29', '2027-03-29', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-10 09:00:00'),
  ('LO2610100031', 'HH01000014', 'PTN2610100015', 'DAUCO-2610-01', '2026-09-29', '2027-03-29', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-10 09:00:00'),
  ('LO2610120032', 'HH01000010', 'PTN2610120016', 'BOTCA-2610-01', '2026-09-30', '2027-01-30', 3000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-12 09:00:00'),
  ('LO2610120033', 'HH01000011', 'PTN2610120016', 'THITXUONG-2610-01', '2026-09-30', '2027-01-30', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-12 09:00:00'),
  ('LO2610120034', 'HH01000012', 'PTN2610120016', 'GIACAM-2610-01', '2026-09-30', '2027-01-30', 1500, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-12 09:00:00'),
  ('LO2610200035', 'HH04000004', 'PTN2610200017', 'JUMBO-2610-01', '2026-10-15', '2028-10-15', 1250, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-20 09:00:00'),
  ('LO2610210036', 'HH04000005', 'PTN2610210018', 'PE25-2610-01', '2026-10-16', '2028-10-16', 1000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-21 09:00:00'),
  ('LO2610210037', 'HH04000007', 'PTN2610210018', 'CARTON-2610-01', '2026-10-16', '2028-10-16', 1000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-21 09:00:00'),
  ('LO2610210038', 'HH04000018', 'PTN2610210018', 'CHIMAY-2610-01', '2026-10-16', '2028-10-16', 1200, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-21 09:00:00'),
  ('LO2610230039', 'HH05000003', 'PTN2610230019', 'PREMIX-TS-2610', '2026-10-19', '2027-04-19', 1000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-23 09:00:00'),
  ('LO2610220040', 'HH05000004', 'PTN2610220020', 'LYS-2610-01', '2026-10-18', '2027-04-18', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-22 09:00:00'),
  ('LO2610220041', 'HH05000005', 'PTN2610220021', 'MET-2610-01', '2026-10-18', '2027-04-18', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-22 09:00:00'),
  ('LO2610230042', 'HH05000006', 'PTN2610230022', 'PHYTASE-2610-01', '2026-10-19', '2027-04-19', 1500, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-23 09:00:00'),
  ('LO2610140043', 'HH02000003', 'PTN2610140023', NULL, '2026-10-12', '2027-01-10', 1750, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-14 09:00:00'),
  ('LO2610140044', 'HH02000004', 'PTN2610140023', NULL, '2026-10-12', '2027-01-10', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-14 09:00:00'),
  ('LO2610150045', 'HH02000007', 'PTN2610150024', NULL, '2026-10-13', '2027-01-11', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-15 09:00:00'),
  ('LO2610150046', 'HH02000008', 'PTN2610150024', NULL, '2026-10-13', '2027-01-11', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-15 09:00:00'),
  ('LO2610160047', 'HH02000009', 'PTN2610160025', NULL, '2026-10-14', '2027-01-12', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-16 09:00:00'),
  ('LO2610160048', 'HH02000010', 'PTN2610160025', NULL, '2026-10-14', '2027-01-12', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-16 09:00:00'),
  ('LO2610170049', 'HH02000012', 'PTN2610170026', NULL, '2026-10-15', '2027-01-13', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-17 09:00:00'),
  ('LO2610170050', 'HH02000013', 'PTN2610170026', NULL, '2026-10-15', '2027-01-13', 2000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-17 09:00:00'),
  ('LO2610180051', 'HH02000014', 'PTN2610180027', NULL, '2026-10-16', '2027-01-14', 1250, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-18 09:00:00'),
  ('LO2610180052', 'HH02000015', 'PTN2610180027', NULL, '2026-10-16', '2027-01-14', 1250, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-18 09:00:00'),
  ('LO2610190053', 'HH03000002', 'PTN2610190028', NULL, '2026-10-18', '2026-11-17', 3000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-19 09:00:00'),
  ('LO2610190054', 'HH03000004', 'PTN2610190028', NULL, '2026-10-18', '2026-11-17', 3000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-19 09:00:00'),
  ('LO2610190055', 'HH03000007', 'PTN2610190028', NULL, '2026-10-18', '2026-11-17', 3500, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-19 09:00:00'),
  ('LO2610190056', 'HH03000008', 'PTN2610190028', NULL, '2026-10-18', '2026-11-17', 3000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-19 09:00:00'),
  ('LO2610190057', 'HH03000009', 'PTN2610190028', NULL, '2026-10-18', '2026-11-17', 3000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-19 09:00:00'),
  ('LO2610240001', 'HH01000001', 'PTN2610240001', 'NGO-FEFO-2610', '2026-06-01', '2026-11-28', 500, 'Đã đạt chuẩn', 'Sắp hết hạn', '2026-10-24 09:00:00'),
  ('LO2610240002', 'HH02000001', 'PTN2610240002', NULL, '2026-08-05', '2026-12-05', 400, 'Đã đạt chuẩn', 'Sắp hết hạn', '2026-10-24 09:00:00'),
  ('LO2610250001', 'HH01000001', 'PTN2610250001', 'NGO-CHOQC-01', '2026-09-25', '2027-03-25', 1000, 'Chờ kiểm tra', 'Đã tạo', '2026-10-25 09:00:00'),
  -- LO2610240003: Kịch bản hàng không đạt QC (nhiễm nấm mốc Aflatoxin), bị từ chối nhập tại PTN2610240003, cách ly tạm tại khu tiếp nhận VT010000010007 chờ trả NCC, không ghi nhận tồn kho chính thức
  ('LO2610240003', 'HH01000002', 'PTN2610240003', 'CAM-REJECT-01', '2026-09-20', '2027-01-20', 500, 'Đã kiểm tra không đạt', 'Đang cách ly', '2026-10-24 09:00:00'),
    ('LO2607040001', 'HH01000001', 'PTN2607040001', 'LOT-2607-01', '2026-07-01', '2027-01-01', 10000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-07-04 09:00:00'),
    ('LO2607040002', 'HH01000002', 'PTN2607040001', 'LOT-2607-02', '2026-07-01', '2027-01-01', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-07-04 09:00:00'),
    ('LO2607070003', 'HH01000003', 'PTN2607070002', 'LOT-2607-03', '2026-07-01', '2027-01-01', 8000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-07-07 09:00:00'),
    ('LO2607070004', 'HH01000004', 'PTN2607070002', 'LOT-2607-04', '2026-07-01', '2027-01-01', 4000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-07-07 09:00:00'),
    ('LO2607100005', 'HH05000004', 'PTN2607100003', 'LOT-2607-01', '2026-07-01', '2027-01-01', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-07-10 09:00:00'),
    ('LO2607130007', 'HH05000001', 'PTN2607130004', 'LOT-2607-01', '2026-07-01', '2027-01-01', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-07-13 09:00:00'),
    ('LO2607160090', 'HH02000001', 'PTN2607160090', 'LOT-WS-2607', '2026-07-15', '2027-01-15', 500, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-07-16 08:30:00'),
    ('LO2608040001', 'HH01000001', 'PTN2608040001', 'LOT-2608-01', '2026-08-01', '2027-02-01', 10000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-08-04 09:00:00'),
    ('LO2608040002', 'HH01000002', 'PTN2608040001', 'LOT-2608-02', '2026-08-01', '2027-02-01', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-08-04 09:00:00'),
    ('LO2608070003', 'HH01000003', 'PTN2608070002', 'LOT-2608-03', '2026-08-01', '2027-02-01', 8000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-08-07 09:00:00'),
    ('LO2608070004', 'HH01000004', 'PTN2608070002', 'LOT-2608-04', '2026-08-01', '2027-02-01', 4000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-08-07 09:00:00'),
    ('LO2608100005', 'HH05000004', 'PTN2608100003', 'LOT-2608-01', '2026-08-01', '2027-02-01', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-08-10 09:00:00'),
    ('LO2608130007', 'HH05000001', 'PTN2608130004', 'LOT-2608-01', '2026-08-01', '2027-02-01', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-08-13 09:00:00'),
    ('LO2608160090', 'HH02000002', 'PTN2608160090', 'LOT-WS-2608', '2026-08-15', '2027-02-15', 500, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-08-16 08:30:00'),
    ('LO2609040001', 'HH01000001', 'PTN2609040001', 'LOT-2609-01', '2026-09-01', '2027-03-01', 10000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-09-04 09:00:00'),
    ('LO2609040002', 'HH01000002', 'PTN2609040001', 'LOT-2609-02', '2026-09-01', '2027-03-01', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-09-04 09:00:00'),
    ('LO2609070003', 'HH01000003', 'PTN2609070002', 'LOT-2609-03', '2026-09-01', '2027-03-01', 8000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-09-07 09:00:00'),
    ('LO2609070004', 'HH01000004', 'PTN2609070002', 'LOT-2609-04', '2026-09-01', '2027-03-01', 4000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-09-07 09:00:00'),
    ('LO2609100005', 'HH05000004', 'PTN2609100003', 'LOT-2609-01', '2026-09-01', '2027-03-01', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-09-10 09:00:00'),
    ('LO2609130007', 'HH05000001', 'PTN2609130004', 'LOT-2609-01', '2026-09-01', '2027-03-01', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-09-13 09:00:00'),
    ('LO2609160090', 'HH02000003', 'PTN2609160090', 'LOT-WS-2609', '2026-09-15', '2027-03-15', 500, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-09-16 08:30:00'),
    ('LO2610047001', 'HH01000001', 'PTN2610047001', 'LOT-2610-01', '2026-10-01', '2027-04-01', 10000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-04 09:00:00'),
    ('LO2610047002', 'HH01000002', 'PTN2610047001', 'LOT-2610-02', '2026-10-01', '2027-04-01', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-04 09:00:00'),
    ('LO2610077003', 'HH01000003', 'PTN2610077002', 'LOT-2610-03', '2026-10-01', '2027-04-01', 8000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-07 09:00:00'),
    ('LO2610077004', 'HH01000004', 'PTN2610077002', 'LOT-2610-04', '2026-10-01', '2027-04-01', 4000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-07 09:00:00'),
    ('LO2610107005', 'HH05000004', 'PTN2610107003', 'LOT-2610-01', '2026-10-01', '2027-04-01', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-10 09:00:00'),
    ('LO2610137007', 'HH05000001', 'PTN2610137004', 'LOT-2610-01', '2026-10-01', '2027-04-01', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-13 09:00:00'),
    ('LO2610167090', 'HH02000004', 'PTN2610167090', 'LOT-WS-2610', '2026-10-15', '2027-04-15', 500, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-10-16 08:30:00'),
    ('LO2611048001', 'HH01000001', 'PTN2611048001', 'LOT-2611-01', '2026-11-01', '2027-05-01', 10000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-11-04 09:00:00'),
    ('LO2611048002', 'HH01000002', 'PTN2611048001', 'LOT-2611-02', '2026-11-01', '2027-05-01', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-11-04 09:00:00'),
    ('LO2611078003', 'HH01000003', 'PTN2611078002', 'LOT-2611-03', '2026-11-01', '2027-05-01', 8000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-11-07 09:00:00'),
    ('LO2611078004', 'HH01000004', 'PTN2611078002', 'LOT-2611-04', '2026-11-01', '2027-05-01', 4000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-11-07 09:00:00'),
    ('LO2611108005', 'HH05000004', 'PTN2611108003', 'LOT-2611-01', '2026-11-01', '2027-05-01', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-11-10 09:00:00'),
    ('LO2611138007', 'HH05000001', 'PTN2611138004', 'LOT-2611-01', '2026-11-01', '2027-05-01', 5000, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-11-13 09:00:00'),
    ('LO2611168090', 'HH02000005', 'PTN2611168090', 'LOT-WS-2611', '2026-11-15', '2027-05-15', 500, 'Đã đạt chuẩn', 'Đang lưu kho', '2026-11-16 08:30:00');

-- [13/38] TieuChiKiemTra | 10 dong
INSERT INTO `TieuChiKiemTra` (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`) VALUES
  ('TC000001', 'Độ ẩm nguyên liệu', 'Nguyên liệu', '%', 0, 14, 'Sấy kiểm tra'),
  ('TC000002', 'Protein thô', 'Nguyên liệu', '%', 18, NULL, 'Phân tích nhanh'),
  ('TC000003', 'Độc tố aflatoxin', 'Chung', 'ppb', NULL, 20, 'Sắc ký'),
  ('TC000004', 'Cảm quan màu sắc', 'Chung', 'dinh_tinh', NULL, NULL, 'Quan sát'),
  ('TC000005', 'Mùi lạ hoặc mốc', 'Chung', 'dinh_tinh', NULL, NULL, 'Đánh giá cảm quan'),
  ('TC000006', 'Độ đồng đều phối trộn', 'Thành phẩm', '%', 90, 100, 'Lấy mẫu nhiều điểm'),
  ('TC000007', 'Tạp chất phụ gia', 'Phụ gia', 'ppm', NULL, 5, 'Phân tích'),
  ('TC000008', 'Hoạt tính men', 'Phụ gia', 'CFU/g', 1000000, NULL, 'Nuôi cấy'),
  ('TC000009', 'Độ nguyên vẹn bao bì', 'Chung', 'dinh_tinh', NULL, NULL, 'Quan sát bao bì'),
  ('TC000010', 'Độ mịn phối trộn', 'Thành phẩm', '%', 75, 95, 'Phân tích cỡ hạt');

-- [14/38] BienBanKiemDinhChatLuong | 104 dong
-- Kiểm định nhiều lần cùng một lô, có chờ duyệt/từ chối/kiểm lại
INSERT INTO `BienBanKiemDinhChatLuong` (`maBienBan`, `maLoHang`, `maNhanVienQC`, `ngayKiemDinh`, `ketLuan`, `lyDoKhongDat`, `maNhanVienDuyet`, `ngayXacNhan`, `trangThai`, `lyDoTuChoiDuyet`, `ghiChu`) VALUES
  ('BBKDCL2611010001', 'LO2611010001', 'NV000018', '2026-10-18 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-18 14:00:00', 'Chờ duyệt', NULL, 'Lần kiểm sơ bộ, yêu cầu kiểm lại trước duyệt'),
  ('BBKDCL2611010002', 'LO2611010001', 'NV000018', '2026-10-18 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-18 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô rawA'),
  ('BBKDCL2611010003', 'LO2611010002', 'NV000018', '2026-10-18 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-18 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô rawB'),
  ('BBKDCL2611010004', 'LO2611010003', 'NV000018', '2026-10-18 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-18 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô soy'),
  ('BBKDCL2611020001', 'LO2611020001', 'NV000018', '2026-10-19 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-19 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô rice'),
  ('BBKDCL2611020002', 'LO2611020002', 'NV000018', '2026-10-19 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-19 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô fish'),
  ('BBKDCL2611020003', 'LO2611020003', 'NV000018', '2026-10-19 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-19 14:00:00', 'Đã duyệt', NULL, 'Đạt ở thời điểm nhận; sau đó hết hạn theo thời gian'),
  ('BBKDCL2611020004', 'LO2611020004', 'NV000018', '2026-10-19 11:00:00', 'Không đạt', 'Độ ẩm cao, có mốc và mùi lạ', 'NV000003', '2026-10-19 14:00:00', 'Đã từ chối', 'Độ ẩm cao 17.3%, có mốc và mùi lạ, không đạt chuẩn nhập kho', 'Kiểm định lô badQC'),
  ('BBKDCL2611020005', 'LO2611020005', 'NV000020', '2026-10-19 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-19 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô premix'),
  ('BBKDCL2611020006', 'LO2611020006', 'NV000020', '2026-10-19 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-19 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô enzyme'),
  ('BBKDCL2611020007', 'LO2611020007', 'NV000020', '2026-10-19 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-19 14:00:00', 'Chờ duyệt', NULL, 'Chờ kiểm nghiệm lại từ mẫu mới'),
  ('BBKDCL2611030001', 'LO2611030001', 'NV000020', '2026-10-20 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-20 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô bag'),
  ('BBKDCL2611030002', 'LO2611030002', 'NV000020', '2026-10-20 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-20 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô carton'),
  ('BBKDCL2611030003', 'LO2611030003', 'NV000018', '2026-10-20 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-20 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô soon'),
  ('BBKDCL2611030004', 'LO2611030004', 'NV000018', '2026-10-20 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-20 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô consumed'),
  ('BBKDCL2611030005', 'LO2611030005', 'NV000018', '2026-10-20 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-20 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô backup'),
  ('BBKDCL2611040001', 'LO2611040001', 'NV000018', '2026-10-21 11:00:00', 'Không đạt', 'Nhiễm mốc, không đạt điều kiện nhập kho', 'NV000003', '2026-10-21 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô rejected'),
  ('BBKDCL2611050002', 'LO2611050002', 'NV000019', '2026-10-22 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-22 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô finishedPig'),
  ('BBKDCL2611050003', 'LO2611050003', 'NV000019', '2026-10-22 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-22 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô finishedChicken'),
  ('BBKDCL2611050004', 'LO2611050004', 'NV000020', '2026-10-22 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-22 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô semi'),
  ('BBKDCL2611050005', 'LO2611050005', 'NV000020', '2026-10-22 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-22 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô destroy'),
  ('BBKDCL2611060001', 'LO2611060001', 'NV000019', '2026-10-23 11:00:00', 'Đạt', NULL, 'NV000003', '2026-10-23 14:00:00', 'Đã duyệt', NULL, 'Kiểm định lô pendingPutaway'),
  ('BBKDCL2610050025', 'LO2610050024', 'NV000018', '2026-10-05 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-05 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610050026', 'LO2610050025', 'NV000018', '2026-10-05 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-05 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610060027', 'LO2610060026', 'NV000018', '2026-10-06 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-06 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610080028', 'LO2610080027', 'NV000018', '2026-10-08 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-08 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610100029', 'LO2610100028', 'NV000018', '2026-10-10 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-10 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610100030', 'LO2610100029', 'NV000018', '2026-10-10 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-10 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610100031', 'LO2610100030', 'NV000018', '2026-10-10 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-10 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610100032', 'LO2610100031', 'NV000018', '2026-10-10 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-10 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610120033', 'LO2610120032', 'NV000018', '2026-10-12 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-12 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610120034', 'LO2610120033', 'NV000018', '2026-10-12 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-12 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610120035', 'LO2610120034', 'NV000018', '2026-10-12 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-12 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610200036', 'LO2610200035', 'NV000020', '2026-10-20 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-20 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610210037', 'LO2610210036', 'NV000020', '2026-10-21 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-21 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610210038', 'LO2610210037', 'NV000020', '2026-10-21 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-21 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610210039', 'LO2610210038', 'NV000020', '2026-10-21 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-21 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610230040', 'LO2610230039', 'NV000020', '2026-10-23 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-23 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610220041', 'LO2610220040', 'NV000020', '2026-10-22 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-22 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610220042', 'LO2610220041', 'NV000020', '2026-10-22 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-22 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610230043', 'LO2610230042', 'NV000020', '2026-10-23 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-23 13:30:00', 'Đã duyệt', NULL, 'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),
  ('BBKDCL2610140044', 'LO2610140043', 'NV000019', '2026-10-14 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-14 13:30:00', 'Đã duyệt', NULL, 'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),
  ('BBKDCL2610140045', 'LO2610140044', 'NV000019', '2026-10-14 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-14 13:30:00', 'Đã duyệt', NULL, 'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),
  ('BBKDCL2610150046', 'LO2610150045', 'NV000019', '2026-10-15 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-15 13:30:00', 'Đã duyệt', NULL, 'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),
  ('BBKDCL2610150047', 'LO2610150046', 'NV000019', '2026-10-15 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-15 13:30:00', 'Đã duyệt', NULL, 'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),
  ('BBKDCL2610160048', 'LO2610160047', 'NV000019', '2026-10-16 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-16 13:30:00', 'Đã duyệt', NULL, 'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),
  ('BBKDCL2610160049', 'LO2610160048', 'NV000019', '2026-10-16 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-16 13:30:00', 'Đã duyệt', NULL, 'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),
  ('BBKDCL2610170050', 'LO2610170049', 'NV000019', '2026-10-17 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-17 13:30:00', 'Đã duyệt', NULL, 'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),
  ('BBKDCL2610170051', 'LO2610170050', 'NV000019', '2026-10-17 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-17 13:30:00', 'Đã duyệt', NULL, 'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),
  ('BBKDCL2610180052', 'LO2610180051', 'NV000019', '2026-10-18 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-18 13:30:00', 'Đã duyệt', NULL, 'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),
  ('BBKDCL2610180053', 'LO2610180052', 'NV000019', '2026-10-18 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-18 13:30:00', 'Đã duyệt', NULL, 'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),
  ('BBKDCL2610190054', 'LO2610190053', 'NV000020', '2026-10-19 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-19 13:30:00', 'Đã duyệt', NULL, 'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),
  ('BBKDCL2610190055', 'LO2610190054', 'NV000020', '2026-10-19 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-19 13:30:00', 'Đã duyệt', NULL, 'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),
  ('BBKDCL2610190056', 'LO2610190055', 'NV000020', '2026-10-19 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-19 13:30:00', 'Đã duyệt', NULL, 'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),
  ('BBKDCL2610190057', 'LO2610190056', 'NV000020', '2026-10-19 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-19 13:30:00', 'Đã duyệt', NULL, 'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),
  ('BBKDCL2610190058', 'LO2610190057', 'NV000020', '2026-10-19 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-19 13:30:00', 'Đã duyệt', NULL, 'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),
  ('BBKDCL2610240001', 'LO2610240001', 'NV000018', '2026-10-24 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-24 13:30:00', 'Đã duyệt', NULL, 'Chất lượng đạt chuẩn, lưu ý cảnh báo hạn sử dụng'),
  ('BBKDCL2610240002', 'LO2610240002', 'NV000019', '2026-10-24 10:30:00', 'Đạt', NULL, 'NV000003', '2026-10-24 13:30:00', 'Đã duyệt', NULL, 'Chất lượng đạt chuẩn, ưu tiên xuất kho FEFO'),
  ('BBKDCL2610250001', 'LO2610250001', 'NV000018', '2026-10-25 09:30:00', 'Đạt', NULL, NULL, NULL, 'Chờ duyệt', NULL, 'Đang tiến hành đo kiểm tại phòng Lab, chờ quản lý duyệt'),
  ('BBKDCL2610240003', 'LO2610240003', 'NV000018', '2026-10-24 10:00:00', 'Không đạt', 'Độ ẩm vượt chuẩn 15.8%, phát hiện nhiễm nấm mốc Aflatoxin', 'NV000003', '2026-10-24 11:00:00', 'Đã duyệt', NULL, 'Biên bản từ chối nhận hàng, lập thủ tục trả nhà cung cấp'),
    ('BBKDCL2607040001', 'LO2607040001', 'NV000018', '2026-07-04 10:00:00', 'Đạt', NULL, 'NV000004', '2026-07-04 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2607040001'),
    ('BBKDCL2607040002', 'LO2607040002', 'NV000018', '2026-07-04 10:15:00', 'Đạt', NULL, 'NV000004', '2026-07-04 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2607040002'),
    ('BBKDCL2607070003', 'LO2607070003', 'NV000018', '2026-07-07 10:00:00', 'Đạt', NULL, 'NV000004', '2026-07-07 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2607070003'),
    ('BBKDCL2607070004', 'LO2607070004', 'NV000018', '2026-07-07 10:15:00', 'Đạt', NULL, 'NV000004', '2026-07-07 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2607070004'),
    ('BBKDCL2607100005', 'LO2607100005', 'NV000020', '2026-07-10 10:00:00', 'Đạt', NULL, 'NV000004', '2026-07-10 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2607100005'),
    ('BBKDCL2607130007', 'LO2607130007', 'NV000020', '2026-07-13 10:00:00', 'Đạt', NULL, 'NV000004', '2026-07-13 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2607130007'),
    ('BBKDCL2607160090', 'LO2607160090', 'NV000019', '2026-07-16 09:30:00', 'Đạt', NULL, 'NV000004', '2026-07-16 10:30:00', 'Đã duyệt', NULL, 'Kiểm định thành phẩm từ xưởng XSX000002'),
    ('BBKDCL2607160095', 'LO2607040001', 'NV000018', '2026-07-16 16:00:00', 'Đạt', NULL, 'NV000004', '2026-07-16 16:30:00', 'Đã duyệt', NULL, 'Tái kiểm tra định kỳ lưu kho LO2607040001'),
    ('BBKDCL2608040001', 'LO2608040001', 'NV000018', '2026-08-04 10:00:00', 'Đạt', NULL, 'NV000004', '2026-08-04 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2608040001'),
    ('BBKDCL2608040002', 'LO2608040002', 'NV000018', '2026-08-04 10:15:00', 'Đạt', NULL, 'NV000004', '2026-08-04 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2608040002'),
    ('BBKDCL2608070003', 'LO2608070003', 'NV000018', '2026-08-07 10:00:00', 'Đạt', NULL, 'NV000004', '2026-08-07 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2608070003'),
    ('BBKDCL2608070004', 'LO2608070004', 'NV000018', '2026-08-07 10:15:00', 'Đạt', NULL, 'NV000004', '2026-08-07 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2608070004'),
    ('BBKDCL2608100005', 'LO2608100005', 'NV000020', '2026-08-10 10:00:00', 'Đạt', NULL, 'NV000004', '2026-08-10 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2608100005'),
    ('BBKDCL2608130007', 'LO2608130007', 'NV000020', '2026-08-13 10:00:00', 'Đạt', NULL, 'NV000004', '2026-08-13 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2608130007'),
    ('BBKDCL2608160090', 'LO2608160090', 'NV000019', '2026-08-16 09:30:00', 'Đạt', NULL, 'NV000004', '2026-08-16 10:30:00', 'Đã duyệt', NULL, 'Kiểm định thành phẩm từ xưởng XSX000003'),
    ('BBKDCL2608160095', 'LO2608040001', 'NV000018', '2026-08-16 16:00:00', 'Đạt', NULL, 'NV000004', '2026-08-16 16:30:00', 'Đã duyệt', NULL, 'Tái kiểm tra định kỳ lưu kho LO2608040001'),
    ('BBKDCL2609040001', 'LO2609040001', 'NV000018', '2026-09-04 10:00:00', 'Đạt', NULL, 'NV000004', '2026-09-04 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2609040001'),
    ('BBKDCL2609040002', 'LO2609040002', 'NV000018', '2026-09-04 10:15:00', 'Đạt', NULL, 'NV000004', '2026-09-04 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2609040002'),
    ('BBKDCL2609070003', 'LO2609070003', 'NV000018', '2026-09-07 10:00:00', 'Đạt', NULL, 'NV000004', '2026-09-07 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2609070003'),
    ('BBKDCL2609070004', 'LO2609070004', 'NV000018', '2026-09-07 10:15:00', 'Đạt', NULL, 'NV000004', '2026-09-07 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2609070004'),
    ('BBKDCL2609100005', 'LO2609100005', 'NV000020', '2026-09-10 10:00:00', 'Đạt', NULL, 'NV000004', '2026-09-10 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2609100005'),
    ('BBKDCL2609130007', 'LO2609130007', 'NV000020', '2026-09-13 10:00:00', 'Đạt', NULL, 'NV000004', '2026-09-13 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2609130007'),
    ('BBKDCL2609160090', 'LO2609160090', 'NV000019', '2026-09-16 09:30:00', 'Đạt', NULL, 'NV000004', '2026-09-16 10:30:00', 'Đã duyệt', NULL, 'Kiểm định thành phẩm từ xưởng XSX000001'),
    ('BBKDCL2609160095', 'LO2609040001', 'NV000018', '2026-09-16 16:00:00', 'Đạt', NULL, 'NV000004', '2026-09-16 16:30:00', 'Đã duyệt', NULL, 'Tái kiểm tra định kỳ lưu kho LO2609040001'),
    ('BBKDCL2610047001', 'LO2610047001', 'NV000018', '2026-10-04 10:00:00', 'Đạt', NULL, 'NV000004', '2026-10-04 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2610047001'),
    ('BBKDCL2610047002', 'LO2610047002', 'NV000018', '2026-10-04 10:15:00', 'Đạt', NULL, 'NV000004', '2026-10-04 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2610047002'),
    ('BBKDCL2610077003', 'LO2610077003', 'NV000018', '2026-10-07 10:00:00', 'Đạt', NULL, 'NV000004', '2026-10-07 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2610077003'),
    ('BBKDCL2610077004', 'LO2610077004', 'NV000018', '2026-10-07 10:15:00', 'Đạt', NULL, 'NV000004', '2026-10-07 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2610077004'),
    ('BBKDCL2610107005', 'LO2610107005', 'NV000020', '2026-10-10 10:00:00', 'Đạt', NULL, 'NV000004', '2026-10-10 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2610107005'),
    ('BBKDCL2610137007', 'LO2610137007', 'NV000020', '2026-10-13 10:00:00', 'Đạt', NULL, 'NV000004', '2026-10-13 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2610137007'),
    ('BBKDCL2610167090', 'LO2610167090', 'NV000019', '2026-10-16 09:30:00', 'Đạt', NULL, 'NV000004', '2026-10-16 10:30:00', 'Đã duyệt', NULL, 'Kiểm định thành phẩm từ xưởng XSX000002'),
    ('BBKDCL2610167095', 'LO2610047001', 'NV000018', '2026-10-16 16:00:00', 'Đạt', NULL, 'NV000004', '2026-10-16 16:30:00', 'Đã duyệt', NULL, 'Tái kiểm tra định kỳ lưu kho LO2610047001'),
    ('BBKDCL2611048001', 'LO2611048001', 'NV000018', '2026-11-04 10:00:00', 'Đạt', NULL, 'NV000004', '2026-11-04 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2611048001'),
    ('BBKDCL2611048002', 'LO2611048002', 'NV000018', '2026-11-04 10:15:00', 'Đạt', NULL, 'NV000004', '2026-11-04 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2611048002'),
    ('BBKDCL2611078003', 'LO2611078003', 'NV000018', '2026-11-07 10:00:00', 'Đạt', NULL, 'NV000004', '2026-11-07 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2611078003'),
    ('BBKDCL2611078004', 'LO2611078004', 'NV000018', '2026-11-07 10:15:00', 'Đạt', NULL, 'NV000004', '2026-11-07 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2611078004'),
    ('BBKDCL2611108005', 'LO2611108005', 'NV000020', '2026-11-10 10:00:00', 'Đạt', NULL, 'NV000004', '2026-11-10 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2611108005'),
    ('BBKDCL2611138007', 'LO2611138007', 'NV000020', '2026-11-13 10:00:00', 'Đạt', NULL, 'NV000004', '2026-11-13 11:30:00', 'Đã duyệt', NULL, 'Kiểm định đạt tiêu chuẩn LO2611138007'),
    ('BBKDCL2611168090', 'LO2611168090', 'NV000019', '2026-11-16 09:30:00', 'Đạt', NULL, 'NV000004', '2026-11-16 10:30:00', 'Đã duyệt', NULL, 'Kiểm định thành phẩm từ xưởng XSX000003'),
    ('BBKDCL2611168095', 'LO2611048001', 'NV000018', '2026-11-16 16:00:00', 'Đạt', NULL, 'NV000004', '2026-11-16 16:30:00', 'Đã duyệt', NULL, 'Tái kiểm tra định kỳ lưu kho LO2611048001');

-- [15/38] KetQuaKiemTra | 148 dong
-- Dữ liệu định lượng, định tính, cả hai; có kết quả Đạt/Không đạt
INSERT INTO `KetQuaKiemTra` (`maBienBan`, `maTieuChi`, `giaTriDoDuoc`, `giaTriDinhTinh`, `danhGia`, `ghiChu`) VALUES
  ('BBKDCL2611010001', 'TC000001', 13.6, NULL, 'Đạt', 'Tiêu chí đánh giá: raw_preliminary'),
  ('BBKDCL2611010002', 'TC000001', 12.5, NULL, 'Đạt', 'Tiêu chí đánh giá: raw_final'),
  ('BBKDCL2611010003', 'TC000001', 11.8, NULL, 'Đạt', 'Tiêu chí đánh giá: rawB_ok'),
  ('BBKDCL2611010004', 'TC000001', 13.2, NULL, 'Đạt', 'Tiêu chí đánh giá: soy_ok'),
  ('BBKDCL2611020001', 'TC000001', 12, NULL, 'Đạt', 'Tiêu chí đánh giá: rice_ok'),
  ('BBKDCL2611020002', 'TC000001', 12.3, NULL, 'Đạt', 'Tiêu chí đánh giá: fish_ok'),
  ('BBKDCL2611020003', 'TC000001', 11.7, NULL, 'Đạt', 'Tiêu chí đánh giá: expired_ok_past'),
  ('BBKDCL2611020004', 'TC000001', 17.3, NULL, 'Không đạt', 'Tiêu chí đánh giá: badQC_fail'),
  ('BBKDCL2611020005', 'TC000007', 2.2, NULL, 'Đạt', 'Tiêu chí đánh giá: premix_ok'),
  ('BBKDCL2611020006', 'TC000008', 1200000, NULL, 'Đạt', 'Tiêu chí đánh giá: enzyme_ok'),
  ('BBKDCL2611020007', 'TC000007', 4.5, NULL, 'Đạt', 'Tiêu chí đánh giá: retest_pending'),
  ('BBKDCL2611030001', 'TC000009', NULL, 'Bao nguyên vẹn, khô sạch', 'Đạt', 'Tiêu chí đánh giá: bag_ok'),
  ('BBKDCL2611030002', 'TC000004', NULL, 'Màu sắc đúng mẫu', 'Đạt', 'Tiêu chí đánh giá: carton_ok'),
  ('BBKDCL2611030003', 'TC000001', 13, NULL, 'Đạt', 'Tiêu chí đánh giá: soon_ok'),
  ('BBKDCL2611030004', 'TC000001', 12.2, NULL, 'Đạt', 'Tiêu chí đánh giá: consumed_ok'),
  ('BBKDCL2611030005', 'TC000001', 12.5, NULL, 'Đạt', 'Tiêu chí đánh giá: backup_ok'),
  ('BBKDCL2611040001', 'TC000001', 18.2, NULL, 'Không đạt', 'Tiêu chí đánh giá: rejected_fail'),
  ('BBKDCL2611050002', 'TC000006', 97.5, NULL, 'Đạt', 'Tiêu chí đánh giá: pig_ok'),
  ('BBKDCL2611050003', 'TC000006', 92.5, NULL, 'Đạt', 'Tiêu chí đánh giá: chicken_ok'),
  ('BBKDCL2611050004', 'TC000005', NULL, 'Không có mùi lạ', 'Đạt', 'Tiêu chí đánh giá: semi_ok'),
  ('BBKDCL2611050005', 'TC000004', NULL, 'Bình thường lúc mới nhập', 'Đạt', 'Tiêu chí đánh giá: destroy_ok'),
  ('BBKDCL2611060001', 'TC000006', 95, NULL, 'Đạt', 'Tiêu chí đánh giá: pending_putaway_ok'),
  ('BBKDCL2611010002', 'TC000002', 19.1, NULL, 'Đạt', 'Chỉ có ngưỡng tối thiểu'),
  ('BBKDCL2611010002', 'TC000003', 6.2, 'Không phát hiện dấu hiệu bất thường', 'Đạt', 'Vừa định lượng vừa định tính'),
  ('BBKDCL2611020004', 'TC000005', NULL, 'Mùi mốc nặng', 'Không đạt', 'Mẫu nhiễm mốc'),
  ('BBKDCL2611050002', 'TC000010', 82.3, NULL, 'Đạt', 'Trong khoảng mục tiêu'),
  ('BBKDCL2610050025', 'TC000001', 12.5, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610050026', 'TC000001', 11.8, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610060027', 'TC000001', 12, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610080028', 'TC000002', 46.5, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610100029', 'TC000002', 36, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610100030', 'TC000002', 32.5, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610100031', 'TC000001', 0.1, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610100032', 'TC000001', 0.1, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610120033', 'TC000002', 61, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610120034', 'TC000002', 50.5, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610120035', 'TC000002', 58.5, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610200036', 'TC000003', 0.1, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610210037', 'TC000003', 0.1, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610210038', 'TC000003', 0.1, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610210039', 'TC000003', 0.1, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610230040', 'TC000001', 6.5, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610220041', 'TC000001', 8, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610220042', 'TC000001', 7.5, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610230043', 'TC000001', 6, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610140044', 'TC000001', 11.2, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610140045', 'TC000001', 11, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610150046', 'TC000001', 11.5, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610150047', 'TC000001', 11.4, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610160048', 'TC000001', 11, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610160049', 'TC000001', 11.2, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610170050', 'TC000001', 11.8, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610170051', 'TC000001', 11.6, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610180052', 'TC000001', 10.5, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610180053', 'TC000001', 10.8, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610190054', 'TC000001', 12, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610190055', 'TC000001', 12.2, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610190056', 'TC000001', 13, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610190057', 'TC000001', 10.5, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610190058', 'TC000001', 10.2, NULL, 'Đạt', 'Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),
  ('BBKDCL2610240001', 'TC000001', 13.0, NULL, 'Đạt', 'Độ ẩm đạt chuẩn 13%'),
  ('BBKDCL2610240002', 'TC000001', 11.2, NULL, 'Đạt', 'Độ ẩm viên đạt 11.2%'),
  ('BBKDCL2610250001', 'TC000001', 12.8, NULL, 'Đạt', 'Độ ẩm sơ bộ 12.8%'),
  ('BBKDCL2610240003', 'TC000001', 15.8, NULL, 'Không đạt', 'Độ ẩm vượt mức tối đa 14%'),
    ('BBKDCL2607040001', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2607040001', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2607040002', 'TC000001', 11.8, NULL, 'Đạt', 'Độ ẩm đạt chuẩn'),
    ('BBKDCL2607040002', 'TC000003', 46.5, NULL, 'Đạt', 'Hàm lượng đạm cao'),
    ('BBKDCL2607070003', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2607070003', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2607070004', 'TC000001', 11.8, NULL, 'Đạt', 'Độ ẩm đạt chuẩn'),
    ('BBKDCL2607070004', 'TC000003', 46.5, NULL, 'Đạt', 'Hàm lượng đạm cao'),
    ('BBKDCL2607100005', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2607100005', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2607130007', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2607130007', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2607160090', 'TC000004', 18.5, NULL, 'Đạt', 'Độ bền viên đạt yêu cầu'),
    ('BBKDCL2607160090', 'TC000005', NULL, 'Màu vàng nâu sáng, mùi thơm đặc trưng', 'Đạt', 'Cảm quan đạt chuẩn'),
    ('BBKDCL2607160095', 'TC000003', 45, NULL, 'Đạt', 'Đạm đạt chuẩn'),
    ('BBKDCL2607160095', 'TC000004', 18, NULL, 'Đạt', 'Độ sạch đạt chuẩn'),
    ('BBKDCL2608040001', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2608040001', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2608040002', 'TC000001', 11.8, NULL, 'Đạt', 'Độ ẩm đạt chuẩn'),
    ('BBKDCL2608040002', 'TC000003', 46.5, NULL, 'Đạt', 'Hàm lượng đạm cao'),
    ('BBKDCL2608070003', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2608070003', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2608070004', 'TC000001', 11.8, NULL, 'Đạt', 'Độ ẩm đạt chuẩn'),
    ('BBKDCL2608070004', 'TC000003', 46.5, NULL, 'Đạt', 'Hàm lượng đạm cao'),
    ('BBKDCL2608100005', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2608100005', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2608130007', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2608130007', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2608160090', 'TC000004', 18.5, NULL, 'Đạt', 'Độ bền viên đạt yêu cầu'),
    ('BBKDCL2608160090', 'TC000005', NULL, 'Màu vàng nâu sáng, mùi thơm đặc trưng', 'Đạt', 'Cảm quan đạt chuẩn'),
    ('BBKDCL2608160095', 'TC000003', 45, NULL, 'Đạt', 'Đạm đạt chuẩn'),
    ('BBKDCL2608160095', 'TC000004', 18, NULL, 'Đạt', 'Độ sạch đạt chuẩn'),
    ('BBKDCL2609040001', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2609040001', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2609040002', 'TC000001', 11.8, NULL, 'Đạt', 'Độ ẩm đạt chuẩn'),
    ('BBKDCL2609040002', 'TC000003', 46.5, NULL, 'Đạt', 'Hàm lượng đạm cao'),
    ('BBKDCL2609070003', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2609070003', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2609070004', 'TC000001', 11.8, NULL, 'Đạt', 'Độ ẩm đạt chuẩn'),
    ('BBKDCL2609070004', 'TC000003', 46.5, NULL, 'Đạt', 'Hàm lượng đạm cao'),
    ('BBKDCL2609100005', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2609100005', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2609130007', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2609130007', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2609160090', 'TC000004', 18.5, NULL, 'Đạt', 'Độ bền viên đạt yêu cầu'),
    ('BBKDCL2609160090', 'TC000005', NULL, 'Màu vàng nâu sáng, mùi thơm đặc trưng', 'Đạt', 'Cảm quan đạt chuẩn'),
    ('BBKDCL2609160095', 'TC000003', 45, NULL, 'Đạt', 'Đạm đạt chuẩn'),
    ('BBKDCL2609160095', 'TC000004', 18, NULL, 'Đạt', 'Độ sạch đạt chuẩn'),
    ('BBKDCL2610047001', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2610047001', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2610047002', 'TC000001', 11.8, NULL, 'Đạt', 'Độ ẩm đạt chuẩn'),
    ('BBKDCL2610047002', 'TC000003', 46.5, NULL, 'Đạt', 'Hàm lượng đạm cao'),
    ('BBKDCL2610077003', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2610077003', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2610077004', 'TC000001', 11.8, NULL, 'Đạt', 'Độ ẩm đạt chuẩn'),
    ('BBKDCL2610077004', 'TC000003', 46.5, NULL, 'Đạt', 'Hàm lượng đạm cao'),
    ('BBKDCL2610107005', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2610107005', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2610137007', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2610137007', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2610167090', 'TC000004', 18.5, NULL, 'Đạt', 'Độ bền viên đạt yêu cầu'),
    ('BBKDCL2610167090', 'TC000005', NULL, 'Màu vàng nâu sáng, mùi thơm đặc trưng', 'Đạt', 'Cảm quan đạt chuẩn'),
    ('BBKDCL2610167095', 'TC000003', 45, NULL, 'Đạt', 'Đạm đạt chuẩn'),
    ('BBKDCL2610167095', 'TC000004', 18, NULL, 'Đạt', 'Độ sạch đạt chuẩn'),
    ('BBKDCL2611048001', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2611048001', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2611048002', 'TC000001', 11.8, NULL, 'Đạt', 'Độ ẩm đạt chuẩn'),
    ('BBKDCL2611048002', 'TC000003', 46.5, NULL, 'Đạt', 'Hàm lượng đạm cao'),
    ('BBKDCL2611078003', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2611078003', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2611078004', 'TC000001', 11.8, NULL, 'Đạt', 'Độ ẩm đạt chuẩn'),
    ('BBKDCL2611078004', 'TC000003', 46.5, NULL, 'Đạt', 'Hàm lượng đạm cao'),
    ('BBKDCL2611108005', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2611108005', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2611138007', 'TC000001', 12.5, NULL, 'Đạt', 'Độ ẩm tiêu chuẩn an toàn'),
    ('BBKDCL2611138007', 'TC000002', 0.8, NULL, 'Đạt', 'Tạp chất trong ngưỡng cho phép'),
    ('BBKDCL2611168090', 'TC000004', 18.5, NULL, 'Đạt', 'Độ bền viên đạt yêu cầu'),
    ('BBKDCL2611168090', 'TC000005', NULL, 'Màu vàng nâu sáng, mùi thơm đặc trưng', 'Đạt', 'Cảm quan đạt chuẩn'),
    ('BBKDCL2611168095', 'TC000003', 45, NULL, 'Đạt', 'Đạm đạt chuẩn'),
    ('BBKDCL2611168095', 'TC000004', 18, NULL, 'Đạt', 'Độ sạch đạt chuẩn');

-- [16/38] PhieuYeuCauNhapKho | 57 dong
INSERT INTO `PhieuYeuCauNhapKho` (`maYeuCauNhap`, `nguonNhap`, `maPhieuGiao`, `maXuong`, `maNhanVienLap`, `ngayYeuCau`, `trangThai`, `lyDoNhap`) VALUES
  ('YCNK2611010001', 'Nhà cung cấp', 'PG2611010001', NULL, 'NV000006', '2026-10-18 15:00:00', 'Đã hoàn tất', 'Nhập đủ ngô và khô đậu đạt chuẩn'),
  ('YCNK2611020001', 'Nhà cung cấp', 'PG2611020001', NULL, 'NV000006', '2026-10-19 15:00:00', 'Đã hoàn tất', 'Nhập hàng đạt; loại lô không đạt khỏi kế hoạch'),
  ('YCNK2611020002', 'Nhà cung cấp', 'PG2611020002', NULL, 'NV000006', '2026-10-19 15:00:00', 'Đã hoàn tất', 'Chỉ nhập các lô phụ gia đã đạt'),
  ('YCNK2611030001', 'Nhà cung cấp', 'PG2611030001', NULL, 'NV000006', '2026-10-20 15:00:00', 'Đã hoàn tất', 'Nhập bao bì'),
  ('YCNK2611030002', 'Nhà cung cấp', 'PG2611030002', NULL, 'NV000006', '2026-10-20 15:00:00', 'Đã hoàn tất', 'Nhập nhiều lô cùng mặt hàng, tách hai kho'),
  ('YCNK2611050001', 'Xưởng sản xuất', NULL, 'XSX000001', 'NV000006', '2026-10-22 15:00:00', 'Đã hoàn tất', 'Nhập thành phẩm từ xưởng ép viên'),
  ('YCNK2611050002', 'Xưởng sản xuất', NULL, 'XSX000002', 'NV000006', '2026-10-22 15:00:00', 'Đã hoàn tất', 'Nhập bán thành phẩm và lô sẽ tiêu hủy'),
  ('YCNK2611060001', 'Xưởng sản xuất', NULL, 'XSX000001', 'NV000006', '2026-10-23 15:00:00', 'Đang nhập kho', 'Lô đã đạt QC, đang chờ xếp kệ'),
  ('YCNK2611060002', 'Nhà cung cấp', 'PG2611050001', NULL, 'NV000006', '2026-10-23 15:00:00', 'Chờ xử lý', 'Chờ đủ cân đo và kết luận QC'),
  ('YCNK2611060003', 'Xưởng sản xuất', NULL, 'XSX000003', 'NV000006', '2026-10-23 15:00:00', 'Đã hủy', 'Xưởng hủy kế hoạch nhập'),
  ('YCNK2610050011', 'Nhà cung cấp', 'PG2610050010', NULL, 'NV000003', '2026-10-05 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),
  ('YCNK2610060012', 'Nhà cung cấp', 'PG2610060011', NULL, 'NV000003', '2026-10-06 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),
  ('YCNK2610080013', 'Nhà cung cấp', 'PG2610080012', NULL, 'NV000003', '2026-10-08 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),
  ('YCNK2610100014', 'Nhà cung cấp', 'PG2610100013', NULL, 'NV000003', '2026-10-10 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),
  ('YCNK2610120015', 'Nhà cung cấp', 'PG2610120014', NULL, 'NV000003', '2026-10-12 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),
  ('YCNK2610200016', 'Nhà cung cấp', 'PG2610200015', NULL, 'NV000003', '2026-10-20 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),
  ('YCNK2610210017', 'Nhà cung cấp', 'PG2610210016', NULL, 'NV000003', '2026-10-21 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),
  ('YCNK2610230018', 'Nhà cung cấp', 'PG2610230017', NULL, 'NV000003', '2026-10-23 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),
  ('YCNK2610220019', 'Nhà cung cấp', 'PG2610220018', NULL, 'NV000003', '2026-10-22 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),
  ('YCNK2610220020', 'Nhà cung cấp', 'PG2610220019', NULL, 'NV000003', '2026-10-22 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),
  ('YCNK2610230021', 'Nhà cung cấp', 'PG2610230020', NULL, 'NV000003', '2026-10-23 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),
  ('YCNK2610140022', 'Xưởng sản xuất', NULL, 'XSX000001', 'NV000003', '2026-10-14 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho mẻ sản xuất hoàn thành'),
  ('YCNK2610150023', 'Xưởng sản xuất', NULL, 'XSX000001', 'NV000003', '2026-10-15 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho mẻ sản xuất hoàn thành'),
  ('YCNK2610160024', 'Xưởng sản xuất', NULL, 'XSX000001', 'NV000003', '2026-10-16 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho mẻ sản xuất hoàn thành'),
  ('YCNK2610170025', 'Xưởng sản xuất', NULL, 'XSX000001', 'NV000003', '2026-10-17 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho mẻ sản xuất hoàn thành'),
  ('YCNK2610180026', 'Xưởng sản xuất', NULL, 'XSX000002', 'NV000003', '2026-10-18 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho mẻ sản xuất hoàn thành'),
  ('YCNK2610190027', 'Xưởng sản xuất', NULL, 'XSX000001', 'NV000003', '2026-10-19 14:00:00', 'Đã hoàn tất', 'Đề xuất nhập kho mẻ sản xuất hoàn thành'),
  ('YCNK2610240001', 'Nhà cung cấp', 'PG2610240001', NULL, 'NV000003', '2026-10-24 14:00:00', 'Đã hoàn tất', 'Yêu cầu nhập lô cận hạn'),
  ('YCNK2610240002', 'Xưởng sản xuất', NULL, 'XSX000001', 'NV000003', '2026-10-24 14:00:00', 'Đã hoàn tất', 'Yêu cầu nhập lô cám heo cận hạn'),
  ('YCNK2611060004', 'Nhà cung cấp', 'PG2611040001', NULL, 'NV000007', '2026-10-26 09:00:00', 'Đã hủy', 'Từ chối yêu cầu do chất lượng lô hàng NCC không đạt chuẩn'),
  ('YCNK2611060005', 'Xưởng sản xuất', NULL, 'XSX000002', 'NV000007', '2026-10-26 10:00:00', 'Chờ xử lý', 'Yêu cầu nhập kho thành phẩm từ Xưởng 2 chờ thủ kho xác nhận'),
    ('YCNK2607040001', 'Nhà cung cấp', 'PG2607040001', NULL, 'NV000006', '2026-07-04 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000001'),
    ('YCNK2607070002', 'Nhà cung cấp', 'PG2607070002', NULL, 'NV000006', '2026-07-07 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000002'),
    ('YCNK2607100003', 'Nhà cung cấp', 'PG2607100003', NULL, 'NV000006', '2026-07-10 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000003'),
    ('YCNK2607130004', 'Nhà cung cấp', 'PG2607130004', NULL, 'NV000006', '2026-07-13 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000004'),
    ('YCNK2607160090', 'Xưởng sản xuất', NULL, 'XSX000002', 'NV000007', '2026-07-16 11:00:00', 'Đã hoàn tất', 'Nhập kho thành phẩm hoàn thiện từ XSX000002'),
    ('YCNK2608040001', 'Nhà cung cấp', 'PG2608040001', NULL, 'NV000006', '2026-08-04 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000003'),
    ('YCNK2608070002', 'Nhà cung cấp', 'PG2608070002', NULL, 'NV000006', '2026-08-07 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000004'),
    ('YCNK2608100003', 'Nhà cung cấp', 'PG2608100003', NULL, 'NV000006', '2026-08-10 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000005'),
    ('YCNK2608130004', 'Nhà cung cấp', 'PG2608130004', NULL, 'NV000006', '2026-08-13 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000006'),
    ('YCNK2608160090', 'Xưởng sản xuất', NULL, 'XSX000003', 'NV000007', '2026-08-16 11:00:00', 'Đã hoàn tất', 'Nhập kho thành phẩm hoàn thiện từ XSX000003'),
    ('YCNK2609040001', 'Nhà cung cấp', 'PG2609040001', NULL, 'NV000006', '2026-09-04 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000005'),
    ('YCNK2609070002', 'Nhà cung cấp', 'PG2609070002', NULL, 'NV000006', '2026-09-07 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000006'),
    ('YCNK2609100003', 'Nhà cung cấp', 'PG2609100003', NULL, 'NV000006', '2026-09-10 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000007'),
    ('YCNK2609130004', 'Nhà cung cấp', 'PG2609130004', NULL, 'NV000006', '2026-09-13 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000008'),
    ('YCNK2609160090', 'Xưởng sản xuất', NULL, 'XSX000001', 'NV000007', '2026-09-16 11:00:00', 'Đã hoàn tất', 'Nhập kho thành phẩm hoàn thiện từ XSX000001'),
    ('YCNK2610047001', 'Nhà cung cấp', 'PG2610047001', NULL, 'NV000006', '2026-10-04 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000007'),
    ('YCNK2610077002', 'Nhà cung cấp', 'PG2610077002', NULL, 'NV000006', '2026-10-07 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000008'),
    ('YCNK2610107003', 'Nhà cung cấp', 'PG2610107003', NULL, 'NV000006', '2026-10-10 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000009'),
    ('YCNK2610137004', 'Nhà cung cấp', 'PG2610137004', NULL, 'NV000006', '2026-10-13 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000010'),
    ('YCNK2610167090', 'Xưởng sản xuất', NULL, 'XSX000002', 'NV000007', '2026-10-16 11:00:00', 'Đã hoàn tất', 'Nhập kho thành phẩm hoàn thiện từ XSX000002'),
    ('YCNK2611048001', 'Nhà cung cấp', 'PG2611048001', NULL, 'NV000006', '2026-11-04 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000009'),
    ('YCNK2611078002', 'Nhà cung cấp', 'PG2611078002', NULL, 'NV000006', '2026-11-07 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000010'),
    ('YCNK2611108003', 'Nhà cung cấp', 'PG2611108003', NULL, 'NV000006', '2026-11-10 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000011'),
    ('YCNK2611138004', 'Nhà cung cấp', 'PG2611138004', NULL, 'NV000006', '2026-11-13 13:00:00', 'Đã hoàn tất', 'Nhập kho hàng đạt chuẩn từ NCC000012'),
    ('YCNK2611168090', 'Xưởng sản xuất', NULL, 'XSX000003', 'NV000007', '2026-11-16 11:00:00', 'Đã hoàn tất', 'Nhập kho thành phẩm hoàn thiện từ XSX000003'),
  ('YCNK2611169901', 'Xưởng sản xuất', NULL, 'XSX000001', 'NV000021', '2026-11-16 08:00:00', 'Chờ xử lý', 'Minh họa yêu cầu tiếp nhận hàng lỗi, chưa nhập tồn');

-- [17/38] ChiTietYeuCauNhapKho | 99 dong
INSERT INTO `ChiTietYeuCauNhapKho` (`maYeuCauNhap`, `maHangHoa`, `soLuongYeuCau`, `donViTinh`, `ghiChu`) VALUES
  ('YCNK2611010001', 'HH01000001', 13000, 'kg', 'Dòng yêu cầu nhập main'),
  ('YCNK2611010001', 'HH01000002', 100, 'bao', 'Dòng yêu cầu nhập main'),
  ('YCNK2611020001', 'HH01000003', 80, 'bao', 'Dòng yêu cầu nhập extra'),
  ('YCNK2611020001', 'HH01000004', 40, 'bao', 'Dòng yêu cầu nhập extra'),
  ('YCNK2611020001', 'HH01000001', 300, 'kg', 'Dòng yêu cầu nhập extra'),
  ('YCNK2611020002', 'HH05000001', 100, 'bao', 'Dòng yêu cầu nhập add'),
  ('YCNK2611020002', 'HH05000002', 80, 'thùng', 'Dòng yêu cầu nhập add'),
  ('YCNK2611030001', 'HH04000001', 1000, 'bao', 'Dòng yêu cầu nhập pkg'),
  ('YCNK2611030001', 'HH04000002', 400, 'thùng', 'Dòng yêu cầu nhập pkg'),
  ('YCNK2611030002', 'HH01000001', 2750, 'kg', 'Dòng yêu cầu nhập new'),
  ('YCNK2611050001', 'HH02000001', 200, 'bao', 'Dòng yêu cầu nhập finished'),
  ('YCNK2611050001', 'HH02000002', 120, 'bao', 'Dòng yêu cầu nhập finished'),
  ('YCNK2611050002', 'HH03000001', 650, 'kg', 'Dòng yêu cầu nhập semi'),
  ('YCNK2611060001', 'HH02000001', 5, 'bao', 'Dòng yêu cầu nhập pendingPutaway'),
  ('YCNK2611060002', 'HH01000003', 12, 'bao', 'Dòng yêu cầu nhập awaitQC'),
  ('YCNK2611060003', 'HH03000001', 100, 'kg', 'Dòng yêu cầu nhập cancelImport'),
  ('YCNK2610050011', 'HH01000005', 2000, 'kg', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610050011', 'HH01000015', 2000, 'kg', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610060012', 'HH01000006', 2000, 'kg', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610080013', 'HH01000007', 3000, 'kg', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610100014', 'HH01000008', 2000, 'kg', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610100014', 'HH01000009', 1500, 'kg', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610100014', 'HH01000013', 2000, 'kg', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610100014', 'HH01000014', 2000, 'kg', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610120015', 'HH01000010', 3000, 'kg', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610120015', 'HH01000011', 2000, 'kg', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610120015', 'HH01000012', 1500, 'kg', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610200016', 'HH04000004', 500, 'bao', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610210017', 'HH04000005', 20000, 'bao', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610210017', 'HH04000007', 2500, 'thùng', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610210017', 'HH04000018', 1200, 'kg', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610230018', 'HH05000003', 40, 'bao', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610220019', 'HH05000004', 80, 'bao', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610220020', 'HH05000005', 80, 'bao', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610230021', 'HH05000006', 60, 'bao', 'Yêu cầu nhập theo kết quả kiểm định đạt'),
  ('YCNK2610140022', 'HH02000003', 70, 'bao', 'Yêu cầu nhập kho thành phẩm đạt chuẩn'),
  ('YCNK2610140022', 'HH02000004', 80, 'bao', 'Yêu cầu nhập kho thành phẩm đạt chuẩn'),
  ('YCNK2610150023', 'HH02000007', 80, 'bao', 'Yêu cầu nhập kho thành phẩm đạt chuẩn'),
  ('YCNK2610150023', 'HH02000008', 80, 'bao', 'Yêu cầu nhập kho thành phẩm đạt chuẩn'),
  ('YCNK2610160024', 'HH02000009', 80, 'bao', 'Yêu cầu nhập kho thành phẩm đạt chuẩn'),
  ('YCNK2610160024', 'HH02000010', 80, 'bao', 'Yêu cầu nhập kho thành phẩm đạt chuẩn'),
  ('YCNK2610170025', 'HH02000012', 50, 'bao', 'Yêu cầu nhập kho thành phẩm đạt chuẩn'),
  ('YCNK2610170025', 'HH02000013', 50, 'bao', 'Yêu cầu nhập kho thành phẩm đạt chuẩn'),
  ('YCNK2610180026', 'HH02000014', 50, 'bao', 'Yêu cầu nhập kho thành phẩm đạt chuẩn'),
  ('YCNK2610180026', 'HH02000015', 50, 'bao', 'Yêu cầu nhập kho thành phẩm đạt chuẩn'),
  ('YCNK2610190027', 'HH03000002', 3000, 'kg', 'Yêu cầu nhập kho thành phẩm đạt chuẩn'),
  ('YCNK2610190027', 'HH03000004', 3000, 'kg', 'Yêu cầu nhập kho thành phẩm đạt chuẩn'),
  ('YCNK2610190027', 'HH03000007', 3500, 'kg', 'Yêu cầu nhập kho thành phẩm đạt chuẩn'),
  ('YCNK2610190027', 'HH03000008', 3000, 'kg', 'Yêu cầu nhập kho thành phẩm đạt chuẩn'),
  ('YCNK2610190027', 'HH03000009', 3000, 'kg', 'Yêu cầu nhập kho thành phẩm đạt chuẩn'),
  ('YCNK2610240001', 'HH01000001', 500, 'kg', 'Lô cận hạn 28/11/2026'),
  ('YCNK2610240002', 'HH02000001', 20, 'bao', 'Lô cám heo cận hạn 05/12/2026'),
  ('YCNK2611060004', 'HH01000001', 300, 'kg', 'Ngô hạt kiểm định không đạt'),
  ('YCNK2611060005', 'HH03000001', 50, 'kg', 'Thức ăn thủy sản chờ nhập'),
    ('YCNK2607040001', 'HH01000001', 10000, 'kg', 'Yêu cầu nhập Ngô hạt vàng Mỹ'),
    ('YCNK2607040001', 'HH01000002', 5000, 'kg', 'Yêu cầu nhập Khô đậu nành Brazil'),
    ('YCNK2607070002', 'HH01000003', 8000, 'kg', 'Yêu cầu nhập Bột mì lúa mì'),
    ('YCNK2607070002', 'HH01000004', 4000, 'kg', 'Yêu cầu nhập Bột cá biển 60% đạm'),
    ('YCNK2607100003', 'HH05000004', 200, 'bao', 'Yêu cầu nhập L-Lysine HCL 98.5%'),
    ('YCNK2607100003', 'HH05000005', 150, 'bao', 'Yêu cầu nhập DL-Methionine 99%'),
    ('YCNK2607130004', 'HH05000001', 5000, 'bao', 'Yêu cầu nhập Premix vitamin heo'),
    ('YCNK2607130004', 'HH05000002', 3000, 'bao', 'Yêu cầu nhập Bao PP tráng màng 50kg'),
    ('YCNK2607160090', 'HH02000001', 500, 'bao', 'Nhập 500 bao thành phẩm'),
    ('YCNK2608040001', 'HH01000001', 10000, 'kg', 'Yêu cầu nhập Ngô hạt vàng Mỹ'),
    ('YCNK2608040001', 'HH01000002', 5000, 'kg', 'Yêu cầu nhập Khô đậu nành Brazil'),
    ('YCNK2608070002', 'HH01000003', 8000, 'kg', 'Yêu cầu nhập Bột mì lúa mì'),
    ('YCNK2608070002', 'HH01000004', 4000, 'kg', 'Yêu cầu nhập Bột cá biển 60% đạm'),
    ('YCNK2608100003', 'HH05000004', 200, 'bao', 'Yêu cầu nhập L-Lysine HCL 98.5%'),
    ('YCNK2608100003', 'HH05000005', 150, 'bao', 'Yêu cầu nhập DL-Methionine 99%'),
    ('YCNK2608130004', 'HH05000001', 5000, 'bao', 'Yêu cầu nhập Premix vitamin heo'),
    ('YCNK2608130004', 'HH05000002', 3000, 'bao', 'Yêu cầu nhập Bao PP tráng màng 50kg'),
    ('YCNK2608160090', 'HH02000002', 500, 'bao', 'Nhập 500 bao thành phẩm'),
    ('YCNK2609040001', 'HH01000001', 10000, 'kg', 'Yêu cầu nhập Ngô hạt vàng Mỹ'),
    ('YCNK2609040001', 'HH01000002', 5000, 'kg', 'Yêu cầu nhập Khô đậu nành Brazil'),
    ('YCNK2609070002', 'HH01000003', 8000, 'kg', 'Yêu cầu nhập Bột mì lúa mì'),
    ('YCNK2609070002', 'HH01000004', 4000, 'kg', 'Yêu cầu nhập Bột cá biển 60% đạm'),
    ('YCNK2609100003', 'HH05000004', 200, 'bao', 'Yêu cầu nhập L-Lysine HCL 98.5%'),
    ('YCNK2609100003', 'HH05000005', 150, 'bao', 'Yêu cầu nhập DL-Methionine 99%'),
    ('YCNK2609130004', 'HH05000001', 5000, 'bao', 'Yêu cầu nhập Premix vitamin heo'),
    ('YCNK2609130004', 'HH05000002', 3000, 'bao', 'Yêu cầu nhập Bao PP tráng màng 50kg'),
    ('YCNK2609160090', 'HH02000003', 500, 'bao', 'Nhập 500 bao thành phẩm'),
    ('YCNK2610047001', 'HH01000001', 10000, 'kg', 'Yêu cầu nhập Ngô hạt vàng Mỹ'),
    ('YCNK2610047001', 'HH01000002', 5000, 'kg', 'Yêu cầu nhập Khô đậu nành Brazil'),
    ('YCNK2610077002', 'HH01000003', 8000, 'kg', 'Yêu cầu nhập Bột mì lúa mì'),
    ('YCNK2610077002', 'HH01000004', 4000, 'kg', 'Yêu cầu nhập Bột cá biển 60% đạm'),
    ('YCNK2610107003', 'HH05000004', 200, 'bao', 'Yêu cầu nhập L-Lysine HCL 98.5%'),
    ('YCNK2610107003', 'HH05000005', 150, 'bao', 'Yêu cầu nhập DL-Methionine 99%'),
    ('YCNK2610137004', 'HH05000001', 5000, 'bao', 'Yêu cầu nhập Premix vitamin heo'),
    ('YCNK2610137004', 'HH05000002', 3000, 'bao', 'Yêu cầu nhập Bao PP tráng màng 50kg'),
    ('YCNK2610167090', 'HH02000004', 500, 'bao', 'Nhập 500 bao thành phẩm'),
    ('YCNK2611048001', 'HH01000001', 10000, 'kg', 'Yêu cầu nhập Ngô hạt vàng Mỹ'),
    ('YCNK2611048001', 'HH01000002', 5000, 'kg', 'Yêu cầu nhập Khô đậu nành Brazil'),
    ('YCNK2611078002', 'HH01000003', 8000, 'kg', 'Yêu cầu nhập Bột mì lúa mì'),
    ('YCNK2611078002', 'HH01000004', 4000, 'kg', 'Yêu cầu nhập Bột cá biển 60% đạm'),
    ('YCNK2611108003', 'HH05000004', 200, 'bao', 'Yêu cầu nhập L-Lysine HCL 98.5%'),
    ('YCNK2611108003', 'HH05000005', 150, 'bao', 'Yêu cầu nhập DL-Methionine 99%'),
    ('YCNK2611138004', 'HH05000001', 5000, 'bao', 'Yêu cầu nhập Premix vitamin heo'),
    ('YCNK2611138004', 'HH05000002', 3000, 'bao', 'Yêu cầu nhập Bao PP tráng màng 50kg'),
    ('YCNK2611168090', 'HH02000005', 500, 'bao', 'Nhập 500 bao thành phẩm');

-- [18/38] PhieuNhapKho | 55 dong
-- Chỉ DaNhapKho ghi nhận tồn, DangXepKe/Huy có ngayNhapKho NULL
INSERT INTO `PhieuNhapKho` (`maPhieuNhapKho`, `maYeuCauNhap`, `maKho`, `maNhanVienThuKho`, `ngayNhapKho`, `trangThai`, `ghiChu`) VALUES
  ('PNK2611010001', 'YCNK2611010001', 'K010001', 'NV000009', '2026-10-18 16:00:00', 'Đã nhập kho', 'Ngô nhập 2 vị trí, khô đậu 1 vị trí'),
  ('PNK2611020001', 'YCNK2611020001', 'K010001', 'NV000009', '2026-10-19 16:00:00', 'Đã nhập kho', '3 mặt hàng nhập, lô không đạt bị loại'),
  ('PNK2611020002', 'YCNK2611020002', 'K030001', 'NV000013', '2026-10-19 16:00:00', 'Đã nhập kho', 'Lô premix/men đạt chuẩn'),
  ('PNK2611030001', 'YCNK2611030001', 'K040001', 'NV000015', '2026-10-20 16:00:00', 'Đã nhập kho', 'Đổi 1000 bao thành 120 kg, 400 thùng thành 260 kg'),
  ('PNK2611030002', 'YCNK2611030002', 'K010001', 'NV000009', '2026-10-20 16:00:00', 'Đã nhập kho', 'Nhập hai lô ngô, một lô sát hạn và một lô sẽ hết tồn'),
  ('PNK2611030003', 'YCNK2611030002', 'K050001', 'NV000017', '2026-10-20 16:00:00', 'Đã nhập kho', 'Cùng yêu cầu nhập nhiều lô ngô hạt'),
  ('PNK2611050001', 'YCNK2611050001', 'K020001', 'NV000011', '2026-10-22 16:00:00', 'Đã nhập kho', 'Thành phẩm theo bao'),
  ('PNK2611050002', 'YCNK2611050002', 'K050001', 'NV000017', '2026-10-22 16:00:00', 'Đã nhập kho', 'Bán thành phẩm, một lô sẽ xử lý tiêu hủy'),
  ('PNK2611060001', 'YCNK2611060001', 'K020001', 'NV000011', NULL, 'Đang xếp kệ', 'Chưa hoàn tất, không tạo biến động tồn'),
  ('PNK2611060002', 'YCNK2611060003', 'K050001', 'NV000017', NULL, 'Đã hủy', 'Phiếu hủy, không có dòng nhập/biến động'),
  ('PNK2610050011', 'YCNK2610050011', 'K010001', 'NV000009', '2026-10-05 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp hàng vào kệ lưu trữ'),
  ('PNK2610060012', 'YCNK2610060012', 'K010001', 'NV000009', '2026-10-06 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp hàng vào kệ lưu trữ'),
  ('PNK2610080013', 'YCNK2610080013', 'K010001', 'NV000009', '2026-10-08 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp hàng vào kệ lưu trữ'),
  ('PNK2610100014', 'YCNK2610100014', 'K010001', 'NV000009', '2026-10-10 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp hàng vào kệ lưu trữ'),
  ('PNK2610120015', 'YCNK2610120015', 'K010001', 'NV000009', '2026-10-12 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp hàng vào kệ lưu trữ'),
  ('PNK2610200016', 'YCNK2610200016', 'K040001', 'NV000015', '2026-10-20 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp hàng vào kệ lưu trữ'),
  ('PNK2610210017', 'YCNK2610210017', 'K040001', 'NV000015', '2026-10-21 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp hàng vào kệ lưu trữ'),
  ('PNK2610230018', 'YCNK2610230018', 'K030001', 'NV000013', '2026-10-23 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp hàng vào kệ lưu trữ'),
  ('PNK2610220019', 'YCNK2610220019', 'K030001', 'NV000013', '2026-10-22 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp hàng vào kệ lưu trữ'),
  ('PNK2610220020', 'YCNK2610220020', 'K030001', 'NV000013', '2026-10-22 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp hàng vào kệ lưu trữ'),
  ('PNK2610230021', 'YCNK2610230021', 'K030001', 'NV000013', '2026-10-23 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp hàng vào kệ lưu trữ'),
  ('PNK2610140022', 'YCNK2610140022', 'K020001', 'NV000011', '2026-10-14 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp mẻ sản xuất vào kệ lưu trữ'),
  ('PNK2610150023', 'YCNK2610150023', 'K020001', 'NV000011', '2026-10-15 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp mẻ sản xuất vào kệ lưu trữ'),
  ('PNK2610160024', 'YCNK2610160024', 'K020001', 'NV000011', '2026-10-16 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp mẻ sản xuất vào kệ lưu trữ'),
  ('PNK2610170025', 'YCNK2610170025', 'K020001', 'NV000011', '2026-10-17 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp mẻ sản xuất vào kệ lưu trữ'),
  ('PNK2610180026', 'YCNK2610180026', 'K020001', 'NV000011', '2026-10-18 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp mẻ sản xuất vào kệ lưu trữ'),
  ('PNK2610190027', 'YCNK2610190027', 'K050001', 'NV000017', '2026-10-19 16:00:00', 'Đã nhập kho', 'Hoàn tất xếp mẻ sản xuất vào kệ lưu trữ'),
  ('PNK2610240001', 'YCNK2610240001', 'K010001', 'NV000009', '2026-10-24 16:00:00', 'Đã nhập kho', 'Nhập kho lô ngô cận hạn'),
  ('PNK2610240002', 'YCNK2610240002', 'K020001', 'NV000011', '2026-10-24 16:00:00', 'Đã nhập kho', 'Nhập kho cám heo con cận hạn'),
    ('PNK2607040001', 'YCNK2607040001', 'K010001', 'NV000009', '2026-07-04 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000001'),
    ('PNK2607070002', 'YCNK2607070002', 'K010001', 'NV000009', '2026-07-07 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000002'),
    ('PNK2607100003', 'YCNK2607100003', 'K030001', 'NV000013', '2026-07-10 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000003'),
    ('PNK2607130004', 'YCNK2607130004', 'K030001', 'NV000013', '2026-07-13 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000004'),
    ('PNK2607160090', 'YCNK2607160090', 'K020001', 'NV000011', '2026-07-16 14:00:00', 'Đã nhập kho', 'Nhập kho thành phẩm hoàn tất'),
    ('PNK2608040001', 'YCNK2608040001', 'K010001', 'NV000009', '2026-08-04 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000003'),
    ('PNK2608070002', 'YCNK2608070002', 'K010001', 'NV000009', '2026-08-07 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000004'),
    ('PNK2608100003', 'YCNK2608100003', 'K030001', 'NV000013', '2026-08-10 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000005'),
    ('PNK2608130004', 'YCNK2608130004', 'K030001', 'NV000013', '2026-08-13 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000006'),
    ('PNK2608160090', 'YCNK2608160090', 'K020001', 'NV000011', '2026-08-16 14:00:00', 'Đã nhập kho', 'Nhập kho thành phẩm hoàn tất'),
    ('PNK2609040001', 'YCNK2609040001', 'K010001', 'NV000009', '2026-09-04 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000005'),
    ('PNK2609070002', 'YCNK2609070002', 'K010001', 'NV000009', '2026-09-07 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000006'),
    ('PNK2609100003', 'YCNK2609100003', 'K030001', 'NV000013', '2026-09-10 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000007'),
    ('PNK2609130004', 'YCNK2609130004', 'K030001', 'NV000013', '2026-09-13 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000008'),
    ('PNK2609160090', 'YCNK2609160090', 'K020001', 'NV000011', '2026-09-16 14:00:00', 'Đã nhập kho', 'Nhập kho thành phẩm hoàn tất'),
    ('PNK2610047001', 'YCNK2610047001', 'K010001', 'NV000009', '2026-10-04 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000007'),
    ('PNK2610077002', 'YCNK2610077002', 'K010001', 'NV000009', '2026-10-07 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000008'),
    ('PNK2610107003', 'YCNK2610107003', 'K030001', 'NV000013', '2026-10-10 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000009'),
    ('PNK2610137004', 'YCNK2610137004', 'K030001', 'NV000013', '2026-10-13 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000010'),
    ('PNK2610167090', 'YCNK2610167090', 'K020001', 'NV000011', '2026-10-16 14:00:00', 'Đã nhập kho', 'Nhập kho thành phẩm hoàn tất'),
    ('PNK2611048001', 'YCNK2611048001', 'K010001', 'NV000009', '2026-11-04 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000009'),
    ('PNK2611078002', 'YCNK2611078002', 'K010001', 'NV000009', '2026-11-07 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000010'),
    ('PNK2611108003', 'YCNK2611108003', 'K030001', 'NV000013', '2026-11-10 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000011'),
    ('PNK2611138004', 'YCNK2611138004', 'K030001', 'NV000013', '2026-11-13 15:00:00', 'Đã nhập kho', 'Đã nhập đủ hàng từ NCC000012'),
    ('PNK2611168090', 'YCNK2611168090', 'K020001', 'NV000011', '2026-11-16 14:00:00', 'Đã nhập kho', 'Nhập kho thành phẩm hoàn tất'),
  ('PNK2611169901', 'YCNK2611169901', 'K060001', 'NV000021', NULL, 'Đang xếp kệ', 'Phiếu mẫu đang chờ, không tăng tồn kho');

-- [19/38] ChiTietPhieuNhapKho | 90 dong
INSERT INTO `ChiTietPhieuNhapKho` (`maPhieuNhapKho`, `maLoHang`, `maViTri`, `soLuongNhap`, `donViTinh`, `heSoQuyDoiApDung`) VALUES
  ('PNK2611010001', 'LO2611010001', 'VT010101010001', 7000, 'kg', 1),
  ('PNK2611010001', 'LO2611010001', 'VT010102010002', 5000, 'kg', 1),
  ('PNK2611010001', 'LO2611010002', 'VT010201010003', 1000, 'kg', 1),
  ('PNK2611010001', 'LO2611010003', 'VT010202010004', 100, 'bao', 50),
  ('PNK2611020001', 'LO2611020001', 'VT010301010005', 80, 'bao', 40),
  ('PNK2611020001', 'LO2611020002', 'VT010202010004', 40, 'bao', 25),
  ('PNK2611020001', 'LO2611020003', 'VT010302010006', 300, 'kg', 1),
  ('PNK2611020002', 'LO2611020005', 'VT010101010043', 100, 'bao', 25),
  ('PNK2611020002', 'LO2611020006', 'VT010102010044', 80, 'thùng', 5),
  ('PNK2611030001', 'LO2611030001', 'VT010101010061', 1000, 'bao', 0.12),
  ('PNK2611030001', 'LO2611030002', 'VT010102010062', 400, 'thùng', 0.65),
  ('PNK2611030002', 'LO2611030003', 'VT010201010003', 500, 'kg', 1),
  ('PNK2611030002', 'LO2611030004', 'VT010201010003', 250, 'kg', 1),
  ('PNK2611030003', 'LO2611030005', 'VT010102010080', 2000, 'kg', 1),
  ('PNK2611050001', 'LO2611050002', 'VT010101010019', 200, 'bao', 20),
  ('PNK2611050001', 'LO2611050003', 'VT010102010020', 120, 'bao', 25),
  ('PNK2611050002', 'LO2611050004', 'VT010101010079', 600, 'kg', 1),
  ('PNK2611050002', 'LO2611050005', 'VT010101010079', 50, 'kg', 1),
  ('PNK2611060001', 'LO2611060001', 'VT010101010019', 5, 'bao', 20),
  ('PNK2610050011', 'LO2610050024', 'VT010102010002', 2000, 'kg', 1),
  ('PNK2610050011', 'LO2610050025', 'VT010202010004', 2000, 'kg', 1),
  ('PNK2610060012', 'LO2610060026', 'VT010102010002', 2000, 'kg', 1),
  ('PNK2610080013', 'LO2610080027', 'VT010201010003', 3000, 'kg', 1),
  ('PNK2610100014', 'LO2610100028', 'VT010201010003', 2000, 'kg', 1),
  ('PNK2610100014', 'LO2610100029', 'VT010201010003', 1500, 'kg', 1),
  ('PNK2610100014', 'LO2610100030', 'VT010301010005', 2000, 'kg', 1),
  ('PNK2610100014', 'LO2610100031', 'VT010301010005', 2000, 'kg', 1),
  ('PNK2610120015', 'LO2610120032', 'VT010302010006', 3000, 'kg', 1),
  ('PNK2610120015', 'LO2610120033', 'VT010302010006', 2000, 'kg', 1),
  ('PNK2610120015', 'LO2610120034', 'VT010302010006', 1500, 'kg', 1),
  ('PNK2610200016', 'LO2610200035', 'VT010101010061', 500, 'bao', 2.5),
  ('PNK2610210017', 'LO2610210036', 'VT010102010062', 20000, 'bao', 0.05),
  ('PNK2610210017', 'LO2610210037', 'VT010201010063', 2500, 'thùng', 0.4),
  ('PNK2610210017', 'LO2610210038', 'VT010202010064', 1200, 'kg', 1),
  ('PNK2610230018', 'LO2610230039', 'VT010101010043', 40, 'bao', 25),
  ('PNK2610220019', 'LO2610220040', 'VT010102010044', 80, 'bao', 25),
  ('PNK2610220020', 'LO2610220041', 'VT010201010045', 80, 'bao', 25),
  ('PNK2610230021', 'LO2610230042', 'VT010202010046', 60, 'bao', 25),
  ('PNK2610140022', 'LO2610140043', 'VT010102010020', 70, 'bao', 25),
  ('PNK2610140022', 'LO2610140044', 'VT010201010021', 80, 'bao', 25),
  ('PNK2610150023', 'LO2610150045', 'VT010201010021', 80, 'bao', 25),
  ('PNK2610150023', 'LO2610150046', 'VT010202010022', 80, 'bao', 25),
  ('PNK2610160024', 'LO2610160047', 'VT010202010022', 80, 'bao', 25),
  ('PNK2610160024', 'LO2610160048', 'VT010301010023', 80, 'bao', 25),
  ('PNK2610170025', 'LO2610170049', 'VT010301010023', 50, 'bao', 40),
  ('PNK2610170025', 'LO2610170050', 'VT010302010024', 50, 'bao', 40),
  ('PNK2610180026', 'LO2610180051', 'VT010302010024', 50, 'bao', 25),
  ('PNK2610180026', 'LO2610180052', 'VT010302010024', 50, 'bao', 25),
  ('PNK2610190027', 'LO2610190053', 'VT010101010079', 3000, 'kg', 1),
  ('PNK2610190027', 'LO2610190054', 'VT010102010080', 3000, 'kg', 1),
  ('PNK2610190027', 'LO2610190055', 'VT010201010081', 3500, 'kg', 1),
  ('PNK2610190027', 'LO2610190056', 'VT010202010082', 3000, 'kg', 1),
  ('PNK2610190027', 'LO2610190057', 'VT010301010083', 3000, 'kg', 1),
  ('PNK2610240001', 'LO2610240001', 'VT010101010001', 500, 'kg', 1),
  ('PNK2610240002', 'LO2610240002', 'VT010101010019', 20, 'bao', 20),
    ('PNK2607040001', 'LO2607040001', 'VT010101010001', 10000, 'kg', 1),
    ('PNK2607040001', 'LO2607040002', 'VT010102010002', 5000, 'kg', 1),
    ('PNK2607070002', 'LO2607070003', 'VT010201010003', 8000, 'kg', 1),
    ('PNK2607070002', 'LO2607070004', 'VT010202010004', 4000, 'kg', 1),
    ('PNK2607100003', 'LO2607100005', 'VT010202010046', 200, 'bao', 25),
    ('PNK2607130004', 'LO2607130007', 'VT010201010045', 5000, 'bao', 1),
    ('PNK2607160090', 'LO2607160090', 'VT010101010019', 500, 'bao', 25),
    ('PNK2608040001', 'LO2608040001', 'VT010101010001', 10000, 'kg', 1),
    ('PNK2608040001', 'LO2608040002', 'VT010102010002', 5000, 'kg', 1),
    ('PNK2608070002', 'LO2608070003', 'VT010201010003', 8000, 'kg', 1),
    ('PNK2608070002', 'LO2608070004', 'VT010202010004', 4000, 'kg', 1),
    ('PNK2608100003', 'LO2608100005', 'VT010202010046', 200, 'bao', 25),
    ('PNK2608130004', 'LO2608130007', 'VT010201010045', 5000, 'bao', 1),
    ('PNK2608160090', 'LO2608160090', 'VT010102010020', 500, 'bao', 25),
    ('PNK2609040001', 'LO2609040001', 'VT010101010001', 10000, 'kg', 1),
    ('PNK2609040001', 'LO2609040002', 'VT010102010002', 5000, 'kg', 1),
    ('PNK2609070002', 'LO2609070003', 'VT010201010003', 8000, 'kg', 1),
    ('PNK2609070002', 'LO2609070004', 'VT010202010004', 4000, 'kg', 1),
    ('PNK2609100003', 'LO2609100005', 'VT010202010046', 200, 'bao', 25),
    ('PNK2609130004', 'LO2609130007', 'VT010201010045', 5000, 'bao', 1),
    ('PNK2609160090', 'LO2609160090', 'VT010201010021', 500, 'bao', 25),
    ('PNK2610047001', 'LO2610047001', 'VT010101010001', 10000, 'kg', 1),
    ('PNK2610047001', 'LO2610047002', 'VT010102010002', 5000, 'kg', 1),
    ('PNK2610077002', 'LO2610077003', 'VT010201010003', 8000, 'kg', 1),
    ('PNK2610077002', 'LO2610077004', 'VT010202010004', 4000, 'kg', 1),
    ('PNK2610107003', 'LO2610107005', 'VT010202010046', 200, 'bao', 25),
    ('PNK2610137004', 'LO2610137007', 'VT010201010045', 5000, 'bao', 1),
    ('PNK2610167090', 'LO2610167090', 'VT010202010022', 500, 'bao', 25),
    ('PNK2611048001', 'LO2611048001', 'VT010101010001', 10000, 'kg', 1),
    ('PNK2611048001', 'LO2611048002', 'VT010102010002', 5000, 'kg', 1),
    ('PNK2611078002', 'LO2611078003', 'VT010201010003', 8000, 'kg', 1),
    ('PNK2611078002', 'LO2611078004', 'VT010202010004', 4000, 'kg', 1),
    ('PNK2611108003', 'LO2611108005', 'VT010202010046', 200, 'bao', 25),
    ('PNK2611138004', 'LO2611138007', 'VT010201010045', 5000, 'bao', 1),
    ('PNK2611168090', 'LO2611168090', 'VT010301010023', 500, 'bao', 25);

-- [20/38] TonKho | 103 dong
-- Ảnh chụp tồn vật lý và đang giữ theo lô - vị trí; đơn vị kg
INSERT INTO `TonKho` (`maLoHang`, `maViTri`, `soLuongTon`, `soLuongDaGiu`, `ngayCapNhatCuoi`) VALUES
  ('LO2611010001', 'VT010101010001', 7400, 0, '2026-10-27 09:00:00'),
  ('LO2611010001', 'VT010102010080', 2010, 0, '2026-10-27 09:00:00'),
  ('LO2611010001', 'VT010102010002', 2300, 0, '2026-10-27 09:00:00'),
  ('LO2611010002', 'VT010201010003', 700, 400, '2026-10-27 09:00:00'),
  ('LO2611010003', 'VT010202010004', 4450, 0, '2026-10-27 09:00:00'),
  ('LO2611020001', 'VT010301010005', 3178, 0, '2026-10-27 09:00:00'),
  ('LO2611020002', 'VT010202010004', 950, 0, '2026-10-27 09:00:00'),
  ('LO2611020003', 'VT010000010013', 300, 0, '2026-10-27 09:00:00'),
  ('LO2611020003', 'VT010302010006', 0, 0, '2026-10-27 09:00:00'),
  ('LO2611020005', 'VT010101010043', 2500, 0, '2026-10-27 09:00:00'),
  ('LO2611020006', 'VT010102010044', 400, 0, '2026-10-27 09:00:00'),
  ('LO2611030001', 'VT010101010061', 120, 0, '2026-10-27 09:00:00'),
  ('LO2611030002', 'VT010102010062', 227.5, 0, '2026-10-27 09:00:00'),
  ('LO2611030003', 'VT010201010003', 0, 0, '2026-10-27 09:00:00'),
  ('LO2611030004', 'VT010201010003', 0, 0, '2026-10-27 09:00:00'),
  ('LO2611030005', 'VT010102010080', 2000, 0, '2026-10-27 09:00:00'),
  ('LO2611050002', 'VT010101010019', 3200, 200, '2026-10-27 09:00:00'),
  ('LO2611050003', 'VT010102010020', 3000, 500, '2026-10-27 09:00:00'),
  ('LO2611050004', 'VT010101010079', 600, 0, '2026-10-27 09:00:00'),
  ('LO2611050005', 'VT010101010079', 0, 0, '2026-10-27 09:00:00'),
  ('LO2610050024', 'VT010102010002', 2000, 0, '2026-10-05 16:00:00'),
  ('LO2610050025', 'VT010202010004', 2000, 0, '2026-10-05 16:00:00'),
  ('LO2610060026', 'VT010102010002', 2000, 0, '2026-10-06 16:00:00'),
  ('LO2610080027', 'VT010201010003', 3000, 0, '2026-10-08 16:00:00'),
  ('LO2610100028', 'VT010201010003', 2000, 0, '2026-10-10 16:00:00'),
  ('LO2610100029', 'VT010201010003', 1500, 0, '2026-10-10 16:00:00'),
  ('LO2610100030', 'VT010301010005', 2000, 0, '2026-10-10 16:00:00'),
  ('LO2610100031', 'VT010301010005', 2000, 0, '2026-10-10 16:00:00'),
  ('LO2610120032', 'VT010302010006', 3000, 0, '2026-10-12 16:00:00'),
  ('LO2610120033', 'VT010302010006', 2000, 0, '2026-10-12 16:00:00'),
  ('LO2610120034', 'VT010302010006', 1500, 0, '2026-10-12 16:00:00'),
  ('LO2610200035', 'VT010101010061', 1250, 0, '2026-10-20 16:00:00'),
  ('LO2610210036', 'VT010102010062', 1000, 0, '2026-10-21 16:00:00'),
  ('LO2610210037', 'VT010201010063', 1000, 0, '2026-10-21 16:00:00'),
  ('LO2610210038', 'VT010202010064', 1200, 0, '2026-10-21 16:00:00'),
  ('LO2610230039', 'VT010101010043', 1000, 0, '2026-10-23 16:00:00'),
  ('LO2610220040', 'VT010102010044', 2000, 0, '2026-10-22 16:00:00'),
  ('LO2610220041', 'VT010201010045', 2000, 0, '2026-10-22 16:00:00'),
  ('LO2610230042', 'VT010202010046', 1500, 0, '2026-10-23 16:00:00'),
  ('LO2610140043', 'VT010102010020', 1750, 0, '2026-10-14 16:00:00'),
  ('LO2610140044', 'VT010201010021', 2000, 0, '2026-10-14 16:00:00'),
  ('LO2610150045', 'VT010201010021', 2000, 0, '2026-10-15 16:00:00'),
  ('LO2610150046', 'VT010202010022', 2000, 0, '2026-10-15 16:00:00'),
  ('LO2610160047', 'VT010202010022', 2000, 0, '2026-10-16 16:00:00'),
  ('LO2610160048', 'VT010301010023', 2000, 0, '2026-10-16 16:00:00'),
  ('LO2610170049', 'VT010301010023', 2000, 0, '2026-10-17 16:00:00'),
  ('LO2610170050', 'VT010302010024', 2000, 0, '2026-10-17 16:00:00'),
  ('LO2610180051', 'VT010302010024', 1250, 0, '2026-10-18 16:00:00'),
  ('LO2610180052', 'VT010302010024', 1250, 0, '2026-10-18 16:00:00'),
  ('LO2610190053', 'VT010101010079', 3000, 0, '2026-10-19 16:00:00'),
  ('LO2610190054', 'VT010102010080', 3000, 0, '2026-10-19 16:00:00'),
  ('LO2610190055', 'VT010201010081', 3500, 0, '2026-10-19 16:00:00'),
  ('LO2610190056', 'VT010202010082', 3000, 0, '2026-10-19 16:00:00'),
  ('LO2610190057', 'VT010301010083', 3000, 0, '2026-10-19 16:00:00'),
  ('LO2610240001', 'VT010101010001', 500, 0, '2026-10-24 16:00:00'),
  ('LO2610240002', 'VT010101010019', 400, 0, '2026-10-24 16:00:00'),
    ('LO2607040001', 'VT010101010001', 8585, 0, '2026-07-29 17:00:00'),
    ('LO2607040002', 'VT010102010002', 4940, 0, '2026-07-26 17:00:00'),
    ('LO2607070003', 'VT010201010003', 7995, 0, '2026-07-28 17:00:00'),
    ('LO2607070004', 'VT010202010004', 3995, 0, '2026-07-29 17:00:00'),
    ('LO2607100005', 'VT010202010046', 4995, 0, '2026-07-26 17:00:00'),
    ('LO2607130007', 'VT010201010045', 4995, 0, '2026-07-27 17:00:00'),
    ('LO2607160090', 'VT010101010019', 395, 0, '2026-07-28 17:00:00'),
    ('LO2607040001', 'VT010301010005', 110, 0, '2026-07-25 15:30:00'),
    ('LO2607040001', 'VT010302010006', 100, 0, '2026-07-24 09:30:00'),
    ('LO2608040001', 'VT010101010001', 8585, 0, '2026-08-29 17:00:00'),
    ('LO2608040002', 'VT010102010002', 4940, 0, '2026-08-26 17:00:00'),
    ('LO2608070003', 'VT010201010003', 7995, 0, '2026-08-28 17:00:00'),
    ('LO2608070004', 'VT010202010004', 3995, 0, '2026-08-29 17:00:00'),
    ('LO2608100005', 'VT010202010046', 4995, 0, '2026-08-26 17:00:00'),
    ('LO2608130007', 'VT010201010045', 4995, 0, '2026-08-27 17:00:00'),
    ('LO2608160090', 'VT010102010020', 395, 0, '2026-08-28 17:00:00'),
    ('LO2608040001', 'VT010301010005', 110, 0, '2026-08-25 15:30:00'),
    ('LO2608040001', 'VT010302010006', 100, 0, '2026-08-24 09:30:00'),
    ('LO2609040001', 'VT010101010001', 8585, 0, '2026-09-29 17:00:00'),
    ('LO2609040002', 'VT010102010002', 4940, 0, '2026-09-26 17:00:00'),
    ('LO2609070003', 'VT010201010003', 7995, 0, '2026-09-28 17:00:00'),
    ('LO2609070004', 'VT010202010004', 3995, 0, '2026-09-29 17:00:00'),
    ('LO2609100005', 'VT010202010046', 4995, 0, '2026-09-26 17:00:00'),
    ('LO2609130007', 'VT010201010045', 4995, 0, '2026-09-27 17:00:00'),
    ('LO2609160090', 'VT010201010021', 395, 0, '2026-09-28 17:00:00'),
    ('LO2609040001', 'VT010301010005', 110, 0, '2026-09-25 15:30:00'),
    ('LO2609040001', 'VT010302010006', 100, 0, '2026-09-24 09:30:00'),
    ('LO2610047001', 'VT010101010001', 8490, 0, '2026-10-25 15:00:00'),
    ('LO2610047002', 'VT010102010002', 4945, 0, '2026-10-27 17:00:00'),
    ('LO2610077003', 'VT010201010003', 7995, 0, '2026-10-28 17:00:00'),
    ('LO2610077004', 'VT010202010004', 3995, 0, '2026-10-29 17:00:00'),
    ('LO2610107005', 'VT010202010046', 4995, 0, '2026-10-26 17:00:00'),
    ('LO2610137007', 'VT010201010045', 4995, 0, '2026-10-27 17:00:00'),
    ('LO2610167090', 'VT010202010022', 395, 0, '2026-10-28 17:00:00'),
    ('LO2610047001', 'VT010301010005', 110, 0, '2026-10-25 15:30:00'),
    ('LO2610047001', 'VT010302010006', 100, 0, '2026-10-24 09:30:00'),
    ('LO2610047001', 'VT010202010004', 100, 0, '2026-10-25 09:30:00'),
    ('LO2611048001', 'VT010101010001', 8490, 0, '2026-11-25 15:00:00'),
    ('LO2611048002', 'VT010102010002', 4945, 0, '2026-11-27 17:00:00'),
    ('LO2611078003', 'VT010201010003', 7995, 0, '2026-11-28 17:00:00'),
    ('LO2611078004', 'VT010202010004', 3995, 0, '2026-11-29 17:00:00'),
    ('LO2611108005', 'VT010202010046', 4995, 0, '2026-11-26 17:00:00'),
    ('LO2611138007', 'VT010201010045', 4995, 0, '2026-11-27 17:00:00'),
    ('LO2611168090', 'VT010301010023', 395, 0, '2026-11-28 17:00:00'),
    ('LO2611048001', 'VT010301010005', 110, 0, '2026-11-25 15:30:00'),
    ('LO2611048001', 'VT010302010006', 100, 0, '2026-11-24 09:30:00'),
    ('LO2611048001', 'VT010202010004', 100, 0, '2026-11-25 09:30:00');

-- [21/38] LichSuBienDongTonKho | 207 dong
-- Nhật ký bất biến và đối soát tồn; có 7 loại giao dịch
INSERT INTO `LichSuBienDongTonKho` (`maLoHang`, `maViTri`, `loaiGiaoDich`, `soLuongBienDong`, `soLuongTonTruoc`, `soLuongTonSau`, `maChungTuLienQuan`, `maNhanVienThucHien`, `thoiGianPhatSinh`, `ghiChu`, `maBienDong`) VALUES
  ('LO2611010001', 'VT010101010001', 'Nhập kho', 7000, 0, 7000, 'PNK2611010001', 'NV000006', '2026-10-18 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261101000001'),
  ('LO2611010001', 'VT010102010002', 'Nhập kho', 5000, 0, 5000, 'PNK2611010001', 'NV000006', '2026-10-18 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261101000002'),
  ('LO2611010002', 'VT010201010003', 'Nhập kho', 1000, 0, 1000, 'PNK2611010001', 'NV000006', '2026-10-18 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261101000003'),
  ('LO2611010003', 'VT010202010004', 'Nhập kho', 5000, 0, 5000, 'PNK2611010001', 'NV000006', '2026-10-18 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261101000004'),
  ('LO2611020001', 'VT010301010005', 'Nhập kho', 3200, 0, 3200, 'PNK2611020001', 'NV000006', '2026-10-19 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261102000005'),
  ('LO2611020002', 'VT010202010004', 'Nhập kho', 1000, 0, 1000, 'PNK2611020001', 'NV000006', '2026-10-19 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261102000006'),
  ('LO2611020003', 'VT010302010006', 'Nhập kho', 300, 0, 300, 'PNK2611020001', 'NV000006', '2026-10-19 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261102000007'),
  ('LO2611020005', 'VT010101010043', 'Nhập kho', 2500, 0, 2500, 'PNK2611020002', 'NV000011', '2026-10-19 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261102000008'),
  ('LO2611020006', 'VT010102010044', 'Nhập kho', 400, 0, 400, 'PNK2611020002', 'NV000011', '2026-10-19 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261102000009'),
  ('LO2611030001', 'VT010101010061', 'Nhập kho', 120, 0, 120, 'PNK2611030001', 'NV000012', '2026-10-20 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261103000010'),
  ('LO2611030002', 'VT010102010062', 'Nhập kho', 260, 0, 260, 'PNK2611030001', 'NV000012', '2026-10-20 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261103000011'),
  ('LO2611030003', 'VT010201010003', 'Nhập kho', 500, 0, 500, 'PNK2611030002', 'NV000006', '2026-10-20 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261103000012'),
  ('LO2611030004', 'VT010201010003', 'Nhập kho', 250, 0, 250, 'PNK2611030002', 'NV000006', '2026-10-20 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261103000013'),
  ('LO2611030005', 'VT010102010080', 'Nhập kho', 2000, 0, 2000, 'PNK2611030003', 'NV000017', '2026-10-20 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261103000014'),
  ('LO2611050002', 'VT010101010019', 'Nhập kho', 4000, 0, 4000, 'PNK2611050001', 'NV000010', '2026-10-22 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261105000015'),
  ('LO2611050003', 'VT010102010020', 'Nhập kho', 3000, 0, 3000, 'PNK2611050001', 'NV000010', '2026-10-22 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261105000016'),
  ('LO2611050004', 'VT010101010079', 'Nhập kho', 600, 0, 600, 'PNK2611050002', 'NV000017', '2026-10-22 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261105000017'),
  ('LO2611050005', 'VT010101010079', 'Nhập kho', 50, 0, 50, 'PNK2611050002', 'NV000017', '2026-10-22 16:00:00', 'Hoàn tất nhập kho, số lượng quy đổi kg', 'BDTK261105000018'),
  ('LO2611010001', 'VT010102010002', 'Điều chuyển đi', -2000, 5000, 3000, 'PDC2611060001', 'NV000008', '2026-10-23 09:00:00', 'Bút toán DieuChuyenDi: rawA/rawB', 'BDTK261106000019'),
  ('LO2611010001', 'VT010102010080', 'Điều chuyển đến', 2000, 0, 2000, 'PDC2611060001', 'NV000008', '2026-10-23 09:00:00', 'Bút toán DieuChuyenDen: rawA/rawBackupA', 'BDTK261106000020'),
  ('LO2611010001', 'VT010102010002', 'Điều chuyển đi', -500, 3000, 2500, 'PDC2611060002', 'NV000008', '2026-10-23 09:00:00', 'Bút toán DieuChuyenDi: rawA/rawB', 'BDTK261106000021'),
  ('LO2611010001', 'VT010101010001', 'Điều chuyển đến', 500, 7000, 7500, 'PDC2611060002', 'NV000008', '2026-10-23 09:00:00', 'Bút toán DieuChuyenDen: rawA/rawA', 'BDTK261106000022'),
  ('LO2611020003', 'VT010302010006', 'Điều chuyển đi', -300, 300, 0, 'PDC2611060003', 'NV000008', '2026-10-23 09:00:00', 'Bút toán DieuChuyenDi: expired/rawFloor', 'BDTK261106000023'),
  ('LO2611020003', 'VT010000010013', 'Điều chuyển đến', 300, 0, 300, 'PDC2611060003', 'NV000008', '2026-10-23 09:00:00', 'Bút toán DieuChuyenDen: expired/badA', 'BDTK261106000024'),
  ('LO2611030004', 'VT010201010003', 'Xuất kho', -250, 250, 0, 'PXK2611060001', 'NV000007', '2026-10-23 13:00:00', 'Đã xuất thành công; tồn kho trừ theo KG', 'BDTK261106000025'),
  ('LO2611030003', 'VT010201010003', 'Xuất kho', -500, 500, 0, 'PXK2611070001', 'NV000007', '2026-10-24 13:00:00', 'Đã xuất thành công; tồn kho trừ theo KG', 'BDTK261107000026'),
  ('LO2611050002', 'VT010101010019', 'Xuất kho', -200, 4000, 3800, 'PXK2611070002', 'NV000010', '2026-10-24 13:00:00', 'Đã xuất thành công; tồn kho trừ theo KG', 'BDTK261107000027'),
  ('LO2611030002', 'VT010102010062', 'Xuất kho', -32.5, 260, 227.5, 'PXK2611080001', 'NV000012', '2026-10-25 13:00:00', 'Đã xuất thành công; tồn kho trừ theo KG', 'BDTK261108000028'),
  ('LO2611010002', 'VT010201010003', 'Xuất kho', -300, 1000, 700, 'PXK2611080002', 'NV000007', '2026-10-25 13:00:00', 'Đã xuất thành công; tồn kho trừ theo KG', 'BDTK261108000029'),
  ('LO2611010003', 'VT010202010004', 'Xuất kho', -500, 5000, 4500, 'PXK2611090001', 'NV000007', '2026-10-26 13:00:00', 'Đã xuất thành công; tồn kho trừ theo KG', 'BDTK261109000030'),
  ('LO2611050005', 'VT010101010079', 'Xuất kho', -50, 50, 0, 'PXK2611090002', 'NV000017', '2026-10-26 13:00:00', 'Đã xuất thành công; tồn kho trừ theo KG', 'BDTK261109000031'),
  ('LO2611050002', 'VT010101010019', 'Xuất kho', -600, 3800, 3200, 'PXK2611090003', 'NV000010', '2026-10-26 13:00:00', 'Đã xuất thành công; tồn kho trừ theo KG', 'BDTK261109000032'),
  ('LO2611020001', 'VT010301010005', 'Điều chỉnh giảm', -20, 3200, 3180, 'PDCTK2611090001', 'NV000003', '2026-10-26 18:00:00', 'Bút toán DieuChinhGiam: rice/rawE', 'BDTK261109000033'),
  ('LO2611010003', 'VT010202010004', 'Điều chỉnh tăng', 10, 4500, 4510, 'PDCTK2611090002', 'NV000003', '2026-10-26 18:00:00', 'Bút toán DieuChinhTang: soy/rawD', 'BDTK261109000034'),
  ('LO2611020001', 'VT010301010005', 'Hao hụt', -2, 3180, 3178, 'KIEMDINH-HAOHUT-01', 'NV000009', '2026-10-27 08:00:00', 'Ghi nhận hao hụt phát sinh sau đợt kiểm kê, 2 kg', 'BDTK261110000035'),
  ('LO2610050024', 'VT010102010002', 'Nhập kho', 2000, 0, 2000, 'PNK2610050011', 'NV000006', '2026-10-05 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261005000036'),
  ('LO2610050025', 'VT010202010004', 'Nhập kho', 2000, 0, 2000, 'PNK2610050011', 'NV000006', '2026-10-05 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261005000037'),
  ('LO2610060026', 'VT010102010002', 'Nhập kho', 2000, 0, 2000, 'PNK2610060012', 'NV000006', '2026-10-06 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261006000038'),
  ('LO2610080027', 'VT010201010003', 'Nhập kho', 3000, 0, 3000, 'PNK2610080013', 'NV000006', '2026-10-08 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261008000039'),
  ('LO2610100028', 'VT010201010003', 'Nhập kho', 2000, 0, 2000, 'PNK2610100014', 'NV000006', '2026-10-10 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261010000040'),
  ('LO2610100029', 'VT010201010003', 'Nhập kho', 1500, 0, 1500, 'PNK2610100014', 'NV000006', '2026-10-10 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261010000041'),
  ('LO2610100030', 'VT010301010005', 'Nhập kho', 2000, 0, 2000, 'PNK2610100014', 'NV000006', '2026-10-10 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261010000042'),
  ('LO2610100031', 'VT010301010005', 'Nhập kho', 2000, 0, 2000, 'PNK2610100014', 'NV000006', '2026-10-10 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261010000043'),
  ('LO2610120032', 'VT010302010006', 'Nhập kho', 3000, 0, 3000, 'PNK2610120015', 'NV000006', '2026-10-12 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261012000044'),
  ('LO2610120033', 'VT010302010006', 'Nhập kho', 2000, 0, 2000, 'PNK2610120015', 'NV000006', '2026-10-12 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261012000045'),
  ('LO2610120034', 'VT010302010006', 'Nhập kho', 1500, 0, 1500, 'PNK2610120015', 'NV000006', '2026-10-12 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261012000046'),
  ('LO2610200035', 'VT010101010061', 'Nhập kho', 1250, 0, 1250, 'PNK2610200016', 'NV000012', '2026-10-20 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261020000047'),
  ('LO2610210036', 'VT010102010062', 'Nhập kho', 1000, 0, 1000, 'PNK2610210017', 'NV000012', '2026-10-21 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261021000048'),
  ('LO2610210037', 'VT010201010063', 'Nhập kho', 1000, 0, 1000, 'PNK2610210017', 'NV000012', '2026-10-21 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261021000049'),
  ('LO2610210038', 'VT010202010064', 'Nhập kho', 1200, 0, 1200, 'PNK2610210017', 'NV000012', '2026-10-21 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261021000050'),
  ('LO2610230039', 'VT010101010043', 'Nhập kho', 1000, 0, 1000, 'PNK2610230018', 'NV000011', '2026-10-23 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261023000051'),
  ('LO2610220040', 'VT010102010044', 'Nhập kho', 2000, 0, 2000, 'PNK2610220019', 'NV000011', '2026-10-22 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261022000052'),
  ('LO2610220041', 'VT010201010045', 'Nhập kho', 2000, 0, 2000, 'PNK2610220020', 'NV000011', '2026-10-22 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261022000053'),
  ('LO2610230042', 'VT010202010046', 'Nhập kho', 1500, 0, 1500, 'PNK2610230021', 'NV000011', '2026-10-23 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261023000054'),
  ('LO2610140043', 'VT010102010020', 'Nhập kho', 1750, 0, 1750, 'PNK2610140022', 'NV000010', '2026-10-14 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261014000055'),
  ('LO2610140044', 'VT010201010021', 'Nhập kho', 2000, 0, 2000, 'PNK2610140022', 'NV000010', '2026-10-14 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261014000056'),
  ('LO2610150045', 'VT010201010021', 'Nhập kho', 2000, 0, 2000, 'PNK2610150023', 'NV000010', '2026-10-15 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261015000057'),
  ('LO2610150046', 'VT010202010022', 'Nhập kho', 2000, 0, 2000, 'PNK2610150023', 'NV000010', '2026-10-15 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261015000058'),
  ('LO2610160047', 'VT010202010022', 'Nhập kho', 2000, 0, 2000, 'PNK2610160024', 'NV000010', '2026-10-16 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261016000059'),
  ('LO2610160048', 'VT010301010023', 'Nhập kho', 2000, 0, 2000, 'PNK2610160024', 'NV000010', '2026-10-16 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261016000060'),
  ('LO2610170049', 'VT010301010023', 'Nhập kho', 2000, 0, 2000, 'PNK2610170025', 'NV000010', '2026-10-17 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261017000061'),
  ('LO2610170050', 'VT010302010024', 'Nhập kho', 2000, 0, 2000, 'PNK2610170025', 'NV000010', '2026-10-17 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261017000062'),
  ('LO2610180051', 'VT010302010024', 'Nhập kho', 1250, 0, 1250, 'PNK2610180026', 'NV000010', '2026-10-18 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261018000063'),
  ('LO2610180052', 'VT010302010024', 'Nhập kho', 1250, 0, 1250, 'PNK2610180026', 'NV000010', '2026-10-18 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261018000064'),
  ('LO2610190053', 'VT010101010079', 'Nhập kho', 3000, 0, 3000, 'PNK2610190027', 'NV000017', '2026-10-19 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261019000065'),
  ('LO2610190054', 'VT010102010080', 'Nhập kho', 3000, 0, 3000, 'PNK2610190027', 'NV000017', '2026-10-19 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261019000066'),
  ('LO2610190055', 'VT010201010081', 'Nhập kho', 3500, 0, 3500, 'PNK2610190027', 'NV000017', '2026-10-19 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261019000067'),
  ('LO2610190056', 'VT010202010082', 'Nhập kho', 3000, 0, 3000, 'PNK2610190027', 'NV000017', '2026-10-19 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261019000068'),
  ('LO2610190057', 'VT010301010083', 'Nhập kho', 3000, 0, 3000, 'PNK2610190027', 'NV000017', '2026-10-19 16:00:00', 'Hoàn tất nhập kho ban đầu, số lượng quy đổi kg', 'BDTK261019000069'),
  ('LO2610240001', 'VT010101010001', 'Nhập kho', 500, 0, 500, 'PNK2610240001', 'NV000006', '2026-10-24 16:00:00', 'Nhập kho lô cận hạn demo FEFO', 'BDTK261024000070'),
  ('LO2610240002', 'VT010101010019', 'Nhập kho', 400, 0, 400, 'PNK2610240002', 'NV000010', '2026-10-24 16:00:00', 'Nhập kho lô cám heo cận hạn demo FEFO', 'BDTK261024000071'),
    ('LO2611010001', 'VT010101010001', 'Xuất kho', -100, 7500, 7400, 'PXK2611100001', 'NV000007', '2026-10-27 09:30:00', 'Xuất bán ngô hạt vàng', 'BDTK261110000001'),
    ('LO2611010003', 'VT010202010004', 'Xuất kho', -50, 4510, 4460, 'PXK2611100001', 'NV000007', '2026-10-27 09:30:00', 'Xuất bán cám gạo', 'BDTK261110000002'),
    ('LO2611010001', 'VT010102010002', 'Xuất kho', -200, 2500, 2300, 'PXK2611100002', 'NV000007', '2026-10-27 10:45:00', 'Xuất cấp nguyên liệu SX', 'BDTK261110000003'),
    ('LO2611020002', 'VT010202010004', 'Xuất kho', -50, 1000, 950, 'PXK2611100003', 'NV000007', '2026-10-27 15:30:00', 'Xuất trả NCC', 'BDTK261110000004'),
    ('LO2611010003', 'VT010202010004', 'Điều chỉnh giảm', -10, 4460, 4450, 'PDCTK2611100001', 'NV000003', '2026-10-27 18:30:00', 'Điều chỉnh giảm kiểm kê', 'BDTK261110000005'),
    ('LO2611010001', 'VT010102010080', 'Điều chỉnh tăng', 10, 2000, 2010, 'PDCTK2611100002', 'NV000003', '2026-10-27 18:30:00', 'Điều chỉnh tăng kiểm kê', 'BDTK261110000006'),
    ('LO2607040001', 'VT010101010001', 'Nhập kho', 10000, 0, 10000, 'PNK2607040001', 'NV000006', '2026-07-04 15:00:00', 'Nhập kho lô LO2607040001', 'BDTK260704000001'),
    ('LO2607040002', 'VT010102010002', 'Nhập kho', 5000, 0, 5000, 'PNK2607040001', 'NV000006', '2026-07-04 15:00:00', 'Nhập kho lô LO2607040002', 'BDTK260704000002'),
    ('LO2607070003', 'VT010201010003', 'Nhập kho', 8000, 0, 8000, 'PNK2607070002', 'NV000006', '2026-07-07 15:00:00', 'Nhập kho lô LO2607070003', 'BDTK260707000003'),
    ('LO2607070004', 'VT010202010004', 'Nhập kho', 4000, 0, 4000, 'PNK2607070002', 'NV000006', '2026-07-07 15:00:00', 'Nhập kho lô LO2607070004', 'BDTK260707000004'),
    ('LO2607100005', 'VT010202010046', 'Nhập kho', 5000, 0, 5000, 'PNK2607100003', 'NV000006', '2026-07-10 15:00:00', 'Nhập kho lô LO2607100005', 'BDTK260710000005'),
    ('LO2607130007', 'VT010201010045', 'Nhập kho', 5000, 0, 5000, 'PNK2607130004', 'NV000006', '2026-07-13 15:00:00', 'Nhập kho lô LO2607130007', 'BDTK260713000006'),
    ('LO2607160090', 'VT010101010019', 'Nhập kho', 500, 0, 500, 'PNK2607160090', 'NV000007', '2026-07-16 14:00:00', 'Nhập thành phẩm từ XSX000002', 'BDTK260716000007'),
    ('LO2607160090', 'VT010101010019', 'Xuất kho', -50, 500, 450, 'PXK2607180001', 'NV000007', '2026-07-18 14:00:00', 'Xuất bán lô LO2607160090', 'BDTK260718000008'),
    ('LO2607040001', 'VT010101010001', 'Xuất kho', -200, 10000, 9800, 'PXK2607180005', 'NV000010', '2026-07-18 14:00:00', 'Xuất bán lô LO2607040001', 'BDTK260718000009'),
    ('LO2607160090', 'VT010101010019', 'Xuất kho', -50, 450, 400, 'PXK2607200002', 'NV000007', '2026-07-20 15:00:00', 'Xuất bán đợt 2 lô LO2607160090', 'BDTK260720000010'),
    ('LO2607040001', 'VT010101010001', 'Xuất kho', -1000, 9800, 8800, 'PXK2607210003', 'NV000006', '2026-07-21 11:00:00', 'Xuất sản xuất lô LO2607040001', 'BDTK260721000011'),
    ('LO2607040002', 'VT010102010002', 'Xuất kho', -50, 5000, 4950, 'PXK2607220004', 'NV000006', '2026-07-22 16:30:00', 'Xuất trả NCC lô LO2607040002', 'BDTK260722000012'),
    ('LO2607040001', 'VT010101010001', 'Điều chuyển đi', -100, 8800, 8700, 'PDC2607230001', 'NV000006', '2026-07-23 09:30:00', 'Chuyển đi ô VT010301010005', 'BDTK260723000013'),
    ('LO2607040001', 'VT010301010005', 'Điều chuyển đến', 100, 0, 100, 'PDC2607230001', 'NV000006', '2026-07-23 09:30:00', 'Chuyển đến từ ô VT010101010001', 'BDTK260723000014'),
    ('LO2607040001', 'VT010101010001', 'Điều chuyển đi', -100, 8700, 8600, 'PDC2607240002', 'NV000006', '2026-07-24 09:30:00', 'Chuyển đi ô VT010302010006', 'BDTK260724000015'),
    ('LO2607040001', 'VT010302010006', 'Điều chuyển đến', 100, 0, 100, 'PDC2607240002', 'NV000006', '2026-07-24 09:30:00', 'Chuyển đến từ ô VT010101010001', 'BDTK260724000016'),
    ('LO2607040001', 'VT010101010001', 'Điều chỉnh giảm', -10, 8600, 8590, 'PDCTK2607250001', 'NV000003', '2026-07-25 15:00:00', 'Giảm hao hụt kiểm kê PDCTK2607250001', 'BDTK260725000017'),
    ('LO2607040001', 'VT010301010005', 'Điều chỉnh tăng', 10, 100, 110, 'PDCTK2607250002', 'NV000003', '2026-07-25 15:30:00', 'Tăng tồn khớp thẻ kho PDCTK2607250002', 'BDTK260725000018'),
    ('LO2607040002', 'VT010102010002', 'Hao hụt', -5, 4950, 4945, 'EX260701', 'NV000006', '2026-07-27 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 1', 'BDTK260727000019'),
    ('LO2607070003', 'VT010201010003', 'Hao hụt', -5, 8000, 7995, 'EX260702', 'NV000006', '2026-07-28 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 2', 'BDTK260728000020'),
    ('LO2607070004', 'VT010202010004', 'Hao hụt', -5, 4000, 3995, 'EX260703', 'NV000006', '2026-07-29 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 3', 'BDTK260729000021'),
    ('LO2607100005', 'VT010202010046', 'Hao hụt', -5, 5000, 4995, 'EX260704', 'NV000006', '2026-07-26 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 4', 'BDTK260726000022'),
    ('LO2607130007', 'VT010201010045', 'Hao hụt', -5, 5000, 4995, 'EX260705', 'NV000006', '2026-07-27 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 5', 'BDTK260727000023'),
    ('LO2607160090', 'VT010101010019', 'Hao hụt', -5, 400, 395, 'EX260706', 'NV000006', '2026-07-28 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 6', 'BDTK260728000024'),
    ('LO2607040001', 'VT010101010001', 'Hao hụt', -5, 8590, 8585, 'EX260707', 'NV000006', '2026-07-29 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 7', 'BDTK260729000025'),
    ('LO2607040002', 'VT010102010002', 'Hao hụt', -5, 4945, 4940, 'EX260708', 'NV000006', '2026-07-26 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 8', 'BDTK260726000026'),
    ('LO2608040001', 'VT010101010001', 'Nhập kho', 10000, 0, 10000, 'PNK2608040001', 'NV000006', '2026-08-04 15:00:00', 'Nhập kho lô LO2608040001', 'BDTK260804000027'),
    ('LO2608040002', 'VT010102010002', 'Nhập kho', 5000, 0, 5000, 'PNK2608040001', 'NV000006', '2026-08-04 15:00:00', 'Nhập kho lô LO2608040002', 'BDTK260804000028'),
    ('LO2608070003', 'VT010201010003', 'Nhập kho', 8000, 0, 8000, 'PNK2608070002', 'NV000006', '2026-08-07 15:00:00', 'Nhập kho lô LO2608070003', 'BDTK260807000029'),
    ('LO2608070004', 'VT010202010004', 'Nhập kho', 4000, 0, 4000, 'PNK2608070002', 'NV000006', '2026-08-07 15:00:00', 'Nhập kho lô LO2608070004', 'BDTK260807000030'),
    ('LO2608100005', 'VT010202010046', 'Nhập kho', 5000, 0, 5000, 'PNK2608100003', 'NV000006', '2026-08-10 15:00:00', 'Nhập kho lô LO2608100005', 'BDTK260810000031'),
    ('LO2608130007', 'VT010201010045', 'Nhập kho', 5000, 0, 5000, 'PNK2608130004', 'NV000006', '2026-08-13 15:00:00', 'Nhập kho lô LO2608130007', 'BDTK260813000032'),
    ('LO2608160090', 'VT010102010020', 'Nhập kho', 500, 0, 500, 'PNK2608160090', 'NV000007', '2026-08-16 14:00:00', 'Nhập thành phẩm từ XSX000003', 'BDTK260816000033'),
    ('LO2608160090', 'VT010102010020', 'Xuất kho', -50, 500, 450, 'PXK2608180001', 'NV000007', '2026-08-18 14:00:00', 'Xuất bán lô LO2608160090', 'BDTK260818000034'),
    ('LO2608040001', 'VT010101010001', 'Xuất kho', -200, 10000, 9800, 'PXK2608180005', 'NV000010', '2026-08-18 14:00:00', 'Xuất bán lô LO2608040001', 'BDTK260818000035'),
    ('LO2608160090', 'VT010102010020', 'Xuất kho', -50, 450, 400, 'PXK2608200002', 'NV000007', '2026-08-20 15:00:00', 'Xuất bán đợt 2 lô LO2608160090', 'BDTK260820000036'),
    ('LO2608040001', 'VT010101010001', 'Xuất kho', -1000, 9800, 8800, 'PXK2608210003', 'NV000006', '2026-08-21 11:00:00', 'Xuất sản xuất lô LO2608040001', 'BDTK260821000037'),
    ('LO2608040002', 'VT010102010002', 'Xuất kho', -50, 5000, 4950, 'PXK2608220004', 'NV000006', '2026-08-22 16:30:00', 'Xuất trả NCC lô LO2608040002', 'BDTK260822000038'),
    ('LO2608040001', 'VT010101010001', 'Điều chuyển đi', -100, 8800, 8700, 'PDC2608230001', 'NV000006', '2026-08-23 09:30:00', 'Chuyển đi ô VT010301010005', 'BDTK260823000039'),
    ('LO2608040001', 'VT010301010005', 'Điều chuyển đến', 100, 0, 100, 'PDC2608230001', 'NV000006', '2026-08-23 09:30:00', 'Chuyển đến từ ô VT010101010001', 'BDTK260823000040'),
    ('LO2608040001', 'VT010101010001', 'Điều chuyển đi', -100, 8700, 8600, 'PDC2608240002', 'NV000006', '2026-08-24 09:30:00', 'Chuyển đi ô VT010302010006', 'BDTK260824000041'),
    ('LO2608040001', 'VT010302010006', 'Điều chuyển đến', 100, 0, 100, 'PDC2608240002', 'NV000006', '2026-08-24 09:30:00', 'Chuyển đến từ ô VT010101010001', 'BDTK260824000042'),
    ('LO2608040001', 'VT010101010001', 'Điều chỉnh giảm', -10, 8600, 8590, 'PDCTK2608250001', 'NV000003', '2026-08-25 15:00:00', 'Giảm hao hụt kiểm kê PDCTK2608250001', 'BDTK260825000043'),
    ('LO2608040001', 'VT010301010005', 'Điều chỉnh tăng', 10, 100, 110, 'PDCTK2608250002', 'NV000003', '2026-08-25 15:30:00', 'Tăng tồn khớp thẻ kho PDCTK2608250002', 'BDTK260825000044'),
    ('LO2608040002', 'VT010102010002', 'Hao hụt', -5, 4950, 4945, 'EX260801', 'NV000006', '2026-08-27 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 1', 'BDTK260827000045'),
    ('LO2608070003', 'VT010201010003', 'Hao hụt', -5, 8000, 7995, 'EX260802', 'NV000006', '2026-08-28 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 2', 'BDTK260828000046'),
    ('LO2608070004', 'VT010202010004', 'Hao hụt', -5, 4000, 3995, 'EX260803', 'NV000006', '2026-08-29 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 3', 'BDTK260829000047'),
    ('LO2608100005', 'VT010202010046', 'Hao hụt', -5, 5000, 4995, 'EX260804', 'NV000006', '2026-08-26 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 4', 'BDTK260826000048'),
    ('LO2608130007', 'VT010201010045', 'Hao hụt', -5, 5000, 4995, 'EX260805', 'NV000006', '2026-08-27 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 5', 'BDTK260827000049'),
    ('LO2608160090', 'VT010102010020', 'Hao hụt', -5, 400, 395, 'EX260806', 'NV000006', '2026-08-28 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 6', 'BDTK260828000050'),
    ('LO2608040001', 'VT010101010001', 'Hao hụt', -5, 8590, 8585, 'EX260807', 'NV000006', '2026-08-29 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 7', 'BDTK260829000051'),
    ('LO2608040002', 'VT010102010002', 'Hao hụt', -5, 4945, 4940, 'EX260808', 'NV000006', '2026-08-26 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 8', 'BDTK260826000052'),
    ('LO2609040001', 'VT010101010001', 'Nhập kho', 10000, 0, 10000, 'PNK2609040001', 'NV000006', '2026-09-04 15:00:00', 'Nhập kho lô LO2609040001', 'BDTK260904000053'),
    ('LO2609040002', 'VT010102010002', 'Nhập kho', 5000, 0, 5000, 'PNK2609040001', 'NV000006', '2026-09-04 15:00:00', 'Nhập kho lô LO2609040002', 'BDTK260904000054'),
    ('LO2609070003', 'VT010201010003', 'Nhập kho', 8000, 0, 8000, 'PNK2609070002', 'NV000006', '2026-09-07 15:00:00', 'Nhập kho lô LO2609070003', 'BDTK260907000055'),
    ('LO2609070004', 'VT010202010004', 'Nhập kho', 4000, 0, 4000, 'PNK2609070002', 'NV000006', '2026-09-07 15:00:00', 'Nhập kho lô LO2609070004', 'BDTK260907000056'),
    ('LO2609100005', 'VT010202010046', 'Nhập kho', 5000, 0, 5000, 'PNK2609100003', 'NV000006', '2026-09-10 15:00:00', 'Nhập kho lô LO2609100005', 'BDTK260910000057'),
    ('LO2609130007', 'VT010201010045', 'Nhập kho', 5000, 0, 5000, 'PNK2609130004', 'NV000006', '2026-09-13 15:00:00', 'Nhập kho lô LO2609130007', 'BDTK260913000058'),
    ('LO2609160090', 'VT010201010021', 'Nhập kho', 500, 0, 500, 'PNK2609160090', 'NV000007', '2026-09-16 14:00:00', 'Nhập thành phẩm từ XSX000001', 'BDTK260916000059'),
    ('LO2609160090', 'VT010201010021', 'Xuất kho', -50, 500, 450, 'PXK2609180001', 'NV000007', '2026-09-18 14:00:00', 'Xuất bán lô LO2609160090', 'BDTK260918000060'),
    ('LO2609040001', 'VT010101010001', 'Xuất kho', -200, 10000, 9800, 'PXK2609180005', 'NV000010', '2026-09-18 14:00:00', 'Xuất bán lô LO2609040001', 'BDTK260918000061'),
    ('LO2609160090', 'VT010201010021', 'Xuất kho', -50, 450, 400, 'PXK2609200002', 'NV000007', '2026-09-20 15:00:00', 'Xuất bán đợt 2 lô LO2609160090', 'BDTK260920000062'),
    ('LO2609040001', 'VT010101010001', 'Xuất kho', -1000, 9800, 8800, 'PXK2609210003', 'NV000006', '2026-09-21 11:00:00', 'Xuất sản xuất lô LO2609040001', 'BDTK260921000063'),
    ('LO2609040002', 'VT010102010002', 'Xuất kho', -50, 5000, 4950, 'PXK2609220004', 'NV000006', '2026-09-22 16:30:00', 'Xuất trả NCC lô LO2609040002', 'BDTK260922000064'),
    ('LO2609040001', 'VT010101010001', 'Điều chuyển đi', -100, 8800, 8700, 'PDC2609230001', 'NV000006', '2026-09-23 09:30:00', 'Chuyển đi ô VT010301010005', 'BDTK260923000065'),
    ('LO2609040001', 'VT010301010005', 'Điều chuyển đến', 100, 0, 100, 'PDC2609230001', 'NV000006', '2026-09-23 09:30:00', 'Chuyển đến từ ô VT010101010001', 'BDTK260923000066'),
    ('LO2609040001', 'VT010101010001', 'Điều chuyển đi', -100, 8700, 8600, 'PDC2609240002', 'NV000006', '2026-09-24 09:30:00', 'Chuyển đi ô VT010302010006', 'BDTK260924000067'),
    ('LO2609040001', 'VT010302010006', 'Điều chuyển đến', 100, 0, 100, 'PDC2609240002', 'NV000006', '2026-09-24 09:30:00', 'Chuyển đến từ ô VT010101010001', 'BDTK260924000068'),
    ('LO2609040001', 'VT010101010001', 'Điều chỉnh giảm', -10, 8600, 8590, 'PDCTK2609250001', 'NV000003', '2026-09-25 15:00:00', 'Giảm hao hụt kiểm kê PDCTK2609250001', 'BDTK260925000069'),
    ('LO2609040001', 'VT010301010005', 'Điều chỉnh tăng', 10, 100, 110, 'PDCTK2609250002', 'NV000003', '2026-09-25 15:30:00', 'Tăng tồn khớp thẻ kho PDCTK2609250002', 'BDTK260925000070'),
    ('LO2609040002', 'VT010102010002', 'Hao hụt', -5, 4950, 4945, 'EX260901', 'NV000006', '2026-09-27 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 1', 'BDTK260927000071'),
    ('LO2609070003', 'VT010201010003', 'Hao hụt', -5, 8000, 7995, 'EX260902', 'NV000006', '2026-09-28 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 2', 'BDTK260928000072'),
    ('LO2609070004', 'VT010202010004', 'Hao hụt', -5, 4000, 3995, 'EX260903', 'NV000006', '2026-09-29 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 3', 'BDTK260929000073'),
    ('LO2609100005', 'VT010202010046', 'Hao hụt', -5, 5000, 4995, 'EX260904', 'NV000006', '2026-09-26 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 4', 'BDTK260926000074'),
    ('LO2609130007', 'VT010201010045', 'Hao hụt', -5, 5000, 4995, 'EX260905', 'NV000006', '2026-09-27 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 5', 'BDTK260927000075'),
    ('LO2609160090', 'VT010201010021', 'Hao hụt', -5, 400, 395, 'EX260906', 'NV000006', '2026-09-28 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 6', 'BDTK260928000076'),
    ('LO2609040001', 'VT010101010001', 'Hao hụt', -5, 8590, 8585, 'EX260907', 'NV000006', '2026-09-29 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 7', 'BDTK260929000077'),
    ('LO2609040002', 'VT010102010002', 'Hao hụt', -5, 4945, 4940, 'EX260908', 'NV000006', '2026-09-26 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 8', 'BDTK260926000078'),
    ('LO2610047001', 'VT010101010001', 'Nhập kho', 10000, 0, 10000, 'PNK2610047001', 'NV000006', '2026-10-04 15:00:00', 'Nhập kho lô LO2610047001', 'BDTK261004000079'),
    ('LO2610047002', 'VT010102010002', 'Nhập kho', 5000, 0, 5000, 'PNK2610047001', 'NV000006', '2026-10-04 15:00:00', 'Nhập kho lô LO2610047002', 'BDTK261004000080'),
    ('LO2610077003', 'VT010201010003', 'Nhập kho', 8000, 0, 8000, 'PNK2610077002', 'NV000006', '2026-10-07 15:00:00', 'Nhập kho lô LO2610077003', 'BDTK261007000081'),
    ('LO2610077004', 'VT010202010004', 'Nhập kho', 4000, 0, 4000, 'PNK2610077002', 'NV000006', '2026-10-07 15:00:00', 'Nhập kho lô LO2610077004', 'BDTK261007000082'),
    ('LO2610107005', 'VT010202010046', 'Nhập kho', 5000, 0, 5000, 'PNK2610107003', 'NV000006', '2026-10-10 15:00:00', 'Nhập kho lô LO2610107005', 'BDTK261010000083'),
    ('LO2610137007', 'VT010201010045', 'Nhập kho', 5000, 0, 5000, 'PNK2610137004', 'NV000006', '2026-10-13 15:00:00', 'Nhập kho lô LO2610137007', 'BDTK261013000084'),
    ('LO2610167090', 'VT010202010022', 'Nhập kho', 500, 0, 500, 'PNK2610167090', 'NV000007', '2026-10-16 14:00:00', 'Nhập thành phẩm từ XSX000002', 'BDTK261016000085'),
    ('LO2610167090', 'VT010202010022', 'Xuất kho', -50, 500, 450, 'PXK2610187001', 'NV000007', '2026-10-18 14:00:00', 'Xuất bán lô LO2610167090', 'BDTK261018000086'),
    ('LO2610047001', 'VT010101010001', 'Xuất kho', -200, 10000, 9800, 'PXK2610187005', 'NV000010', '2026-10-18 14:00:00', 'Xuất bán lô LO2610047001', 'BDTK261018000087'),
    ('LO2610167090', 'VT010202010022', 'Xuất kho', -50, 450, 400, 'PXK2610207002', 'NV000007', '2026-10-20 15:00:00', 'Xuất bán đợt 2 lô LO2610167090', 'BDTK261020000088'),
    ('LO2610047001', 'VT010101010001', 'Xuất kho', -1000, 9800, 8800, 'PXK2610217003', 'NV000006', '2026-10-21 11:00:00', 'Xuất sản xuất lô LO2610047001', 'BDTK261021000089'),
    ('LO2610047002', 'VT010102010002', 'Xuất kho', -50, 5000, 4950, 'PXK2610227004', 'NV000006', '2026-10-22 16:30:00', 'Xuất trả NCC lô LO2610047002', 'BDTK261022000090'),
    ('LO2610047001', 'VT010101010001', 'Điều chuyển đi', -100, 8800, 8700, 'PDC2610237001', 'NV000006', '2026-10-23 09:30:00', 'Chuyển đi ô VT010301010005', 'BDTK261023000091'),
    ('LO2610047001', 'VT010301010005', 'Điều chuyển đến', 100, 0, 100, 'PDC2610237001', 'NV000006', '2026-10-23 09:30:00', 'Chuyển đến từ ô VT010101010001', 'BDTK261023000092'),
    ('LO2610047001', 'VT010101010001', 'Điều chuyển đi', -100, 8700, 8600, 'PDC2610247002', 'NV000006', '2026-10-24 09:30:00', 'Chuyển đi ô VT010302010006', 'BDTK261024000093'),
    ('LO2610047001', 'VT010302010006', 'Điều chuyển đến', 100, 0, 100, 'PDC2610247002', 'NV000006', '2026-10-24 09:30:00', 'Chuyển đến từ ô VT010101010001', 'BDTK261024000094'),
    ('LO2610047001', 'VT010101010001', 'Điều chuyển đi', -100, 8600, 8500, 'PDC2610257003', 'NV000006', '2026-10-25 09:30:00', 'Chuyển đi ô VT010202010004', 'BDTK261025000095'),
    ('LO2610047001', 'VT010202010004', 'Điều chuyển đến', 100, 0, 100, 'PDC2610257003', 'NV000006', '2026-10-25 09:30:00', 'Chuyển đến từ ô VT010101010001', 'BDTK261025000096'),
    ('LO2610047001', 'VT010101010001', 'Điều chỉnh giảm', -10, 8500, 8490, 'PDCTK2610257001', 'NV000003', '2026-10-25 15:00:00', 'Giảm hao hụt kiểm kê PDCTK2610257001', 'BDTK261025000097'),
    ('LO2610047001', 'VT010301010005', 'Điều chỉnh tăng', 10, 100, 110, 'PDCTK2610257002', 'NV000003', '2026-10-25 15:30:00', 'Tăng tồn khớp thẻ kho PDCTK2610257002', 'BDTK261025000098'),
    ('LO2610047002', 'VT010102010002', 'Hao hụt', -5, 4950, 4945, 'EX261001', 'NV000006', '2026-10-27 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 1', 'BDTK261027000099'),
    ('LO2610077003', 'VT010201010003', 'Hao hụt', -5, 8000, 7995, 'EX261002', 'NV000006', '2026-10-28 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 2', 'BDTK261028000100'),
    ('LO2610077004', 'VT010202010004', 'Hao hụt', -5, 4000, 3995, 'EX261003', 'NV000006', '2026-10-29 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 3', 'BDTK261029000101'),
    ('LO2610107005', 'VT010202010046', 'Hao hụt', -5, 5000, 4995, 'EX261004', 'NV000006', '2026-10-26 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 4', 'BDTK261026000102'),
    ('LO2610137007', 'VT010201010045', 'Hao hụt', -5, 5000, 4995, 'EX261005', 'NV000006', '2026-10-27 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 5', 'BDTK261027000103'),
    ('LO2610167090', 'VT010202010022', 'Hao hụt', -5, 400, 395, 'EX261006', 'NV000006', '2026-10-28 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 6', 'BDTK261028000104'),
    ('LO2611048001', 'VT010101010001', 'Nhập kho', 10000, 0, 10000, 'PNK2611048001', 'NV000006', '2026-11-04 15:00:00', 'Nhập kho lô LO2611048001', 'BDTK261104000105'),
    ('LO2611048002', 'VT010102010002', 'Nhập kho', 5000, 0, 5000, 'PNK2611048001', 'NV000006', '2026-11-04 15:00:00', 'Nhập kho lô LO2611048002', 'BDTK261104000106'),
    ('LO2611078003', 'VT010201010003', 'Nhập kho', 8000, 0, 8000, 'PNK2611078002', 'NV000006', '2026-11-07 15:00:00', 'Nhập kho lô LO2611078003', 'BDTK261107000107'),
    ('LO2611078004', 'VT010202010004', 'Nhập kho', 4000, 0, 4000, 'PNK2611078002', 'NV000006', '2026-11-07 15:00:00', 'Nhập kho lô LO2611078004', 'BDTK261107000108'),
    ('LO2611108005', 'VT010202010046', 'Nhập kho', 5000, 0, 5000, 'PNK2611108003', 'NV000006', '2026-11-10 15:00:00', 'Nhập kho lô LO2611108005', 'BDTK261110000109'),
    ('LO2611138007', 'VT010201010045', 'Nhập kho', 5000, 0, 5000, 'PNK2611138004', 'NV000006', '2026-11-13 15:00:00', 'Nhập kho lô LO2611138007', 'BDTK261113000110'),
    ('LO2611168090', 'VT010301010023', 'Nhập kho', 500, 0, 500, 'PNK2611168090', 'NV000007', '2026-11-16 14:00:00', 'Nhập thành phẩm từ XSX000003', 'BDTK261116000111'),
    ('LO2611168090', 'VT010301010023', 'Xuất kho', -50, 500, 450, 'PXK2611188001', 'NV000007', '2026-11-18 14:00:00', 'Xuất bán lô LO2611168090', 'BDTK261118000112'),
    ('LO2611048001', 'VT010101010001', 'Xuất kho', -200, 10000, 9800, 'PXK2611188005', 'NV000010', '2026-11-18 14:00:00', 'Xuất bán lô LO2611048001', 'BDTK261118000113'),
    ('LO2611168090', 'VT010301010023', 'Xuất kho', -50, 450, 400, 'PXK2611208002', 'NV000007', '2026-11-20 15:00:00', 'Xuất bán đợt 2 lô LO2611168090', 'BDTK261120000114'),
    ('LO2611048001', 'VT010101010001', 'Xuất kho', -1000, 9800, 8800, 'PXK2611218003', 'NV000006', '2026-11-21 11:00:00', 'Xuất sản xuất lô LO2611048001', 'BDTK261121000115'),
    ('LO2611048002', 'VT010102010002', 'Xuất kho', -50, 5000, 4950, 'PXK2611228004', 'NV000006', '2026-11-22 16:30:00', 'Xuất trả NCC lô LO2611048002', 'BDTK261122000116'),
    ('LO2611048001', 'VT010101010001', 'Điều chuyển đi', -100, 8800, 8700, 'PDC2611238001', 'NV000006', '2026-11-23 09:30:00', 'Chuyển đi ô VT010301010005', 'BDTK261123000117'),
    ('LO2611048001', 'VT010301010005', 'Điều chuyển đến', 100, 0, 100, 'PDC2611238001', 'NV000006', '2026-11-23 09:30:00', 'Chuyển đến từ ô VT010101010001', 'BDTK261123000118'),
    ('LO2611048001', 'VT010101010001', 'Điều chuyển đi', -100, 8700, 8600, 'PDC2611248002', 'NV000006', '2026-11-24 09:30:00', 'Chuyển đi ô VT010302010006', 'BDTK261124000119'),
    ('LO2611048001', 'VT010302010006', 'Điều chuyển đến', 100, 0, 100, 'PDC2611248002', 'NV000006', '2026-11-24 09:30:00', 'Chuyển đến từ ô VT010101010001', 'BDTK261124000120'),
    ('LO2611048001', 'VT010101010001', 'Điều chuyển đi', -100, 8600, 8500, 'PDC2611258003', 'NV000006', '2026-11-25 09:30:00', 'Chuyển đi ô VT010202010004', 'BDTK261125000121'),
    ('LO2611048001', 'VT010202010004', 'Điều chuyển đến', 100, 0, 100, 'PDC2611258003', 'NV000006', '2026-11-25 09:30:00', 'Chuyển đến từ ô VT010101010001', 'BDTK261125000122'),
    ('LO2611048001', 'VT010101010001', 'Điều chỉnh giảm', -10, 8500, 8490, 'PDCTK2611258001', 'NV000003', '2026-11-25 15:00:00', 'Giảm hao hụt kiểm kê PDCTK2611258001', 'BDTK261125000123'),
    ('LO2611048001', 'VT010301010005', 'Điều chỉnh tăng', 10, 100, 110, 'PDCTK2611258002', 'NV000003', '2026-11-25 15:30:00', 'Tăng tồn khớp thẻ kho PDCTK2611258002', 'BDTK261125000124'),
    ('LO2611048002', 'VT010102010002', 'Hao hụt', -5, 4950, 4945, 'EX261101', 'NV000006', '2026-11-27 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 1', 'BDTK261127000125'),
    ('LO2611078003', 'VT010201010003', 'Hao hụt', -5, 8000, 7995, 'EX261102', 'NV000006', '2026-11-28 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 2', 'BDTK261128000126'),
    ('LO2611078004', 'VT010202010004', 'Hao hụt', -5, 4000, 3995, 'EX261103', 'NV000006', '2026-11-29 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 3', 'BDTK261129000127'),
    ('LO2611108005', 'VT010202010046', 'Hao hụt', -5, 5000, 4995, 'EX261104', 'NV000006', '2026-11-26 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 4', 'BDTK261126000128'),
    ('LO2611138007', 'VT010201010045', 'Hao hụt', -5, 5000, 4995, 'EX261105', 'NV000006', '2026-11-27 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 5', 'BDTK261127000129'),
    ('LO2611168090', 'VT010301010023', 'Hao hụt', -5, 400, 395, 'EX261106', 'NV000006', '2026-11-28 17:00:00', 'Ghi nhận hao hụt định mức lưu kho đợt 6', 'BDTK261128000130');

-- [22/38] PhieuDieuChuyen | 18 dong
INSERT INTO `PhieuDieuChuyen` (`maPhieuDieuChuyen`, `maLoHang`, `maViTriNguon`, `maViTriDich`, `soLuongDuKien`, `soLuongThucChuyen`, `maNhanVienYeuCau`, `maNhanVienThucHien`, `ngayYeuCau`, `ngayHoanTat`, `trangThai`, `lyDoDieuChuyen`) VALUES
  ('PDC2611060001', 'LO2611010001', 'VT010102010002', 'VT010102010080', 2000, 2000, 'NV000003', 'NV000008', '2026-10-23 07:30:00', '2026-10-23 09:00:00', 'Đã hoàn tất', 'Giải tỏa kho nguyên liệu chính qua kho dự phòng'),
  ('PDC2611060002', 'LO2611010001', 'VT010102010002', 'VT010101010001', 600, 500, 'NV000003', 'NV000008', '2026-10-23 07:30:00', '2026-10-23 09:00:00', 'Đã hoàn tất', 'Chỉ chuyển thực tế 500/600 kg theo xác nhận'),
  ('PDC2611060003', 'LO2611020003', 'VT010302010006', 'VT010000010013', 300, 300, 'NV000003', 'NV000008', '2026-10-23 07:30:00', '2026-10-23 09:00:00', 'Đã hoàn tất', 'Chuyển lô hết hạn vào khu hàng lỗi'),
  ('PDC2611070001', 'LO2611010001', 'VT010101010001', 'VT010000010037', 200, 80, 'NV000003', 'NV000008', '2026-10-24 07:30:00', NULL, 'Đang thực hiện', 'Đang di dời, chưa xác nhận hoàn tất nên chưa ghi sổ'),
  ('PDC2611070002', 'LO2611020001', 'VT010301010005', 'VT010000010037', 300, NULL, 'NV000003', NULL, '2026-10-24 07:30:00', NULL, 'Chờ điều chuyển', 'Đã lập kế hoạch, chờ nhân viên thực hiện'),
  ('PDC2611070003', 'LO2611010003', 'VT010202010004', 'VT010301010005', 100, NULL, 'NV000003', NULL, '2026-10-24 07:30:00', NULL, 'Đã hủy', 'Hủy do thay đổi yêu cầu sản xuất'),
    ('PDC2607230001', 'LO2607040001', 'VT010101010001', 'VT010301010005', 100, 100, 'NV000003', 'NV000006', '2026-07-23 08:00:00', '2026-07-23 09:30:00', 'Đã hoàn tất', 'Điều chuyển sắp xếp lại kho 1'),
    ('PDC2607240002', 'LO2607040001', 'VT010101010001', 'VT010302010006', 100, 100, 'NV000003', 'NV000006', '2026-07-24 08:00:00', '2026-07-24 09:30:00', 'Đã hoàn tất', 'Điều chuyển sắp xếp lại kho 2'),
    ('PDC2608230001', 'LO2608040001', 'VT010101010001', 'VT010301010005', 100, 100, 'NV000003', 'NV000006', '2026-08-23 08:00:00', '2026-08-23 09:30:00', 'Đã hoàn tất', 'Điều chuyển sắp xếp lại kho 1'),
    ('PDC2608240002', 'LO2608040001', 'VT010101010001', 'VT010302010006', 100, 100, 'NV000003', 'NV000006', '2026-08-24 08:00:00', '2026-08-24 09:30:00', 'Đã hoàn tất', 'Điều chuyển sắp xếp lại kho 2'),
    ('PDC2609230001', 'LO2609040001', 'VT010101010001', 'VT010301010005', 100, 100, 'NV000003', 'NV000006', '2026-09-23 08:00:00', '2026-09-23 09:30:00', 'Đã hoàn tất', 'Điều chuyển sắp xếp lại kho 1'),
    ('PDC2609240002', 'LO2609040001', 'VT010101010001', 'VT010302010006', 100, 100, 'NV000003', 'NV000006', '2026-09-24 08:00:00', '2026-09-24 09:30:00', 'Đã hoàn tất', 'Điều chuyển sắp xếp lại kho 2'),
    ('PDC2610237001', 'LO2610047001', 'VT010101010001', 'VT010301010005', 100, 100, 'NV000003', 'NV000006', '2026-10-23 08:00:00', '2026-10-23 09:30:00', 'Đã hoàn tất', 'Điều chuyển sắp xếp lại kho 1'),
    ('PDC2610247002', 'LO2610047001', 'VT010101010001', 'VT010302010006', 100, 100, 'NV000003', 'NV000006', '2026-10-24 08:00:00', '2026-10-24 09:30:00', 'Đã hoàn tất', 'Điều chuyển sắp xếp lại kho 2'),
    ('PDC2610257003', 'LO2610047001', 'VT010101010001', 'VT010202010004', 100, 100, 'NV000003', 'NV000006', '2026-10-25 08:00:00', '2026-10-25 09:30:00', 'Đã hoàn tất', 'Điều chuyển sắp xếp lại kho 3'),
    ('PDC2611238001', 'LO2611048001', 'VT010101010001', 'VT010301010005', 100, 100, 'NV000003', 'NV000006', '2026-11-23 08:00:00', '2026-11-23 09:30:00', 'Đã hoàn tất', 'Điều chuyển sắp xếp lại kho 1'),
    ('PDC2611248002', 'LO2611048001', 'VT010101010001', 'VT010302010006', 100, 100, 'NV000003', 'NV000006', '2026-11-24 08:00:00', '2026-11-24 09:30:00', 'Đã hoàn tất', 'Điều chuyển sắp xếp lại kho 2'),
    ('PDC2611258003', 'LO2611048001', 'VT010101010001', 'VT010202010004', 100, 100, 'NV000003', 'NV000006', '2026-11-25 08:00:00', '2026-11-25 09:30:00', 'Đã hoàn tất', 'Điều chuyển sắp xếp lại kho 3');

-- [23/38] DonHang | 32 dong
INSERT INTO `DonHang` (`maDonHang`, `tenKhachHang`, `soDienThoai`, `diaChiGiao`, `ngayDatHang`, `ngayGiaoDuKien`, `trangThai`) VALUES
  ('DH2611060001', 'Trang trại Bình Minh - mua lô sát hạn trước', '0930000001', 'Địa chỉ khách hàng minh họa', '2026-10-23 07:00:00', '2026-10-25', 'Đã xuất đủ'),
  ('DH2611070001', 'Trang trại Nam Sơn - xuất ngô FEFO', '0930000002', 'Địa chỉ khách hàng minh họa', '2026-10-24 07:00:00', '2026-10-26', 'Đã xuất đủ'),
  ('DH2611070002', 'Đại lý Thức ăn Thành Công - giao một phần', '0930000003', 'Địa chỉ khách hàng minh họa', '2026-10-24 07:00:00', '2026-10-26', 'Đang xuất kho'),
  ('DH2611070003', 'Trại gà Hoàng Gia - giữ chỗ', '0930000004', 'Địa chỉ khách hàng minh họa', '2026-10-24 07:00:00', '2026-10-26', 'Chờ xuất kho'),
  ('DH2611070004', 'Trang trại hủy đặt hàng', '0930000005', 'Địa chỉ khách hàng minh họa', '2026-10-24 07:00:00', '2026-10-26', 'Đã hủy'),
  ('DH2611070005', 'Khách hàng đặt thùng carton', '0930000006', 'Địa chỉ khách hàng minh họa', '2026-10-24 07:00:00', '2026-10-26', 'Đã xuất đủ'),
  ('DH2611080001', 'Trại heo cần ngô tháng 11', '0930000007', 'Địa chỉ khách hàng minh họa', '2026-10-25 07:00:00', '2026-10-27', 'Chờ xuất kho'),
  ('DH2611080002', 'Đại lý Thức ăn Phúc An', '0930000008', 'Địa chỉ khách hàng minh họa', '2026-10-25 07:00:00', '2026-10-27', 'Đã xuất đủ'),
  ('DH2611080003', 'Đơn hàng đang chờ duyệt', '0930000009', 'Địa chỉ khách hàng minh họa', '2026-10-25 07:00:00', '2026-10-27', 'Chờ xuất kho'),
  ('DH2611080004', 'Đơn yêu cầu xuất đã bị từ chối', '0930000010', 'Địa chỉ khách hàng minh họa', '2026-10-25 07:00:00', '2026-10-27', 'Chờ xuất kho'),
  ('DH2611090001', 'Đơn nhiều mặt hàng chưa xuất', '0930000011', 'Địa chỉ khách hàng minh họa', '2026-10-26 07:00:00', '2026-11-11', 'Chờ xuất kho'),
  ('DH2611090002', 'Khách không khai điện thoại', NULL, NULL, '2026-10-26 07:00:00', '2026-11-11', 'Chờ xuất kho'),
    ('DH2607180001', 'Công ty TNHH Thủy sản Bến Tre', '0934567890', 'Châu Thành, Bến Tre', '2026-07-18 08:00:00', '2026-07-20', 'Đã xuất đủ'),
    ('DH2607200002', 'Trang trại Bò sữa Mộc Châu Farm', '0945678901', 'Mộc Châu, Sơn La', '2026-07-20 08:00:00', '2026-07-22', 'Đã xuất đủ'),
    ('DH2607220003', 'Đại lý Thức ăn Chăn nuôi Hoàng Phát', '0956789012', 'Long Khánh, Đồng Nai', '2026-07-22 08:00:00', '2026-07-24', 'Đã xuất đủ'),
    ('DH2607240004', 'Trang trại Gia cầm Minh Dư', '0967890123', 'Tuy Phước, Bình Định', '2026-07-24 08:00:00', '2026-07-26', 'Đang xuất kho'),
    ('DH2608180001', 'Trang trại Bò sữa Mộc Châu Farm', '0945678901', 'Mộc Châu, Sơn La', '2026-08-18 08:00:00', '2026-08-20', 'Đã xuất đủ'),
    ('DH2608200002', 'Đại lý Thức ăn Chăn nuôi Hoàng Phát', '0956789012', 'Long Khánh, Đồng Nai', '2026-08-20 08:00:00', '2026-08-22', 'Đã xuất đủ'),
    ('DH2608220003', 'Trang trại Gia cầm Minh Dư', '0967890123', 'Tuy Phước, Bình Định', '2026-08-22 08:00:00', '2026-08-24', 'Đã xuất đủ'),
    ('DH2608240004', 'Trang trại Heo giống CP Bình Dương', '0912345678', 'Thủ Dầu Một, Bình Dương', '2026-08-24 08:00:00', '2026-08-26', 'Đang xuất kho'),
    ('DH2609180001', 'Đại lý Thức ăn Chăn nuôi Hoàng Phát', '0956789012', 'Long Khánh, Đồng Nai', '2026-09-18 08:00:00', '2026-09-20', 'Đã xuất đủ'),
    ('DH2609200002', 'Trang trại Gia cầm Minh Dư', '0967890123', 'Tuy Phước, Bình Định', '2026-09-20 08:00:00', '2026-09-22', 'Đã xuất đủ'),
    ('DH2609220003', 'Trang trại Heo giống CP Bình Dương', '0912345678', 'Thủ Dầu Một, Bình Dương', '2026-09-22 08:00:00', '2026-09-24', 'Đã xuất đủ'),
    ('DH2609240004', 'Hợp tác xã Chăn nuôi Gà thịt Tam Đảo', '0923456789', 'Tam Đảo, Vĩnh Phúc', '2026-09-24 08:00:00', '2026-09-26', 'Đang xuất kho'),
    ('DH2610187001', 'Trang trại Gia cầm Minh Dư', '0967890123', 'Tuy Phước, Bình Định', '2026-10-18 08:00:00', '2026-10-20', 'Đã xuất đủ'),
    ('DH2610207002', 'Trang trại Heo giống CP Bình Dương', '0912345678', 'Thủ Dầu Một, Bình Dương', '2026-10-20 08:00:00', '2026-10-22', 'Đã xuất đủ'),
    ('DH2610227003', 'Hợp tác xã Chăn nuôi Gà thịt Tam Đảo', '0923456789', 'Tam Đảo, Vĩnh Phúc', '2026-10-22 08:00:00', '2026-10-24', 'Đã xuất đủ'),
    ('DH2610247004', 'Công ty TNHH Thủy sản Bến Tre', '0934567890', 'Châu Thành, Bến Tre', '2026-10-24 08:00:00', '2026-10-26', 'Đang xuất kho'),
    ('DH2611188001', 'Trang trại Heo giống CP Bình Dương', '0912345678', 'Thủ Dầu Một, Bình Dương', '2026-11-18 08:00:00', '2026-11-20', 'Đã xuất đủ'),
    ('DH2611208002', 'Hợp tác xã Chăn nuôi Gà thịt Tam Đảo', '0923456789', 'Tam Đảo, Vĩnh Phúc', '2026-11-20 08:00:00', '2026-11-22', 'Đã xuất đủ'),
    ('DH2611228003', 'Công ty TNHH Thủy sản Bến Tre', '0934567890', 'Châu Thành, Bến Tre', '2026-11-22 08:00:00', '2026-11-24', 'Đã xuất đủ'),
    ('DH2611248004', 'Trang trại Bò sữa Mộc Châu Farm', '0945678901', 'Mộc Châu, Sơn La', '2026-11-24 08:00:00', '2026-11-26', 'Đang xuất kho');

-- [24/38] ChiTietDonHang | 43 dong
INSERT INTO `ChiTietDonHang` (`maDonHang`, `maHangHoa`, `soLuongDat`, `soLuongDaXuat`, `donViTinh`) VALUES
  ('DH2611060001', 'HH01000001', 250, 250, 'kg'),
  ('DH2611070001', 'HH01000001', 500, 500, 'kg'),
  ('DH2611070002', 'HH02000001', 40, 10, 'bao'),
  ('DH2611070003', 'HH02000002', 20, 0, 'bao'),
  ('DH2611070004', 'HH02000001', 10, 0, 'bao'),
  ('DH2611070005', 'HH04000002', 50, 50, 'thùng'),
  ('DH2611080001', 'HH01000001', 400, 0, 'kg'),
  ('DH2611080002', 'HH02000001', 30, 30, 'bao'),
  ('DH2611080003', 'HH01000003', 20, 0, 'bao'),
  ('DH2611080004', 'HH04000001', 30, 0, 'bao'),
  ('DH2611090001', 'HH01000001', 50, 0, 'kg'),
  ('DH2611090001', 'HH05000001', 5, 0, 'bao'),
  ('DH2611090002', 'HH04000002', 5, 0, 'thùng'),
    ('DH2607180001', 'HH02000001', 50, 50, 'bao'),
    ('DH2607180001', 'HH01000001', 200, 200, 'kg'),
    ('DH2607200002', 'HH02000001', 50, 50, 'bao'),
    ('DH2607200002', 'HH01000001', 200, 200, 'kg'),
    ('DH2607220003', 'HH02000001', 50, 50, 'bao'),
    ('DH2607240004', 'HH02000001', 50, 0, 'bao'),
    ('DH2608180001', 'HH02000002', 50, 50, 'bao'),
    ('DH2608180001', 'HH01000001', 200, 200, 'kg'),
    ('DH2608200002', 'HH02000002', 50, 50, 'bao'),
    ('DH2608200002', 'HH01000001', 200, 200, 'kg'),
    ('DH2608220003', 'HH02000002', 50, 50, 'bao'),
    ('DH2608240004', 'HH02000002', 50, 0, 'bao'),
    ('DH2609180001', 'HH02000003', 50, 50, 'bao'),
    ('DH2609180001', 'HH01000001', 200, 200, 'kg'),
    ('DH2609200002', 'HH02000003', 50, 50, 'bao'),
    ('DH2609200002', 'HH01000001', 200, 200, 'kg'),
    ('DH2609220003', 'HH02000003', 50, 50, 'bao'),
    ('DH2609240004', 'HH02000003', 50, 0, 'bao'),
    ('DH2610187001', 'HH02000004', 50, 50, 'bao'),
    ('DH2610187001', 'HH01000001', 200, 200, 'kg'),
    ('DH2610207002', 'HH02000004', 50, 50, 'bao'),
    ('DH2610207002', 'HH01000001', 200, 200, 'kg'),
    ('DH2610227003', 'HH02000004', 50, 50, 'bao'),
    ('DH2610247004', 'HH02000004', 50, 0, 'bao'),
    ('DH2611188001', 'HH02000005', 50, 50, 'bao'),
    ('DH2611188001', 'HH01000001', 200, 200, 'kg'),
    ('DH2611208002', 'HH02000005', 50, 50, 'bao'),
    ('DH2611208002', 'HH01000001', 200, 200, 'kg'),
    ('DH2611228003', 'HH02000005', 50, 50, 'bao'),
    ('DH2611248004', 'HH02000005', 50, 0, 'bao');

-- [25/38] KeHoachSanXuat | 18 dong
INSERT INTO `KeHoachSanXuat` (`maKeHoach`, `maXuong`, `ngayBatDau`, `ngayKetThuc`, `trangThai`, `ghiChu`) VALUES
  ('KHSX2611070001', 'XSX000001', '2026-10-24', '2026-11-12', 'Đang sản xuất', 'Đang cấp nguyên liệu; thực tế có thể vượt kế hoạch'),
  ('KHSX2611070002', 'XSX000002', '2026-10-24', '2026-10-24', 'Đã hoàn thành', 'Kế hoạch một ngày, ngày kết thúc bằng ngày bắt đầu'),
  ('KHSX2611080001', 'XSX000001', '2026-10-25', '2026-11-13', 'Chờ cấp nguyên liệu', 'Chờ cấp nguyên liệu'),
  ('KHSX2611080002', 'XSX000003', '2026-10-25', '2026-11-12', 'Đã hủy', 'Kế hoạch hủy, không phát sinh xuất kho'),
  ('KHSX2611090001', 'XSX000001', '2026-10-26', '2026-10-27', 'Đã hoàn thành', 'Kế hoạch lịch sử đã kết thúc'),
  ('KHSX2611100001', 'XSX000003', '2026-10-27', '2026-11-15', 'Đã hủy', 'Kế hoạch bị từ chối do trùng lịch bảo dưỡng định kỳ máy ép viên'),
    ('KHSX2611110001', 'XSX000001', '2026-10-27', '2026-11-15', 'Đang sản xuất', 'Kế hoạch sản xuất thức ăn heo con đang triển khai cấp nguyên liệu'),
    ('KHSX2611120001', 'XSX000002', '2026-10-28', '2026-11-18', 'Chờ cấp nguyên liệu', 'Kế hoạch sản xuất cám thủy sản chờ duyệt hạn ngạch nguyên liệu'),
    ('KHSX2607100001', 'XSX000002', '2026-07-10', '2026-07-25', 'Đã hoàn thành', 'Kế hoạch sản xuất đợt 1 tháng 2026-07'),
    ('KHSX2607200002', 'XSX000002', '2026-07-20', '2026-07-28', 'Đang sản xuất', 'Kế hoạch sản xuất đợt 2 tháng 2026-07'),
    ('KHSX2608100001', 'XSX000003', '2026-08-10', '2026-08-25', 'Đã hoàn thành', 'Kế hoạch sản xuất đợt 1 tháng 2026-08'),
    ('KHSX2608200002', 'XSX000002', '2026-08-20', '2026-08-28', 'Đang sản xuất', 'Kế hoạch sản xuất đợt 2 tháng 2026-08'),
    ('KHSX2609100001', 'XSX000001', '2026-09-10', '2026-09-25', 'Đã hoàn thành', 'Kế hoạch sản xuất đợt 1 tháng 2026-09'),
    ('KHSX2609200002', 'XSX000002', '2026-09-20', '2026-09-28', 'Đang sản xuất', 'Kế hoạch sản xuất đợt 2 tháng 2026-09'),
    ('KHSX2610107001', 'XSX000002', '2026-10-10', '2026-10-25', 'Đã hoàn thành', 'Kế hoạch sản xuất đợt 1 tháng 2026-10'),
    ('KHSX2610207002', 'XSX000002', '2026-10-20', '2026-10-28', 'Đang sản xuất', 'Kế hoạch sản xuất đợt 2 tháng 2026-10'),
    ('KHSX2611108001', 'XSX000003', '2026-11-10', '2026-11-25', 'Đã hoàn thành', 'Kế hoạch sản xuất đợt 1 tháng 2026-11'),
    ('KHSX2611208002', 'XSX000002', '2026-11-20', '2026-11-28', 'Đang sản xuất', 'Kế hoạch sản xuất đợt 2 tháng 2026-11');

-- [26/38] ChiTietKeHoachSanXuat | 41 dong
INSERT INTO `ChiTietKeHoachSanXuat` (`maKeHoach`, `maHangHoa`, `loaiDong`, `soLuongKeHoach`, `soLuongThucTe`, `donViTinh`) VALUES
  ('KHSX2611070001', 'HH01000001', 'Nguyên liệu cần cấp', 250, 300, 'kg'),
  ('KHSX2611070001', 'HH02000001', 'Thành phẩm dự kiến', 20, 0, 'bao'),
  ('KHSX2611070002', 'HH05000001', 'Nguyên liệu cần cấp', 2, 2, 'bao'),
  ('KHSX2611070002', 'HH03000001', 'Thành phẩm dự kiến', 80, 82, 'kg'),
  ('KHSX2611080001', 'HH01000003', 'Nguyên liệu cần cấp', 20, 0, 'bao'),
  ('KHSX2611080001', 'HH05000002', 'Nguyên liệu cần cấp', 3, 0, 'thùng'),
  ('KHSX2611080002', 'HH01000002', 'Nguyên liệu cần cấp', 15, 0, 'bao'),
  ('KHSX2611090001', 'HH01000004', 'Nguyên liệu cần cấp', 10, 10, 'bao'),
  ('KHSX2611090001', 'HH02000002', 'Thành phẩm dự kiến', 10, 10, 'bao'),
  ('KHSX2611100001', 'HH01000001', 'Nguyên liệu cần cấp', 500, 0, 'kg'),
  ('KHSX2611100001', 'HH02000001', 'Thành phẩm dự kiến', 30, 0, 'bao'),
    ('KHSX2611110001', 'HH01000001', 'Nguyên liệu cần cấp', 500, 200, 'kg'),
    ('KHSX2611110001', 'HH01000002', 'Nguyên liệu cần cấp', 200, 100, 'kg'),
    ('KHSX2611110001', 'HH02000001', 'Thành phẩm dự kiến', 25, 0, 'bao'),
    ('KHSX2611120001', 'HH01000003', 'Nguyên liệu cần cấp', 300, 0, 'kg'),
    ('KHSX2611120001', 'HH03000001', 'Thành phẩm dự kiến', 100, 0, 'kg'),
    ('KHSX2607100001', 'HH01000001', 'Nguyên liệu cần cấp', 1000, 1000, 'kg'),
    ('KHSX2607100001', 'HH01000002', 'Nguyên liệu cần cấp', 500, 500, 'kg'),
    ('KHSX2607100001', 'HH02000001', 'Thành phẩm dự kiến', 60, 60, 'bao'),
    ('KHSX2607200002', 'HH01000003', 'Nguyên liệu cần cấp', 800, 400, 'kg'),
    ('KHSX2607200002', 'HH02000003', 'Thành phẩm dự kiến', 40, 0, 'bao'),
    ('KHSX2608100001', 'HH01000001', 'Nguyên liệu cần cấp', 1000, 1000, 'kg'),
    ('KHSX2608100001', 'HH01000002', 'Nguyên liệu cần cấp', 500, 500, 'kg'),
    ('KHSX2608100001', 'HH02000002', 'Thành phẩm dự kiến', 60, 60, 'bao'),
    ('KHSX2608200002', 'HH01000003', 'Nguyên liệu cần cấp', 800, 400, 'kg'),
    ('KHSX2608200002', 'HH02000003', 'Thành phẩm dự kiến', 40, 0, 'bao'),
    ('KHSX2609100001', 'HH01000001', 'Nguyên liệu cần cấp', 1000, 1000, 'kg'),
    ('KHSX2609100001', 'HH01000002', 'Nguyên liệu cần cấp', 500, 500, 'kg'),
    ('KHSX2609100001', 'HH02000003', 'Thành phẩm dự kiến', 60, 60, 'bao'),
    ('KHSX2609200002', 'HH01000003', 'Nguyên liệu cần cấp', 800, 400, 'kg'),
    ('KHSX2609200002', 'HH02000003', 'Thành phẩm dự kiến', 40, 0, 'bao'),
    ('KHSX2610107001', 'HH01000001', 'Nguyên liệu cần cấp', 1000, 1000, 'kg'),
    ('KHSX2610107001', 'HH01000002', 'Nguyên liệu cần cấp', 500, 500, 'kg'),
    ('KHSX2610107001', 'HH02000004', 'Thành phẩm dự kiến', 60, 60, 'bao'),
    ('KHSX2610207002', 'HH01000003', 'Nguyên liệu cần cấp', 800, 400, 'kg'),
    ('KHSX2610207002', 'HH02000003', 'Thành phẩm dự kiến', 40, 0, 'bao'),
    ('KHSX2611108001', 'HH01000001', 'Nguyên liệu cần cấp', 1000, 1000, 'kg'),
    ('KHSX2611108001', 'HH01000002', 'Nguyên liệu cần cấp', 500, 500, 'kg'),
    ('KHSX2611108001', 'HH02000005', 'Thành phẩm dự kiến', 60, 60, 'bao'),
    ('KHSX2611208002', 'HH01000003', 'Nguyên liệu cần cấp', 800, 400, 'kg'),
    ('KHSX2611208002', 'HH02000003', 'Thành phẩm dự kiến', 40, 0, 'bao');

-- [27/38] PhieuYeuCauXuatKho | 48 dong
INSERT INTO `PhieuYeuCauXuatKho` (`maYeuCauXuat`, `loaiYeuCauXuat`, `maDonHang`, `maKeHoach`, `maNhanVienLap`, `maNhanVienDuyet`, `ngayYeuCau`, `ngayDuyet`, `trangThai`, `lyDoXuat`, `lyDoTuChoi`) VALUES
  ('YCXK2611060001', 'Xuất bán', 'DH2611060001', NULL, 'NV000007', 'NV000003', '2026-10-23 08:00:00', '2026-10-23 09:00:00', 'Đã xuất kho', 'Luồng kiểm thử allConsumed', NULL),
  ('YCXK2611070001', 'Xuất bán', 'DH2611070001', NULL, 'NV000007', 'NV000003', '2026-10-24 08:00:00', '2026-10-24 09:00:00', 'Đã xuất kho', 'Luồng kiểm thử fefo', NULL),
  ('YCXK2611070002', 'Xuất bán', 'DH2611070002', NULL, 'NV000007', 'NV000003', '2026-10-24 08:00:00', '2026-10-24 09:00:00', 'Đã xuất kho', 'Luồng kiểm thử partialSale', NULL),
  ('YCXK2611080001', 'Xuất bán', 'DH2611070002', NULL, 'NV000007', 'NV000003', '2026-10-25 08:00:00', '2026-10-25 09:00:00', 'Đang xuất', 'Luồng kiểm thử loading', NULL),
  ('YCXK2611080002', 'Xuất bán', 'DH2611070003', NULL, 'NV000007', 'NV000003', '2026-10-25 08:00:00', '2026-10-25 09:00:00', 'Đang xuất', 'Luồng kiểm thử reservedChicken', NULL),
  ('YCXK2611080003', 'Xuất bán', 'DH2611080003', NULL, 'NV000007', NULL, '2026-10-25 08:00:00', NULL, 'Chờ duyệt', 'Luồng kiểm thử waitingApproval', NULL),
  ('YCXK2611080004', 'Xuất bán', 'DH2611080004', NULL, 'NV000007', 'NV000003', '2026-10-25 08:00:00', '2026-10-25 09:00:00', 'Đã từ chối', 'Xuất bán theo đơn hàng', 'Hàng chờ bổ sung hồ sơ khách'),
  ('YCXK2611080005', 'Xuất bán', 'DH2611070004', NULL, 'NV000007', NULL, '2026-10-25 08:00:00', NULL, 'Đã hủy', 'Luồng kiểm thử canceledOut', NULL),
  ('YCXK2611080006', 'Xuất bán', 'DH2611080001', NULL, 'NV000007', 'NV000003', '2026-10-25 08:00:00', '2026-10-25 09:00:00', 'Đang xuất', 'Luồng kiểm thử reservedRaw', NULL),
  ('YCXK2611080007', 'Xuất sản xuất', NULL, 'KHSX2611070001', 'NV000007', 'NV000003', '2026-10-25 08:00:00', '2026-10-25 09:00:00', 'Đã xuất kho', 'Luồng kiểm thử productionOut', NULL),
  ('YCXK2611080008', 'Xuất sản xuất', NULL, 'KHSX2611080001', 'NV000007', 'NV000003', '2026-10-25 08:00:00', '2026-10-25 09:00:00', 'Đã xuất kho', 'Luồng kiểm thử productionApproved', NULL),
  ('YCXK2611090001', 'Xuất trả NCC', NULL, NULL, 'NV000007', 'NV000003', '2026-10-26 08:00:00', '2026-10-26 09:00:00', 'Đã xuất kho', 'Trả 10 bao khô đậu có sai quy cách', NULL),
  ('YCXK2611090002', 'Xuất trả NCC', NULL, NULL, 'NV000007', NULL, '2026-10-26 08:00:00', NULL, 'Chờ duyệt', 'Đề xuất trả nhà cung cấp, chờ ký', NULL),
  ('YCXK2611090003', 'Xuất hủy', NULL, NULL, 'NV000007', 'NV000003', '2026-10-26 08:00:00', '2026-10-26 09:00:00', 'Đã xuất kho', 'Tiêu hủy bán thành phẩm không thể phục hồi', NULL),
  ('YCXK2611090004', 'Xuất hủy', NULL, NULL, 'NV000007', 'NV000003', '2026-10-26 08:00:00', '2026-10-26 09:00:00', 'Đã từ chối', 'Tiêu hủy bán thành phẩm không đạt chất lượng', 'Hồ sơ tiêu hủy chưa được phê duyệt'),
  ('YCXK2611080009', 'Xuất bán', 'DH2611070005', NULL, 'NV000007', 'NV000003', '2026-10-25 08:00:00', '2026-10-25 09:00:00', 'Đã xuất kho', 'Luồng kiểm thử cartonSale', NULL),
  ('YCXK2611090005', 'Xuất bán', 'DH2611080002', NULL, 'NV000007', 'NV000003', '2026-10-26 08:00:00', '2026-10-26 09:00:00', 'Đã xuất kho', 'Luồng kiểm thử pigSale', NULL),
  ('YCXK2611090006', 'Xuất bán', 'DH2611090001', NULL, 'NV000007', 'NV000003', '2026-10-26 08:00:00', '2026-10-26 09:00:00', 'Đã xuất kho', 'Luồng kiểm thử extraApproved', NULL),
    ('YCXK2611100001', 'Xuất bán', 'DH2611080001', NULL, 'NV000007', 'NV000003', '2026-10-27 08:00:00', '2026-10-27 08:30:00', 'Đã xuất kho', 'Xuất bán nhiều mặt hàng theo đơn hàng', NULL),
    ('YCXK2611100002', 'Xuất sản xuất', NULL, 'KHSX2611110001', 'NV000007', 'NV000003', '2026-10-27 10:00:00', '2026-10-27 10:15:00', 'Đã xuất kho', 'Cấp ngô hạt đợt 1 cho xưởng ép viên KHSX2611110001', NULL),
    ('YCXK2611100003', 'Xuất trả NCC', NULL, NULL, 'NV000007', 'NV000003', '2026-10-27 14:00:00', '2026-10-27 14:30:00', 'Đã xuất kho', 'Xuất trả nhà cung cấp hàng lỗi bao bì theo biên bản trả hàng', NULL),
    ('YCXK2611100004', 'Xuất sản xuất', NULL, 'KHSX2611120001', 'NV000007', NULL, '2026-10-27 16:00:00', NULL, 'Chờ duyệt', 'Đề nghị cấp nguyên liệu đợt đầu cho KHSX2611120001', NULL),
    ('YCXK2607180001', 'Xuất bán', 'DH2607180001', NULL, 'NV000007', 'NV000003', '2026-07-18 09:00:00', '2026-07-18 10:00:00', 'Đã xuất kho', 'Xuất bán thành phẩm theo đơn hàng', NULL),
    ('YCXK2607200002', 'Xuất bán', 'DH2607200002', NULL, 'NV000007', 'NV000003', '2026-07-20 09:00:00', '2026-07-20 10:00:00', 'Đã xuất kho', 'Xuất bán đợt 2', NULL),
    ('YCXK2607210003', 'Xuất sản xuất', NULL, 'KHSX2607100001', 'NV000006', 'NV000003', '2026-07-21 08:30:00', '2026-07-21 09:30:00', 'Đã xuất kho', 'Cấp phát nguyên liệu cho xưởng sản xuất', NULL),
    ('YCXK2607220004', 'Xuất trả NCC', NULL, NULL, 'NV000006', 'NV000003', '2026-07-22 14:00:00', '2026-07-22 15:00:00', 'Đã xuất kho', 'Xuất trả nguyên liệu ẩm mốc cho NCC', NULL),
    ('YCXK2607230005', 'Xuất bán', 'DH2607240004', NULL, 'NV000007', NULL, '2026-07-23 16:00:00', NULL, 'Chờ duyệt', 'Chờ phê duyệt xuất bán', NULL),
    ('YCXK2608180001', 'Xuất bán', 'DH2608180001', NULL, 'NV000007', 'NV000003', '2026-08-18 09:00:00', '2026-08-18 10:00:00', 'Đã xuất kho', 'Xuất bán thành phẩm theo đơn hàng', NULL),
    ('YCXK2608200002', 'Xuất bán', 'DH2608200002', NULL, 'NV000007', 'NV000003', '2026-08-20 09:00:00', '2026-08-20 10:00:00', 'Đã xuất kho', 'Xuất bán đợt 2', NULL),
    ('YCXK2608210003', 'Xuất sản xuất', NULL, 'KHSX2608100001', 'NV000006', 'NV000003', '2026-08-21 08:30:00', '2026-08-21 09:30:00', 'Đã xuất kho', 'Cấp phát nguyên liệu cho xưởng sản xuất', NULL),
    ('YCXK2608220004', 'Xuất trả NCC', NULL, NULL, 'NV000006', 'NV000003', '2026-08-22 14:00:00', '2026-08-22 15:00:00', 'Đã xuất kho', 'Xuất trả nguyên liệu ẩm mốc cho NCC', NULL),
    ('YCXK2608230005', 'Xuất bán', 'DH2608240004', NULL, 'NV000007', NULL, '2026-08-23 16:00:00', NULL, 'Chờ duyệt', 'Chờ phê duyệt xuất bán', NULL),
    ('YCXK2609180001', 'Xuất bán', 'DH2609180001', NULL, 'NV000007', 'NV000003', '2026-09-18 09:00:00', '2026-09-18 10:00:00', 'Đã xuất kho', 'Xuất bán thành phẩm theo đơn hàng', NULL),
    ('YCXK2609200002', 'Xuất bán', 'DH2609200002', NULL, 'NV000007', 'NV000003', '2026-09-20 09:00:00', '2026-09-20 10:00:00', 'Đã xuất kho', 'Xuất bán đợt 2', NULL),
    ('YCXK2609210003', 'Xuất sản xuất', NULL, 'KHSX2609100001', 'NV000006', 'NV000003', '2026-09-21 08:30:00', '2026-09-21 09:30:00', 'Đã xuất kho', 'Cấp phát nguyên liệu cho xưởng sản xuất', NULL),
    ('YCXK2609220004', 'Xuất trả NCC', NULL, NULL, 'NV000006', 'NV000003', '2026-09-22 14:00:00', '2026-09-22 15:00:00', 'Đã xuất kho', 'Xuất trả nguyên liệu ẩm mốc cho NCC', NULL),
    ('YCXK2609230005', 'Xuất bán', 'DH2609240004', NULL, 'NV000007', NULL, '2026-09-23 16:00:00', NULL, 'Chờ duyệt', 'Chờ phê duyệt xuất bán', NULL),
    ('YCXK2610187001', 'Xuất bán', 'DH2610187001', NULL, 'NV000007', 'NV000003', '2026-10-18 09:00:00', '2026-10-18 10:00:00', 'Đã xuất kho', 'Xuất bán thành phẩm theo đơn hàng', NULL),
    ('YCXK2610207002', 'Xuất bán', 'DH2610207002', NULL, 'NV000007', 'NV000003', '2026-10-20 09:00:00', '2026-10-20 10:00:00', 'Đã xuất kho', 'Xuất bán đợt 2', NULL),
    ('YCXK2610217003', 'Xuất sản xuất', NULL, 'KHSX2610107001', 'NV000006', 'NV000003', '2026-10-21 08:30:00', '2026-10-21 09:30:00', 'Đã xuất kho', 'Cấp phát nguyên liệu cho xưởng sản xuất', NULL),
    ('YCXK2610227004', 'Xuất trả NCC', NULL, NULL, 'NV000006', 'NV000003', '2026-10-22 14:00:00', '2026-10-22 15:00:00', 'Đã xuất kho', 'Xuất trả nguyên liệu ẩm mốc cho NCC', NULL),
    ('YCXK2610237005', 'Xuất bán', 'DH2610247004', NULL, 'NV000007', NULL, '2026-10-23 16:00:00', NULL, 'Chờ duyệt', 'Chờ phê duyệt xuất bán', NULL),
    ('YCXK2611188001', 'Xuất bán', 'DH2611188001', NULL, 'NV000007', 'NV000003', '2026-11-18 09:00:00', '2026-11-18 10:00:00', 'Đã xuất kho', 'Xuất bán thành phẩm theo đơn hàng', NULL),
    ('YCXK2611208002', 'Xuất bán', 'DH2611208002', NULL, 'NV000007', 'NV000003', '2026-11-20 09:00:00', '2026-11-20 10:00:00', 'Đã xuất kho', 'Xuất bán đợt 2', NULL),
    ('YCXK2611218003', 'Xuất sản xuất', NULL, 'KHSX2611108001', 'NV000006', 'NV000003', '2026-11-21 08:30:00', '2026-11-21 09:30:00', 'Đã xuất kho', 'Cấp phát nguyên liệu cho xưởng sản xuất', NULL),
    ('YCXK2611228004', 'Xuất trả NCC', NULL, NULL, 'NV000006', 'NV000003', '2026-11-22 14:00:00', '2026-11-22 15:00:00', 'Đã xuất kho', 'Xuất trả nguyên liệu ẩm mốc cho NCC', NULL),
    ('YCXK2611238005', 'Xuất bán', 'DH2611248004', NULL, 'NV000007', NULL, '2026-11-23 16:00:00', NULL, 'Chờ duyệt', 'Chờ phê duyệt xuất bán', NULL),
  ('YCXK2611169901', 'Xuất hủy', NULL, NULL, 'NV000022', 'NV000003', '2026-11-16 08:30:00', '2026-11-16 09:00:00', 'Đã duyệt', 'Yêu cầu minh họa xuất hủy hàng lỗi', NULL);

-- [28/38] ChiTietYeuCauXuatKho | 60 dong
INSERT INTO `ChiTietYeuCauXuatKho` (`maYeuCauXuat`, `maHangHoa`, `soLuongYeuCau`, `soLuongDaGiu`, `soLuongThucXuat`, `donViTinh`) VALUES
  ('YCXK2611060001', 'HH01000001', 250, 0, 250, 'kg'),
  ('YCXK2611070001', 'HH01000001', 500, 0, 500, 'kg'),
  ('YCXK2611070002', 'HH02000001', 10, 0, 10, 'bao'),
  ('YCXK2611080001', 'HH02000001', 20, 10, 0, 'bao'),
  ('YCXK2611080002', 'HH02000002', 20, 20, 0, 'bao'),
  ('YCXK2611080003', 'HH01000003', 20, 0, 0, 'bao'),
  ('YCXK2611080004', 'HH04000001', 30, 0, 0, 'bao'),
  ('YCXK2611080005', 'HH02000001', 10, 0, 0, 'bao'),
  ('YCXK2611080006', 'HH01000001', 400, 400, 0, 'kg'),
  ('YCXK2611080007', 'HH01000001', 300, 0, 300, 'kg'),
  ('YCXK2611080008', 'HH01000003', 10, 0, 0, 'bao'),
  ('YCXK2611090001', 'HH01000002', 10, 0, 10, 'bao'),
  ('YCXK2611090002', 'HH01000004', 3, 0, 0, 'bao'),
  ('YCXK2611090003', 'HH03000001', 50, 0, 50, 'kg'),
  ('YCXK2611090004', 'HH01000004', 10, 0, 0, 'bao'),
  ('YCXK2611080009', 'HH04000002', 50, 0, 50, 'thùng'),
  ('YCXK2611090005', 'HH02000001', 30, 0, 30, 'bao'),
  ('YCXK2611090006', 'HH01000001', 50, 0, 0, 'kg'),
  ('YCXK2611090006', 'HH05000001', 5, 0, 0, 'bao'),
    ('YCXK2611100001', 'HH01000001', 100, 0, 100, 'kg'),
    ('YCXK2611100001', 'HH01000002', 50, 0, 50, 'kg'),
    ('YCXK2611100002', 'HH01000001', 200, 0, 200, 'kg'),
    ('YCXK2611100003', 'HH01000004', 50, 0, 50, 'kg'),
    ('YCXK2611100004', 'HH01000003', 100, 0, 0, 'kg'),
    ('YCXK2611100004', 'HH05000001', 2, 0, 0, 'bao'),
    ('YCXK2607180001', 'HH02000001', 50, 0, 50, 'bao'),
    ('YCXK2607180001', 'HH01000001', 200, 0, 200, 'kg'),
    ('YCXK2607200002', 'HH02000001', 50, 0, 50, 'bao'),
    ('YCXK2607210003', 'HH01000001', 1000, 0, 1000, 'kg'),
    ('YCXK2607220004', 'HH01000002', 50, 0, 50, 'kg'),
    ('YCXK2607230005', 'HH02000001', 30, 0, 0, 'bao'),
    ('YCXK2607230005', 'HH01000001', 100, 0, 0, 'kg'),
    ('YCXK2608180001', 'HH02000002', 50, 0, 50, 'bao'),
    ('YCXK2608180001', 'HH01000001', 200, 0, 200, 'kg'),
    ('YCXK2608200002', 'HH02000002', 50, 0, 50, 'bao'),
    ('YCXK2608210003', 'HH01000001', 1000, 0, 1000, 'kg'),
    ('YCXK2608220004', 'HH01000002', 50, 0, 50, 'kg'),
    ('YCXK2608230005', 'HH02000002', 30, 0, 0, 'bao'),
    ('YCXK2608230005', 'HH01000001', 100, 0, 0, 'kg'),
    ('YCXK2609180001', 'HH02000003', 50, 0, 50, 'bao'),
    ('YCXK2609180001', 'HH01000001', 200, 0, 200, 'kg'),
    ('YCXK2609200002', 'HH02000003', 50, 0, 50, 'bao'),
    ('YCXK2609210003', 'HH01000001', 1000, 0, 1000, 'kg'),
    ('YCXK2609220004', 'HH01000002', 50, 0, 50, 'kg'),
    ('YCXK2609230005', 'HH02000003', 30, 0, 0, 'bao'),
    ('YCXK2609230005', 'HH01000001', 100, 0, 0, 'kg'),
    ('YCXK2610187001', 'HH02000004', 50, 0, 50, 'bao'),
    ('YCXK2610187001', 'HH01000001', 200, 0, 200, 'kg'),
    ('YCXK2610207002', 'HH02000004', 50, 0, 50, 'bao'),
    ('YCXK2610217003', 'HH01000001', 1000, 0, 1000, 'kg'),
    ('YCXK2610227004', 'HH01000002', 50, 0, 50, 'kg'),
    ('YCXK2610237005', 'HH02000004', 30, 0, 0, 'bao'),
    ('YCXK2610237005', 'HH01000001', 100, 0, 0, 'kg'),
    ('YCXK2611188001', 'HH02000005', 50, 0, 50, 'bao'),
    ('YCXK2611188001', 'HH01000001', 200, 0, 200, 'kg'),
    ('YCXK2611208002', 'HH02000005', 50, 0, 50, 'bao'),
    ('YCXK2611218003', 'HH01000001', 1000, 0, 1000, 'kg'),
    ('YCXK2611228004', 'HH01000002', 50, 0, 50, 'kg'),
    ('YCXK2611238005', 'HH02000005', 30, 0, 0, 'bao'),
    ('YCXK2611238005', 'HH01000001', 100, 0, 0, 'kg');

-- [29/38] DeXuatLoHang | 46 dong
-- DaGiuCho/DaXuat/DaGiaiPhong, đơn vị kg; giữ chỗ đúng số dư
INSERT INTO `DeXuatLoHang` (`maDeXuat`, `maYeuCauXuat`, `maLoHang`, `maViTri`, `soLuongDeXuat`, `soLuongThucLay`, `trangThai`, `ngayDeXuat`) VALUES
  ('DXLH261106000001', 'YCXK2611060001', 'LO2611030004', 'VT010201010003', 250, 250, 'Đã xuất', '2026-10-23 10:00:00'),
  ('DXLH261107000002', 'YCXK2611070001', 'LO2611030003', 'VT010201010003', 500, 500, 'Đã xuất', '2026-10-24 10:00:00'),
  ('DXLH261107000003', 'YCXK2611070002', 'LO2611050002', 'VT010101010019', 200, 200, 'Đã xuất', '2026-10-24 10:00:00'),
  ('DXLH261108000004', 'YCXK2611080009', 'LO2611030002', 'VT010102010062', 32.5, 32.5, 'Đã xuất', '2026-10-25 10:00:00'),
  ('DXLH261108000005', 'YCXK2611080007', 'LO2611010002', 'VT010201010003', 300, 300, 'Đã xuất', '2026-10-25 10:00:00'),
  ('DXLH261109000006', 'YCXK2611090001', 'LO2611010003', 'VT010202010004', 500, 500, 'Đã xuất', '2026-10-26 10:00:00'),
  ('DXLH261109000007', 'YCXK2611090003', 'LO2611050005', 'VT010101010079', 50, 50, 'Đã xuất', '2026-10-26 10:00:00'),
  ('DXLH261109000008', 'YCXK2611090005', 'LO2611050002', 'VT010101010019', 600, 600, 'Đã xuất', '2026-10-26 10:00:00'),
  ('DXLH261109000009', 'YCXK2611080001', 'LO2611050002', 'VT010101010019', 200, 0, 'Đã giữ chỗ', '2026-10-26 10:00:00'),
  ('DXLH261108000010', 'YCXK2611080002', 'LO2611050003', 'VT010102010020', 500, NULL, 'Đã giữ chỗ', '2026-10-25 10:00:00'),
  ('DXLH261108000011', 'YCXK2611080006', 'LO2611010002', 'VT010201010003', 400, NULL, 'Đã giữ chỗ', '2026-10-25 10:00:00'),
  ('DXLH261108000012', 'YCXK2611080005', 'LO2611050002', 'VT010101010019', 200, 0, 'Đã giải phóng', '2026-10-25 10:00:00'),
    ('DXLH261110000001', 'YCXK2611100001', 'LO2611010001', 'VT010101010001', 100, 100, 'Đã xuất', '2026-10-27 08:45:00'),
    ('DXLH261110000002', 'YCXK2611100001', 'LO2611010003', 'VT010202010004', 50, 50, 'Đã xuất', '2026-10-27 08:45:00'),
    ('DXLH261110000003', 'YCXK2611100002', 'LO2611010001', 'VT010102010002', 200, 200, 'Đã xuất', '2026-10-27 10:20:00'),
    ('DXLH261110000004', 'YCXK2611100003', 'LO2611020002', 'VT010202010004', 50, 50, 'Đã xuất', '2026-10-27 14:40:00'),
    ('DXLH260718000001', 'YCXK2607180001', 'LO2607160090', 'VT010101010019', 50, 50, 'Đã xuất', '2026-07-18 10:15:00'),
    ('DXLH260718000002', 'YCXK2607180001', 'LO2607040001', 'VT010101010001', 200, 200, 'Đã xuất', '2026-07-18 10:15:00'),
    ('DXLH260720000003', 'YCXK2607200002', 'LO2607160090', 'VT010101010019', 50, 50, 'Đã xuất', '2026-07-20 10:15:00'),
    ('DXLH260721000004', 'YCXK2607210003', 'LO2607040001', 'VT010101010001', 1000, 1000, 'Đã xuất', '2026-07-21 09:45:00'),
    ('DXLH260722000005', 'YCXK2607220004', 'LO2607040002', 'VT010102010002', 50, 50, 'Đã xuất', '2026-07-22 15:15:00'),
    ('DXLH260723000006', 'YCXK2607230005', 'LO2607160090', 'VT010101010019', 30, 0, 'Đã giải phóng', '2026-07-23 16:15:00'),
    ('DXLH260818000001', 'YCXK2608180001', 'LO2608160090', 'VT010102010020', 50, 50, 'Đã xuất', '2026-08-18 10:15:00'),
    ('DXLH260818000002', 'YCXK2608180001', 'LO2608040001', 'VT010101010001', 200, 200, 'Đã xuất', '2026-08-18 10:15:00'),
    ('DXLH260820000003', 'YCXK2608200002', 'LO2608160090', 'VT010102010020', 50, 50, 'Đã xuất', '2026-08-20 10:15:00'),
    ('DXLH260821000004', 'YCXK2608210003', 'LO2608040001', 'VT010101010001', 1000, 1000, 'Đã xuất', '2026-08-21 09:45:00'),
    ('DXLH260822000005', 'YCXK2608220004', 'LO2608040002', 'VT010102010002', 50, 50, 'Đã xuất', '2026-08-22 15:15:00'),
    ('DXLH260823000006', 'YCXK2608230005', 'LO2608160090', 'VT010102010020', 30, 0, 'Đã giải phóng', '2026-08-23 16:15:00'),
    ('DXLH260918000001', 'YCXK2609180001', 'LO2609160090', 'VT010201010021', 50, 50, 'Đã xuất', '2026-09-18 10:15:00'),
    ('DXLH260918000002', 'YCXK2609180001', 'LO2609040001', 'VT010101010001', 200, 200, 'Đã xuất', '2026-09-18 10:15:00'),
    ('DXLH260920000003', 'YCXK2609200002', 'LO2609160090', 'VT010201010021', 50, 50, 'Đã xuất', '2026-09-20 10:15:00'),
    ('DXLH260921000004', 'YCXK2609210003', 'LO2609040001', 'VT010101010001', 1000, 1000, 'Đã xuất', '2026-09-21 09:45:00'),
    ('DXLH260922000005', 'YCXK2609220004', 'LO2609040002', 'VT010102010002', 50, 50, 'Đã xuất', '2026-09-22 15:15:00'),
    ('DXLH260923000006', 'YCXK2609230005', 'LO2609160090', 'VT010201010021', 30, 0, 'Đã giải phóng', '2026-09-23 16:15:00'),
    ('DXLH261018007001', 'YCXK2610187001', 'LO2610167090', 'VT010202010022', 50, 50, 'Đã xuất', '2026-10-18 10:15:00'),
    ('DXLH261018007002', 'YCXK2610187001', 'LO2610047001', 'VT010101010001', 200, 200, 'Đã xuất', '2026-10-18 10:15:00'),
    ('DXLH261020007003', 'YCXK2610207002', 'LO2610167090', 'VT010202010022', 50, 50, 'Đã xuất', '2026-10-20 10:15:00'),
    ('DXLH261021007004', 'YCXK2610217003', 'LO2610047001', 'VT010101010001', 1000, 1000, 'Đã xuất', '2026-10-21 09:45:00'),
    ('DXLH261022007005', 'YCXK2610227004', 'LO2610047002', 'VT010102010002', 50, 50, 'Đã xuất', '2026-10-22 15:15:00'),
    ('DXLH261023007006', 'YCXK2610237005', 'LO2610167090', 'VT010202010022', 30, 0, 'Đã giải phóng', '2026-10-23 16:15:00'),
    ('DXLH261118008001', 'YCXK2611188001', 'LO2611168090', 'VT010301010023', 50, 50, 'Đã xuất', '2026-11-18 10:15:00'),
    ('DXLH261118008002', 'YCXK2611188001', 'LO2611048001', 'VT010101010001', 200, 200, 'Đã xuất', '2026-11-18 10:15:00'),
    ('DXLH261120008003', 'YCXK2611208002', 'LO2611168090', 'VT010301010023', 50, 50, 'Đã xuất', '2026-11-20 10:15:00'),
    ('DXLH261121008004', 'YCXK2611218003', 'LO2611048001', 'VT010101010001', 1000, 1000, 'Đã xuất', '2026-11-21 09:45:00'),
    ('DXLH261122008005', 'YCXK2611228004', 'LO2611048002', 'VT010102010002', 50, 50, 'Đã xuất', '2026-11-22 15:15:00'),
    ('DXLH261123008006', 'YCXK2611238005', 'LO2611168090', 'VT010301010023', 30, 0, 'Đã giải phóng', '2026-11-23 16:15:00');

-- [30/38] PhieuXuatKho | 34 dong
-- Chỉ DaXuatKho trừ tồn, DangBocHang/Huy có ngayXuatKho NULL
INSERT INTO `PhieuXuatKho` (`maPhieuXuat`, `maYeuCauXuat`, `maKho`, `maNhanVienThuKho`, `ngayXuatKho`, `trangThai`, `ghiChu`) VALUES
  ('PXK2607180005', 'YCXK2607180001', 'K010001', 'NV000010', '2026-07-18 14:00:00', 'Đã xuất kho', 'Xuất bán ngô hạt vàng tại Kho K01'),
  ('PXK2608180005', 'YCXK2608180001', 'K010001', 'NV000010', '2026-08-18 14:00:00', 'Đã xuất kho', 'Xuất bán ngô hạt vàng tại Kho K01'),
  ('PXK2609180005', 'YCXK2609180001', 'K010001', 'NV000010', '2026-09-18 14:00:00', 'Đã xuất kho', 'Xuất bán ngô hạt vàng tại Kho K01'),
  ('PXK2610187005', 'YCXK2610187001', 'K010001', 'NV000010', '2026-10-18 14:00:00', 'Đã xuất kho', 'Xuất bán ngô hạt vàng tại Kho K01'),
  ('PXK2611188005', 'YCXK2611188001', 'K010001', 'NV000010', '2026-11-18 14:00:00', 'Đã xuất kho', 'Xuất bán ngô hạt vàng tại Kho K01'),
  ('PXK2611060001', 'YCXK2611060001', 'K010001', 'NV000010', '2026-10-23 13:00:00', 'Đã xuất kho', 'Lô đã xuất hết 250 kg'),
  ('PXK2611070001', 'YCXK2611070001', 'K010001', 'NV000010', '2026-10-24 13:00:00', 'Đã xuất kho', 'FEFO - chọn lô sắp hết hạn'),
  ('PXK2611070002', 'YCXK2611070002', 'K020001', 'NV000012', '2026-10-24 13:00:00', 'Đã xuất kho', 'Đã giao 10/40 bao, còn yêu cầu bổ sung'),
  ('PXK2611080001', 'YCXK2611080009', 'K040001', 'NV000016', '2026-10-25 13:00:00', 'Đã xuất kho', 'Xuất 50 thùng bằng 32.5 kg'),
  ('PXK2611080002', 'YCXK2611080007', 'K010001', 'NV000010', '2026-10-25 13:00:00', 'Đã xuất kho', 'Cấp nguyên liệu cho kế hoạch sản xuất'),
  ('PXK2611090001', 'YCXK2611090001', 'K010001', 'NV000010', '2026-10-26 13:00:00', 'Đã xuất kho', 'Trả lại NCC 10 bao, có biên bản trả'),
  ('PXK2611090002', 'YCXK2611090003', 'K050001', 'NV000017', '2026-10-26 13:00:00', 'Đã xuất kho', 'Xuất hủy hết lô bán thành phẩm lỗi'),
  ('PXK2611090003', 'YCXK2611090005', 'K020001', 'NV000012', '2026-10-26 13:00:00', 'Đã xuất kho', 'Bán 30 bao thức ăn heo'),
  ('PXK2611090004', 'YCXK2611080001', 'K020001', 'NV000012', NULL, 'Đang bốc hàng', 'Có dòng bốc xếp nhưng chưa trừ tồn'),
  ('PXK2611090005', 'YCXK2611080005', 'K020001', 'NV000012', NULL, 'Đã hủy', 'Hủy trước khi ghi nhận hàng xuất'),
    ('PXK2611100001', 'YCXK2611100001', 'K010001', 'NV000010', '2026-10-27 09:30:00', 'Đã xuất kho', 'Xuất bán 2 mặt hàng ngô và cám'),
    ('PXK2611100002', 'YCXK2611100002', 'K010001', 'NV000010', '2026-10-27 10:45:00', 'Đã xuất kho', 'Xuất cấp nguyên liệu cho KHSX2611110001'),
    ('PXK2611100003', 'YCXK2611100003', 'K010001', 'NV000010', '2026-10-27 15:30:00', 'Đã xuất kho', 'Xuất trả nhà cung cấp theo BBTH'),
    ('PXK2607180001', 'YCXK2607180001', 'K020001', 'NV000012', '2026-07-18 14:00:00', 'Đã xuất kho', 'Xuất kho giao hàng thành phẩm cho khách'),
    ('PXK2607200002', 'YCXK2607200002', 'K020001', 'NV000012', '2026-07-20 15:00:00', 'Đã xuất kho', 'Xuất kho giao hàng đợt 2'),
    ('PXK2607210003', 'YCXK2607210003', 'K010001', 'NV000010', '2026-07-21 11:00:00', 'Đã xuất kho', 'Cấp nguyên liệu sang phân xưởng'),
    ('PXK2607220004', 'YCXK2607220004', 'K010001', 'NV000010', '2026-07-22 16:30:00', 'Đã xuất kho', 'Xuất trả hàng lỗi cho nhà cung cấp'),
    ('PXK2608180001', 'YCXK2608180001', 'K020001', 'NV000012', '2026-08-18 14:00:00', 'Đã xuất kho', 'Xuất kho giao hàng thành phẩm cho khách'),
    ('PXK2608200002', 'YCXK2608200002', 'K020001', 'NV000012', '2026-08-20 15:00:00', 'Đã xuất kho', 'Xuất kho giao hàng đợt 2'),
    ('PXK2608210003', 'YCXK2608210003', 'K010001', 'NV000010', '2026-08-21 11:00:00', 'Đã xuất kho', 'Cấp nguyên liệu sang phân xưởng'),
    ('PXK2608220004', 'YCXK2608220004', 'K010001', 'NV000010', '2026-08-22 16:30:00', 'Đã xuất kho', 'Xuất trả hàng lỗi cho nhà cung cấp'),
    ('PXK2609180001', 'YCXK2609180001', 'K020001', 'NV000012', '2026-09-18 14:00:00', 'Đã xuất kho', 'Xuất kho giao hàng thành phẩm cho khách'),
    ('PXK2609200002', 'YCXK2609200002', 'K020001', 'NV000012', '2026-09-20 15:00:00', 'Đã xuất kho', 'Xuất kho giao hàng đợt 2'),
    ('PXK2609210003', 'YCXK2609210003', 'K010001', 'NV000010', '2026-09-21 11:00:00', 'Đã xuất kho', 'Cấp nguyên liệu sang phân xưởng'),
    ('PXK2609220004', 'YCXK2609220004', 'K010001', 'NV000010', '2026-09-22 16:30:00', 'Đã xuất kho', 'Xuất trả hàng lỗi cho nhà cung cấp'),
    ('PXK2610187001', 'YCXK2610187001', 'K020001', 'NV000012', '2026-10-18 14:00:00', 'Đã xuất kho', 'Xuất kho giao hàng thành phẩm cho khách'),
    ('PXK2610207002', 'YCXK2610207002', 'K020001', 'NV000012', '2026-10-20 15:00:00', 'Đã xuất kho', 'Xuất kho giao hàng đợt 2'),
    ('PXK2610217003', 'YCXK2610217003', 'K010001', 'NV000010', '2026-10-21 11:00:00', 'Đã xuất kho', 'Cấp nguyên liệu sang phân xưởng'),
    ('PXK2610227004', 'YCXK2610227004', 'K010001', 'NV000010', '2026-10-22 16:30:00', 'Đã xuất kho', 'Xuất trả hàng lỗi cho nhà cung cấp'),
    ('PXK2611188001', 'YCXK2611188001', 'K020001', 'NV000012', '2026-11-18 14:00:00', 'Đã xuất kho', 'Xuất kho giao hàng thành phẩm cho khách'),
    ('PXK2611208002', 'YCXK2611208002', 'K020001', 'NV000012', '2026-11-20 15:00:00', 'Đã xuất kho', 'Xuất kho giao hàng đợt 2'),
    ('PXK2611218003', 'YCXK2611218003', 'K010001', 'NV000010', '2026-11-21 11:00:00', 'Đã xuất kho', 'Cấp nguyên liệu sang phân xưởng'),
    ('PXK2611228004', 'YCXK2611228004', 'K010001', 'NV000010', '2026-11-22 16:30:00', 'Đã xuất kho', 'Xuất trả hàng lỗi cho nhà cung cấp'),
  ('PXK2611169901', 'YCXK2611169901', 'K060001', 'NV000023', NULL, 'Đang bốc hàng', 'Phiếu mẫu chưa xuất kho, không giảm tồn kho');

-- [31/38] ChiTietPhieuXuatKho | 38 dong
INSERT INTO `ChiTietPhieuXuatKho` (`maPhieuXuat`, `maLoHang`, `maViTri`, `soLuongXuat`, `donViTinh`, `heSoQuyDoiApDung`) VALUES
  ('PXK2611060001', 'LO2611030004', 'VT010201010003', 250, 'kg', 1),
  ('PXK2611070001', 'LO2611030003', 'VT010201010003', 500, 'kg', 1),
  ('PXK2611070002', 'LO2611050002', 'VT010101010019', 10, 'bao', 20),
  ('PXK2611080001', 'LO2611030002', 'VT010102010062', 50, 'thùng', 0.65),
  ('PXK2611080002', 'LO2611010002', 'VT010201010003', 300, 'kg', 1),
  ('PXK2611090001', 'LO2611010003', 'VT010202010004', 10, 'bao', 50),
  ('PXK2611090002', 'LO2611050005', 'VT010101010079', 50, 'kg', 1),
  ('PXK2611090003', 'LO2611050002', 'VT010101010019', 30, 'bao', 20),
  ('PXK2611090004', 'LO2611050002', 'VT010101010019', 10, 'bao', 20),
    ('PXK2611100001', 'LO2611010001', 'VT010101010001', 100, 'kg', 1),
    ('PXK2611100001', 'LO2611010003', 'VT010202010004', 50, 'kg', 1),
    ('PXK2611100002', 'LO2611010001', 'VT010102010002', 200, 'kg', 1),
    ('PXK2611100003', 'LO2611020002', 'VT010202010004', 50, 'kg', 1),
    ('PXK2607180001', 'LO2607160090', 'VT010101010019', 50, 'bao', 25),
    ('PXK2607180005', 'LO2607040001', 'VT010101010001', 200, 'kg', 1),
    ('PXK2607200002', 'LO2607160090', 'VT010101010019', 50, 'bao', 25),
    ('PXK2607210003', 'LO2607040001', 'VT010101010001', 1000, 'kg', 1),
    ('PXK2607220004', 'LO2607040002', 'VT010102010002', 50, 'kg', 1),
    ('PXK2608180001', 'LO2608160090', 'VT010102010020', 50, 'bao', 25),
    ('PXK2608180005', 'LO2608040001', 'VT010101010001', 200, 'kg', 1),
    ('PXK2608200002', 'LO2608160090', 'VT010102010020', 50, 'bao', 25),
    ('PXK2608210003', 'LO2608040001', 'VT010101010001', 1000, 'kg', 1),
    ('PXK2608220004', 'LO2608040002', 'VT010102010002', 50, 'kg', 1),
    ('PXK2609180001', 'LO2609160090', 'VT010201010021', 50, 'bao', 25),
    ('PXK2609180005', 'LO2609040001', 'VT010101010001', 200, 'kg', 1),
    ('PXK2609200002', 'LO2609160090', 'VT010201010021', 50, 'bao', 25),
    ('PXK2609210003', 'LO2609040001', 'VT010101010001', 1000, 'kg', 1),
    ('PXK2609220004', 'LO2609040002', 'VT010102010002', 50, 'kg', 1),
    ('PXK2610187001', 'LO2610167090', 'VT010202010022', 50, 'bao', 25),
    ('PXK2610187005', 'LO2610047001', 'VT010101010001', 200, 'kg', 1),
    ('PXK2610207002', 'LO2610167090', 'VT010202010022', 50, 'bao', 25),
    ('PXK2610217003', 'LO2610047001', 'VT010101010001', 1000, 'kg', 1),
    ('PXK2610227004', 'LO2610047002', 'VT010102010002', 50, 'kg', 1),
    ('PXK2611188001', 'LO2611168090', 'VT010301010023', 50, 'bao', 25),
    ('PXK2611188005', 'LO2611048001', 'VT010101010001', 200, 'kg', 1),
    ('PXK2611208002', 'LO2611168090', 'VT010301010023', 50, 'bao', 25),
    ('PXK2611218003', 'LO2611048001', 'VT010101010001', 1000, 'kg', 1),
    ('PXK2611228004', 'LO2611048002', 'VT010102010002', 50, 'kg', 1);

-- [32/38] BienBanKiemKe | 23 dong
INSERT INTO `BienBanKiemKe` (`maBienBanKiemKe`, `maKho`, `maKhuVuc`, `maNhanVienTruongDoan`, `ngayBatDau`, `ngayKetThuc`, `loaiKiemKe`, `trangThai`, `ghiChu`) VALUES
  ('BBKK2611110004', 'K050001', 'KV010005', 'NV000008', '2026-10-27 15:00:00', '2026-10-27 17:00:00', 'Định kỳ', 'Hoàn tất', 'Kiểm kê định kỳ cuối tháng 10 trung tâm phân phối K05'),
  ('BBKK2607270003', 'K010001', 'KV010001', 'NV000003', '2026-07-27 08:00:00', '2026-07-27 11:30:00', 'Theo mặt hàng', 'Hoàn tất', 'Đợt kiểm kê tháng 2026-07 đợt 3'),
  ('BBKK2608270003', 'K010001', 'KV010001', 'NV000003', '2026-08-27 08:00:00', '2026-08-27 11:30:00', 'Theo mặt hàng', 'Hoàn tất', 'Đợt kiểm kê tháng 2026-08 đợt 3'),
  ('BBKK2609270003', 'K010001', 'KV010001', 'NV000003', '2026-09-27 08:00:00', '2026-09-27 11:30:00', 'Theo mặt hàng', 'Hoàn tất', 'Đợt kiểm kê tháng 2026-09 đợt 3'),
  ('BBKK2607250004', 'K020001', 'KV010002', 'NV000005', '2026-07-25 08:00:00', '2026-07-25 11:30:00', 'Định kỳ', 'Hoàn tất', 'Đợt kiểm kê thành phẩm tháng 2026-07'),
  ('BBKK2608250004', 'K020001', 'KV010002', 'NV000005', '2026-08-25 08:00:00', '2026-08-25 11:30:00', 'Định kỳ', 'Hoàn tất', 'Đợt kiểm kê thành phẩm tháng 2026-08'),
  ('BBKK2609250004', 'K020001', 'KV010002', 'NV000005', '2026-09-25 08:00:00', '2026-09-25 11:30:00', 'Định kỳ', 'Hoàn tất', 'Đợt kiểm kê thành phẩm tháng 2026-09'),
  ('BBKK2610257004', 'K020001', 'KV010002', 'NV000005', '2026-10-25 08:00:00', '2026-10-25 11:30:00', 'Định kỳ', 'Hoàn tất', 'Đợt kiểm kê thành phẩm tháng 2026-10'),
  ('BBKK2611258004', 'K020001', 'KV010002', 'NV000005', '2026-11-25 08:00:00', '2026-11-25 11:30:00', 'Định kỳ', 'Hoàn tất', 'Đợt kiểm kê thành phẩm tháng 2026-11'),
  ('BBKK2611090001', 'K010001', 'KV010001', 'NV000003', '2026-10-26 14:00:00', '2026-10-26 16:00:00', 'Định kỳ', 'Hoàn tất', 'Đã duyệt 2 sai lệch và lập 2 phiếu điều chỉnh'),
  ('BBKK2611090002', 'K010001', 'KV010001', 'NV000003', '2026-10-26 14:00:00', '2026-10-26 16:00:00', 'Đột xuất', 'Hoàn tất', 'Hoàn thành nhưng chưa phê duyệt điều chỉnh'),
  ('BBKK2611100001', 'K010001', 'KV010001', 'NV000003', '2026-10-27 14:00:00', NULL, 'Định kỳ', 'Đang xử lý', 'Mới kiểm một phần, không có dòng cho vị trí chưa đếm'),
  ('BBKK2611100002', 'K010001', 'KV010001', 'NV000003', '2026-10-27 14:00:00', NULL, 'Đột xuất', 'Đã hủy', 'Biên bản hủy, ngayKetThuc NULL theo phương án đang áp dụng'),
  ('BBKK2611090003', 'K030001', 'KV010003', 'NV000003', '2026-10-26 14:00:00', '2026-10-26 16:00:00', 'Theo mặt hàng', 'Hoàn tất', 'Kết quả theo mặt hàng phụ gia'),
  ('BBKK2611090004', 'K020001', 'KV010002', 'NV000003', '2026-10-26 14:00:00', '2026-10-26 16:00:00', 'Theo mặt hàng', 'Hoàn tất', 'Theo mặt hàng thành phẩm'),
  ('BBKK2611090005', 'K040001', 'KV010004', 'NV000003', '2026-10-26 14:00:00', '2026-10-26 16:00:00', 'Định kỳ', 'Hoàn tất', 'Kiểm kê bao bì không có sai số'),
    ('BBKK2611110001', 'K010001', 'KV010001', 'NV000003', '2026-10-27 15:00:00', '2026-10-27 17:00:00', 'Định kỳ', 'Hoàn tất', 'Kiểm kê định kỳ cuối tháng 10 kho nguyên liệu K01'),
    ('BBKK2611110002', 'K020001', 'KV010002', 'NV000003', '2026-10-27 16:00:00', NULL, 'Đột xuất', 'Đang xử lý', 'Kiểm tra đột xuất kho thành phẩm sau ca đóng bao'),
    ('BBKK2611110003', 'K030001', 'KV010003', 'NV000003', '2026-10-27 16:30:00', '2026-10-27 17:30:00', 'Theo mặt hàng', 'Hoàn tất', 'Kiểm kê chuyên đề phụ gia và vi chất'),
    ('BBKK2607250001', 'K010001', 'KV010001', 'NV000003', '2026-07-25 08:00:00', '2026-07-25 11:30:00', 'Định kỳ', 'Hoàn tất', 'Đợt kiểm kê tháng 2026-07 đợt 1'),
    ('BBKK2607260002', 'K010001', 'KV010001', 'NV000003', '2026-07-26 08:00:00', '2026-07-26 11:30:00', 'Đột xuất', 'Hoàn tất', 'Đợt kiểm kê tháng 2026-07 đợt 2'),
    ('BBKK2608250001', 'K010001', 'KV010001', 'NV000003', '2026-08-25 08:00:00', '2026-08-25 11:30:00', 'Định kỳ', 'Hoàn tất', 'Đợt kiểm kê tháng 2026-08 đợt 1'),
    ('BBKK2608260002', 'K010001', 'KV010001', 'NV000003', '2026-08-26 08:00:00', '2026-08-26 11:30:00', 'Đột xuất', 'Hoàn tất', 'Đợt kiểm kê tháng 2026-08 đợt 2'),
    ('BBKK2609250001', 'K010001', 'KV010001', 'NV000003', '2026-09-25 08:00:00', '2026-09-25 11:30:00', 'Định kỳ', 'Hoàn tất', 'Đợt kiểm kê tháng 2026-09 đợt 1'),
    ('BBKK2609260002', 'K010001', 'KV010001', 'NV000003', '2026-09-26 08:00:00', '2026-09-26 11:30:00', 'Đột xuất', 'Hoàn tất', 'Đợt kiểm kê tháng 2026-09 đợt 2'),
    ('BBKK2610257001', 'K010001', 'KV010001', 'NV000003', '2026-10-25 08:00:00', '2026-10-25 11:30:00', 'Định kỳ', 'Hoàn tất', 'Đợt kiểm kê tháng 2026-10 đợt 1'),
    ('BBKK2610267002', 'K010001', 'KV010001', 'NV000003', '2026-10-26 08:00:00', '2026-10-26 11:30:00', 'Đột xuất', 'Hoàn tất', 'Đợt kiểm kê tháng 2026-10 đợt 2'),
    ('BBKK2610277003', 'K010001', 'KV010001', 'NV000003', '2026-10-27 08:00:00', '2026-10-27 11:30:00', 'Theo mặt hàng', 'Hoàn tất', 'Đợt kiểm kê tháng 2026-10 đợt 3'),
    ('BBKK2611258001', 'K010001', 'KV010001', 'NV000003', '2026-11-25 08:00:00', '2026-11-25 11:30:00', 'Định kỳ', 'Hoàn tất', 'Đợt kiểm kê tháng 2026-11 đợt 1'),
    ('BBKK2611268002', 'K010001', 'KV010001', 'NV000003', '2026-11-26 08:00:00', '2026-11-26 11:30:00', 'Đột xuất', 'Hoàn tất', 'Đợt kiểm kê tháng 2026-11 đợt 2'),
    ('BBKK2611278003', 'K010001', 'KV010001', 'NV000003', '2026-11-27 08:00:00', '2026-11-27 11:30:00', 'Theo mặt hàng', 'Hoàn tất', 'Đợt kiểm kê tháng 2026-11 đợt 3'),
  ('BBKK2611169901', 'K060001', 'KV030099', 'NV000021', '2026-11-16 10:00:00', NULL, 'Đột xuất', 'Đang xử lý', 'Kiểm kê đột xuất khu cách ly hàng lỗi');

-- [33/38] KetQuaKiemKe | 58 dong
-- Sổ sách/thực tế chênh lệch; số 0 là đã kiểm đếm
INSERT INTO `KetQuaKiemKe` (`maKetQuaKiemKe`, `maBienBanKiemKe`, `maLoHang`, `maViTri`, `soLuongSoSach`, `soLuongThucTe`, `maNhanVienKiemKe`, `ghiChu`) VALUES
  ('KQKK261109000001', 'BBKK2611090001', 'LO2611020001', 'VT010301010005', 3200, 3180, 'NV000009', 'Thiếu 20 kg do rơi vãi đã được xác minh'),
  ('KQKK261109000002', 'BBKK2611090001', 'LO2611010003', 'VT010202010004', 4500, 4510, 'NV000009', 'Thừa 10 kg từ cân lại pallet'),
  ('KQKK261109000003', 'BBKK2611090001', 'LO2611010001', 'VT010101010001', 7500, 7500, 'NV000009', 'Đã kiểm đếm đúng bằng sổ sách'),
  ('KQKK261109000004', 'BBKK2611090002', 'LO2611020002', 'VT010202010004', 1000, 995, 'NV000009', 'Chờ xác minh hao hụt độ ẩm'),
  ('KQKK261109000005', 'BBKK2611090002', 'LO2611010001', 'VT010101010001', 7500, 7510, 'NV000009', 'Có dấu hiệu để nhầm pallet giữa hai ô'),
  ('KQKK261109000006', 'BBKK2611090002', 'LO2611030004', 'VT010201010003', 0, 0, 'NV000009', 'Đã đếm xác nhận 0 kg; không phải chưa đếm'),
  ('KQKK261110000001', 'BBKK2611100001', 'LO2611010001', 'VT010102010002', 2500, 2500, 'NV000009', 'Một vị trí đã hoàn thành kiểm đếm'),
  ('KQKK261109000007', 'BBKK2611090003', 'LO2611020005', 'VT010101010043', 2500, 2510, 'NV000009', 'Thừa 10 kg, đang rà soát chứng từ'),
  ('KQKK261109000008', 'BBKK2611090003', 'LO2611020006', 'VT010102010044', 400, 400, 'NV000009', 'Không chênh lệch'),
  ('KQKK261109000009', 'BBKK2611090004', 'LO2611050003', 'VT010102010020', 3000, 2999, 'NV000009', 'Thiếu 1 kg, cần kiểm tra lại cân'),
  ('KQKK261109000010', 'BBKK2611090004', 'LO2611050002', 'VT010101010019', 3200, 3180, 'NV000009', 'Thiếu 20 kg do nghi nhầm nhận dạng lô'),
  ('KQKK261109000011', 'BBKK2611090005', 'LO2611030001', 'VT010101010061', 120, 120, 'NV000009', 'Bao bì đúng sổ'),
  ('KQKK261109000012', 'BBKK2611090005', 'LO2611030002', 'VT010102010062', 227.5, 227.5, 'NV000009', 'Thùng carton đúng sổ'),
  ('KQKK261110000002', 'BBKK2611100001', 'LO2611010002', 'VT010101010001', 3000, 2980, 'NV000009', 'Thiếu 20 kg nghi vấn thất thoát trong ca trực đêm'),
  ('KQKK261110000003', 'BBKK2611100001', 'LO2611010003', 'VT010201010003', 2000, 2010, 'NV000009', 'Thừa 10 kg do nhà cung cấp đóng dư chưa cập nhật phiếu cân'),
    ('KQKK261111000001', 'BBKK2611110001', 'LO2611010001', 'VT010101010001', 7400, 7400, 'NV000009', 'Khớp số sách'),
    ('KQKK261111000002', 'BBKK2611110001', 'LO2611010003', 'VT010202010004', 4460, 4450, 'NV000009', 'Thiếu 10 kg hao hụt tự nhiên'),
    ('KQKK261111000003', 'BBKK2611110004', 'LO2611010001', 'VT010102010080', 2000, 2010, 'NV000017', 'Thừa 10 kg do sai sót ghi nhận'),
    ('KQKK261111000004', 'BBKK2611110002', 'LO2611050002', 'VT010101010019', 3200, 3180, 'NV000009', 'Thiếu 20 kg nghi vấn thất thoát'),
    ('KQKK261111000005', 'BBKK2611110002', 'LO2611050003', 'VT010102010020', 3000, 3015, 'NV000009', 'Thừa 15 kg chưa cập nhật mẻ đóng gói'),
    ('KQKK261111000006', 'BBKK2611110002', 'LO2610140044', 'VT010201010021', 2000, 2000, 'NV000009', 'Khớp số sách'),
    ('KQKK261111000007', 'BBKK2611110003', 'LO2611020005', 'VT010101010043', 2500, 2500, 'NV000009', 'Khớp số sách'),
    ('KQKK261111000008', 'BBKK2611110003', 'LO2611020006', 'VT010102010044', 400, 395, 'NV000009', 'Thiếu 5 kg bay hơi vi chất'),
    ('KQKK260725000001', 'BBKK2607250001', 'LO2607040001', 'VT010101010001', 8600, 8600, 'NV000009', 'Khớp sổ sách 100%'),
    ('KQKK260725000002', 'BBKK2607250004', 'LO2607160090', 'VT010101010019', 400, 400, 'NV000011', 'Khớp tồn bao thành phẩm'),
    ('KQKK260725000003', 'BBKK2607250001', 'LO2607040002', 'VT010102010002', 4950, 4950, 'NV000009', 'Đếm chuẩn xác không lệch'),
    ('KQKK260725000004', 'BBKK2607260002', 'LO2607040001', 'VT010101010001', 8600, 8590, 'NV000009', 'Hao hụt tự nhiên do bay hơi ẩm'),
    ('KQKK260725000005', 'BBKK2607260002', 'LO2607040001', 'VT010301010005', 100, 110, 'NV000009', 'Sai sót ghi thẻ kho chuyển ô'),
    ('KQKK260725000006', 'BBKK2607260002', 'LO2607040002', 'VT010102010002', 4950, 4945, 'NV000009', 'Rơi vãi bốc dỡ'),
    ('KQKK260725000007', 'BBKK2607270003', 'LO2607040001', 'VT010101010001', 8590, 8605, 'NV000009', 'Chưa cập nhật phiếu nhập trả'),
    ('KQKK260825000001', 'BBKK2608250001', 'LO2608040001', 'VT010101010001', 8600, 8600, 'NV000009', 'Khớp sổ sách 100%'),
    ('KQKK260825000002', 'BBKK2608250004', 'LO2608160090', 'VT010102010020', 400, 400, 'NV000011', 'Khớp tồn bao thành phẩm'),
    ('KQKK260825000003', 'BBKK2608250001', 'LO2608040002', 'VT010102010002', 4950, 4950, 'NV000009', 'Đếm chuẩn xác không lệch'),
    ('KQKK260825000004', 'BBKK2608260002', 'LO2608040001', 'VT010101010001', 8600, 8590, 'NV000009', 'Hao hụt tự nhiên do bay hơi ẩm'),
    ('KQKK260825000005', 'BBKK2608260002', 'LO2608040001', 'VT010301010005', 100, 110, 'NV000009', 'Sai sót ghi thẻ kho chuyển ô'),
    ('KQKK260825000006', 'BBKK2608260002', 'LO2608040002', 'VT010102010002', 4950, 4945, 'NV000009', 'Rơi vãi bốc dỡ'),
    ('KQKK260825000007', 'BBKK2608270003', 'LO2608040001', 'VT010101010001', 8590, 8605, 'NV000009', 'Chưa cập nhật phiếu nhập trả'),
    ('KQKK260925000001', 'BBKK2609250001', 'LO2609040001', 'VT010101010001', 8600, 8600, 'NV000009', 'Khớp sổ sách 100%'),
    ('KQKK260925000002', 'BBKK2609250004', 'LO2609160090', 'VT010201010021', 400, 400, 'NV000011', 'Khớp tồn bao thành phẩm'),
    ('KQKK260925000003', 'BBKK2609250001', 'LO2609040002', 'VT010102010002', 4950, 4950, 'NV000009', 'Đếm chuẩn xác không lệch'),
    ('KQKK260925000004', 'BBKK2609260002', 'LO2609040001', 'VT010101010001', 8600, 8590, 'NV000009', 'Hao hụt tự nhiên do bay hơi ẩm'),
    ('KQKK260925000005', 'BBKK2609260002', 'LO2609040001', 'VT010301010005', 100, 110, 'NV000009', 'Sai sót ghi thẻ kho chuyển ô'),
    ('KQKK260925000006', 'BBKK2609260002', 'LO2609040002', 'VT010102010002', 4950, 4945, 'NV000009', 'Rơi vãi bốc dỡ'),
    ('KQKK260925000007', 'BBKK2609270003', 'LO2609040001', 'VT010101010001', 8590, 8605, 'NV000009', 'Chưa cập nhật phiếu nhập trả'),
    ('KQKK261025007001', 'BBKK2610257001', 'LO2610047001', 'VT010101010001', 8500, 8500, 'NV000009', 'Khớp sổ sách 100%'),
    ('KQKK261025007002', 'BBKK2610257004', 'LO2610167090', 'VT010202010022', 400, 400, 'NV000011', 'Khớp tồn bao thành phẩm'),
    ('KQKK261025007003', 'BBKK2610257001', 'LO2610047002', 'VT010102010002', 4950, 4950, 'NV000009', 'Đếm chuẩn xác không lệch'),
    ('KQKK261025007004', 'BBKK2610267002', 'LO2610047001', 'VT010101010001', 8500, 8490, 'NV000009', 'Hao hụt tự nhiên do bay hơi ẩm'),
    ('KQKK261025007005', 'BBKK2610267002', 'LO2610047001', 'VT010301010005', 100, 110, 'NV000009', 'Sai sót ghi thẻ kho chuyển ô'),
    ('KQKK261025007006', 'BBKK2610267002', 'LO2610047002', 'VT010102010002', 4950, 4945, 'NV000009', 'Rơi vãi bốc dỡ'),
    ('KQKK261025007007', 'BBKK2610277003', 'LO2610047001', 'VT010101010001', 8490, 8505, 'NV000009', 'Chưa cập nhật phiếu nhập trả'),
    ('KQKK261125008001', 'BBKK2611258001', 'LO2611048001', 'VT010101010001', 8500, 8500, 'NV000009', 'Khớp sổ sách 100%'),
    ('KQKK261125008002', 'BBKK2611258004', 'LO2611168090', 'VT010301010023', 400, 400, 'NV000011', 'Khớp tồn bao thành phẩm'),
    ('KQKK261125008003', 'BBKK2611258001', 'LO2611048002', 'VT010102010002', 4950, 4950, 'NV000009', 'Đếm chuẩn xác không lệch'),
    ('KQKK261125008004', 'BBKK2611268002', 'LO2611048001', 'VT010101010001', 8500, 8490, 'NV000009', 'Hao hụt tự nhiên do bay hơi ẩm'),
    ('KQKK261125008005', 'BBKK2611268002', 'LO2611048001', 'VT010301010005', 100, 110, 'NV000009', 'Sai sót ghi thẻ kho chuyển ô'),
    ('KQKK261125008006', 'BBKK2611268002', 'LO2611048002', 'VT010102010002', 4950, 4945, 'NV000009', 'Rơi vãi bốc dỡ'),
    ('KQKK261125008007', 'BBKK2611278003', 'LO2611048001', 'VT010101010001', 8490, 8505, 'NV000009', 'Chưa cập nhật phiếu nhập trả');

-- [34/38] ChenhLechKiemKe | 40 dong
-- Thừa, thiếu, khớp; có nguyên nhân và trường hợp không có nguyên nhân
INSERT INTO `ChenhLechKiemKe` (`maChenhLech`, `maKetQuaKiemKe`, `loaiChenhLech`, `soLuongChenhLech`, `nguyenNhan`, `moTaChiTiet`) VALUES
  ('CLKK261109000001', 'KQKK261109000001', 'Thiếu', 20, 'Hao hụt', 'Thiếu 20 kg do rơi vãi đã được xác minh'),
  ('CLKK261109000002', 'KQKK261109000002', 'Thừa', 10, 'Chưa cập nhật', 'Thừa 10 kg từ cân lại pallet'),
  ('CLKK261109000003', 'KQKK261109000003', 'Không chênh lệch', 0, NULL, 'Đã kiểm đếm đúng bằng sổ sách'),
  ('CLKK261109000004', 'KQKK261109000004', 'Thiếu', 5, 'Hao hụt', 'Chờ xác minh hao hụt độ ẩm'),
  ('CLKK261109000005', 'KQKK261109000005', 'Thừa', 10, 'Sai sót', 'Có dấu hiệu để nhầm pallet giữa hai ô'),
  ('CLKK261109000006', 'KQKK261109000006', 'Không chênh lệch', 0, NULL, 'Đã đếm xác nhận 0 kg; không phải chưa đếm'),
  ('CLKK261110000001', 'KQKK261110000001', 'Không chênh lệch', 0, NULL, 'Một vị trí đã hoàn thành kiểm đếm'),
  ('CLKK261109000007', 'KQKK261109000007', 'Thừa', 10, 'Chưa cập nhật', 'Thừa 10 kg, đang rà soát chứng từ'),
  ('CLKK261109000008', 'KQKK261109000008', 'Không chênh lệch', 0, NULL, 'Không chênh lệch'),
  ('CLKK261109000009', 'KQKK261109000009', 'Thiếu', 1, 'Hao hụt', 'Thiếu 1 kg, cần kiểm tra lại cân'),
  ('CLKK261109000010', 'KQKK261109000010', 'Thiếu', 20, 'Sai sót', 'Thiếu 20 kg do nghi nhầm nhận dạng lô'),
  ('CLKK261109000011', 'KQKK261109000011', 'Không chênh lệch', 0, NULL, 'Bao bì đúng sổ'),
  ('CLKK261109000012', 'KQKK261109000012', 'Không chênh lệch', 0, NULL, 'Thùng carton đúng sổ'),
  ('CLKK261110000002', 'KQKK261110000002', 'Thiếu', 20, 'Thất thoát', 'Thiếu 20 kg nghi vấn thất thoát trong ca trực đêm, lập biên bản chờ xác minh camera'),
  ('CLKK261110000003', 'KQKK261110000003', 'Thừa', 10, 'Chưa cập nhật', 'Thừa 10 kg do nhà cung cấp đóng dư chưa cập nhật phiếu cân'),
    ('CLKK261111000001', 'KQKK261111000002', 'Thiếu', 10, 'Hao hụt', 'Hao hụt tự nhiên do bảo quản'),
    ('CLKK261111000002', 'KQKK261111000003', 'Thừa', 10, 'Sai sót', 'Sai sót ghi nhận thẻ kho đợt nhập trước'),
    ('CLKK261111000003', 'KQKK261111000004', 'Thiếu', 20, 'Thất thoát', 'Nghi vấn thất thoát rách bao chưa báo cáo'),
    ('CLKK261111000004', 'KQKK261111000005', 'Thừa', 15, 'Chưa cập nhật', 'Thừa 15 kg chưa cập nhật mẻ đóng gói bổ sung'),
    ('CLKK261111000005', 'KQKK261111000008', 'Thiếu', 5, 'Hao hụt', 'Hao hụt bay hơi vi chất'),
    ('CLKK260725000001', 'KQKK260725000004', 'Thiếu', 10, 'Hao hụt', 'Hao hụt độ ẩm lưu kho'),
    ('CLKK260725000002', 'KQKK260725000005', 'Thừa', 10, 'Sai sót', 'Sai sót ghi thẻ kho pallet'),
    ('CLKK260725000003', 'KQKK260725000006', 'Thiếu', 5, 'Thất thoát', 'Thất thoát bao rách'),
    ('CLKK260725000004', 'KQKK260725000007', 'Thừa', 15, 'Chưa cập nhật', 'Chưa cập nhật chứng từ kịp thời'),
    ('CLKK260825000001', 'KQKK260825000004', 'Thiếu', 10, 'Hao hụt', 'Hao hụt độ ẩm lưu kho'),
    ('CLKK260825000002', 'KQKK260825000005', 'Thừa', 10, 'Sai sót', 'Sai sót ghi thẻ kho pallet'),
    ('CLKK260825000003', 'KQKK260825000006', 'Thiếu', 5, 'Thất thoát', 'Thất thoát bao rách'),
    ('CLKK260825000004', 'KQKK260825000007', 'Thừa', 15, 'Chưa cập nhật', 'Chưa cập nhật chứng từ kịp thời'),
    ('CLKK260925000001', 'KQKK260925000004', 'Thiếu', 10, 'Hao hụt', 'Hao hụt độ ẩm lưu kho'),
    ('CLKK260925000002', 'KQKK260925000005', 'Thừa', 10, 'Sai sót', 'Sai sót ghi thẻ kho pallet'),
    ('CLKK260925000003', 'KQKK260925000006', 'Thiếu', 5, 'Thất thoát', 'Thất thoát bao rách'),
    ('CLKK260925000004', 'KQKK260925000007', 'Thừa', 15, 'Chưa cập nhật', 'Chưa cập nhật chứng từ kịp thời'),
    ('CLKK261025007001', 'KQKK261025007004', 'Thiếu', 10, 'Hao hụt', 'Hao hụt độ ẩm lưu kho'),
    ('CLKK261025007002', 'KQKK261025007005', 'Thừa', 10, 'Sai sót', 'Sai sót ghi thẻ kho pallet'),
    ('CLKK261025007003', 'KQKK261025007006', 'Thiếu', 5, 'Thất thoát', 'Thất thoát bao rách'),
    ('CLKK261025007004', 'KQKK261025007007', 'Thừa', 15, 'Chưa cập nhật', 'Chưa cập nhật chứng từ kịp thời'),
    ('CLKK261125008001', 'KQKK261125008004', 'Thiếu', 10, 'Hao hụt', 'Hao hụt độ ẩm lưu kho'),
    ('CLKK261125008002', 'KQKK261125008005', 'Thừa', 10, 'Sai sót', 'Sai sót ghi thẻ kho pallet'),
    ('CLKK261125008003', 'KQKK261125008006', 'Thiếu', 5, 'Thất thoát', 'Thất thoát bao rách'),
    ('CLKK261125008004', 'KQKK261125008007', 'Thừa', 15, 'Chưa cập nhật', 'Chưa cập nhật chứng từ kịp thời');

-- [35/38] HangBatThuong | 30 dong
-- 7 loại bất thường (bao gồm Khac) và đủ 4 trạng thái
INSERT INTO `HangBatThuong` (`maHangBatThuong`, `maLoHang`, `maViTri`, `loaiBatThuong`, `soLuong`, `maNhanVienPhatHien`, `ngayPhatHien`, `hinhAnhMinhChung`, `trangThai`, `moTa`) VALUES
  ('HBT2611080001', 'LO2611010001', 'VT010101010001', 'Rách vỡ', 100, 'NV000006', '2026-10-25 15:00:00', 'demo/rach-bao-01.jpg', 'Đang cách ly', 'Rách mép 2 bao, chờ đóng gói lại'),
  ('HBT2611080002', 'LO2611020003', 'VT010000010013', 'Hư hỏng', 100, 'NV000013', '2026-10-25 15:00:00', NULL, 'Đang cách ly', 'Đã phân loại hàng mốc, chờ tiêu hủy theo quy trình'),
  ('HBT2611080003', 'LO2611020002', 'VT010202010004', 'Hư hỏng', 20, 'NV000006', '2026-10-25 15:00:00', NULL, 'Đang cách ly', 'Bột cá có dấu hiệu biến chất, chưa xác minh'),
  ('HBT2611080004', 'LO2611020001', 'VT010301010005', 'Hư hỏng', 15, 'NV000006', '2026-10-25 15:00:00', NULL, 'Đang cách ly', 'Phát hiện côn trùng trên bao, đã cách ly'),
  ('HBT2611080005', 'LO2611030002', 'VT010102010062', 'Hư hỏng', 5, 'NV000012', '2026-10-25 15:00:00', NULL, 'Đã xử lý', 'Thùng móp, đã thay bao bì'),
  ('HBT2611080006', 'LO2611020003', 'VT010000010013', 'Hết hạn', 200, 'NV000013', '2026-10-25 15:00:00', NULL, 'Đang cách ly', 'Lô đã quá hạn theo ngày hết hạn, cấm xuất bán'),
  ('HBT2611080007', 'LO2611020005', 'VT010101010043', 'Hư hỏng', 8, 'NV000011', '2026-10-25 15:00:00', NULL, 'Đang cách ly', 'Nhãn cảnh báo in sai thông số định lượng, cần xác minh'),
  ('HBT2611090001', 'LO2611050005', 'VT010101010079', 'Hư hỏng', 50, 'NV000017', '2026-10-26 15:00:00', NULL, 'Đã xử lý', 'Đã có chứng từ xuất hủy và số dư tồn bằng 0'),
  ('HBT2611090002', 'LO2611010003', 'VT010202010004', 'Rách vỡ', 500, 'NV000006', '2026-10-26 15:00:00', NULL, 'Đã xử lý', 'Lỗi bao bì đã trả nhà cung cấp 10 bao'),
  ('HBT2611090003', 'LO2611050004', 'VT010101010079', 'Hư hỏng', 20, 'NV000017', '2026-10-26 15:00:00', NULL, 'Đã xử lý', 'Chuyển hạ cấp chất lượng sau đánh giá'),
  ('HBT2611090004', 'LO2611030001', 'VT010101010061', 'Hư hỏng', 2, 'NV000012', '2026-10-26 15:00:00', NULL, 'Đã xử lý', 'Sai nhãn lô hàng, đã thay nhãn và xử lý xong'),
    ('HBT2611100001', 'LO2611020001', 'VT010301010005', 'Hư hỏng', 20, 'NV000006', '2026-10-27 10:00:00', NULL, 'Đang cách ly', 'Tấm gạo bị ngấm nước do dột mái kho, đề xuất tiêu hủy'),
    ('HBT2611100002', 'LO2611020003', 'VT010000010013', 'Hết hạn', 15, 'NV000006', '2026-10-27 10:30:00', NULL, 'Đang cách ly', 'Ngô hạt vàng mẫu lưu quá hạn sử dụng, đề xuất tiêu hủy'),
    ('HBT2611100003', 'LO2611020002', 'VT010202010004', 'Rách vỡ', 30, 'NV000006', '2026-10-27 11:00:00', NULL, 'Đang cách ly', 'Bột mì bao rách vỡ lẫn tạp chất, đề xuất xuất trả NCC'),
    ('HBT2611100004', 'LO2611020005', 'VT010101010043', 'Hư hỏng', 10, 'NV000006', '2026-10-27 11:30:00', NULL, 'Đang cách ly', 'Premix vón cục cục bộ, đang cách ly chờ kiểm tra thêm'),
    ('HBT2607260001', 'LO2607040001', 'VT010101010001', 'Rách vỡ', 20, 'NV000006', '2026-07-26 10:00:00', NULL, 'Đang cách ly', 'Rách bao bì do va chạm xe nâng'),
    ('HBT2607260002', 'LO2607040002', 'VT010102010002', 'Hư hỏng', 15, 'NV000006', '2026-07-26 10:30:00', NULL, 'Đang cách ly', 'Ẩm mốc cục bộ do tiếp xúc sàn'),
    ('HBT2607260003', 'LO2607160090', 'VT010101010019', 'Hết hạn', 10, 'NV000007', '2026-07-26 11:00:00', NULL, 'Đang cách ly', 'Mẫu lưu hết hạn thử nghiệm'),
    ('HBT2608260001', 'LO2608040001', 'VT010101010001', 'Rách vỡ', 20, 'NV000006', '2026-08-26 10:00:00', NULL, 'Đang cách ly', 'Rách bao bì do va chạm xe nâng'),
    ('HBT2608260002', 'LO2608040002', 'VT010102010002', 'Hư hỏng', 15, 'NV000006', '2026-08-26 10:30:00', NULL, 'Đang cách ly', 'Ẩm mốc cục bộ do tiếp xúc sàn'),
    ('HBT2608260003', 'LO2608160090', 'VT010102010020', 'Hết hạn', 10, 'NV000007', '2026-08-26 11:00:00', NULL, 'Đang cách ly', 'Mẫu lưu hết hạn thử nghiệm'),
    ('HBT2609260001', 'LO2609040001', 'VT010101010001', 'Rách vỡ', 20, 'NV000006', '2026-09-26 10:00:00', NULL, 'Đang cách ly', 'Rách bao bì do va chạm xe nâng'),
    ('HBT2609260002', 'LO2609040002', 'VT010102010002', 'Hư hỏng', 15, 'NV000006', '2026-09-26 10:30:00', NULL, 'Đang cách ly', 'Ẩm mốc cục bộ do tiếp xúc sàn'),
    ('HBT2609260003', 'LO2609160090', 'VT010201010021', 'Hết hạn', 10, 'NV000007', '2026-09-26 11:00:00', NULL, 'Đang cách ly', 'Mẫu lưu hết hạn thử nghiệm'),
    ('HBT2610267001', 'LO2610047001', 'VT010101010001', 'Rách vỡ', 20, 'NV000006', '2026-10-26 10:00:00', NULL, 'Đang cách ly', 'Rách bao bì do va chạm xe nâng'),
    ('HBT2610267002', 'LO2610047002', 'VT010102010002', 'Hư hỏng', 15, 'NV000006', '2026-10-26 10:30:00', NULL, 'Đang cách ly', 'Ẩm mốc cục bộ do tiếp xúc sàn'),
    ('HBT2610267003', 'LO2610167090', 'VT010202010022', 'Hết hạn', 10, 'NV000007', '2026-10-26 11:00:00', NULL, 'Đang cách ly', 'Mẫu lưu hết hạn thử nghiệm'),
    ('HBT2611268001', 'LO2611048001', 'VT010101010001', 'Rách vỡ', 20, 'NV000006', '2026-11-26 10:00:00', NULL, 'Đang cách ly', 'Rách bao bì do va chạm xe nâng'),
    ('HBT2611268002', 'LO2611048002', 'VT010102010002', 'Hư hỏng', 15, 'NV000006', '2026-11-26 10:30:00', NULL, 'Đang cách ly', 'Ẩm mốc cục bộ do tiếp xúc sàn'),
    ('HBT2611268003', 'LO2611168090', 'VT010301010023', 'Hết hạn', 10, 'NV000007', '2026-11-26 11:00:00', NULL, 'Đang cách ly', 'Mẫu lưu hết hạn thử nghiệm');

-- [36/38] PhuongAnXuLy | 36 dong
-- 6 biện pháp, nguồn chênh lệch XOR bất thường, 4 trạng thái duyệt
INSERT INTO `PhuongAnXuLy` (`maPhuongAn`, `maChenhLech`, `maHangBatThuong`, `bienPhapXuLy`, `maNhanVienDeXuat`, `maNhanVienPheDuyet`, `ngayDeXuat`, `ngayPheDuyet`, `trangThai`, `yKienPheDuyet`) VALUES
  ('PAXL2611090001', 'CLKK261109000001', NULL, 'Điều chỉnh sổ sách giảm', 'NV000003', 'NV000002', '2026-10-26 16:30:00', '2026-10-26 17:00:00', 'Đã thi hành', 'Duyệt điều chỉnh giảm 20 kg'),
  ('PAXL2611090002', 'CLKK261109000002', NULL, 'Điều chỉnh sổ sách tăng', 'NV000003', 'NV000002', '2026-10-26 16:30:00', '2026-10-26 17:00:00', 'Đã thi hành', 'Duyệt điều chỉnh tăng 10 kg'),
  ('PAXL2611090003', 'CLKK261109000004', NULL, 'Ghi nhận hao hụt', 'NV000003', NULL, '2026-10-26 16:30:00', NULL, 'Chờ phê duyệt', NULL),
  ('PAXL2611090004', 'CLKK261109000005', NULL, 'Điều chỉnh sổ sách tăng', 'NV000003', 'NV000002', '2026-10-26 16:30:00', '2026-10-26 17:00:00', 'Đã từ chối', 'Không đủ bằng chứng điều chỉnh tăng'),
  ('PAXL2611090005', NULL, 'HBT2611090003', 'Hạ cấp chất lượng', 'NV000003', 'NV000002', '2026-10-26 16:30:00', '2026-10-26 17:00:00', 'Đã phê duyệt', 'Ý kiến duyệt phương án reclassify'),
  ('PAXL2611090006', NULL, 'HBT2611090001', 'Tiêu hủy', 'NV000003', 'NV000002', '2026-10-26 16:30:00', '2026-10-26 17:00:00', 'Đã thi hành', 'Xuất hủy đã được xác nhận và ghi sổ'),
  ('PAXL2611090007', NULL, 'HBT2611090002', 'Xuất trả nhà cung cấp', 'NV000003', 'NV000002', '2026-10-26 16:30:00', '2026-10-26 17:00:00', 'Đã thi hành', 'Trả 10 bao cho NCC, có chứng từ xuất'),
  ('PAXL2611090008', NULL, 'HBT2611080001', 'Xuất trả nhà cung cấp', 'NV000003', 'NV000002', '2026-10-26 16:30:00', '2026-10-26 17:00:00', 'Đã phê duyệt', 'Đang chờ NCC nhận hàng'),
  ('PAXL2611090009', NULL, 'HBT2611080007', 'Hạ cấp chất lượng', 'NV000003', 'NV000002', '2026-10-26 16:30:00', '2026-10-26 17:00:00', 'Đã từ chối', 'Cần xác minh lại nhãn'),
  ('PAXL2611090010', NULL, 'HBT2611080002', 'Tiêu hủy', 'NV000003', 'NV000002', '2026-10-26 16:30:00', '2026-10-26 17:00:00', 'Đã phê duyệt', 'Đã duyệt nhưng chưa có phiếu xuất hủy'),
  ('PAXL2611090011', NULL, 'HBT2611080004', 'Ghi nhận hao hụt', 'NV000003', NULL, '2026-10-26 16:30:00', NULL, 'Chờ phê duyệt', NULL),
  ('PAXL2611090012', NULL, 'HBT2611080001', 'Hạ cấp chất lượng', 'NV000003', NULL, '2026-10-26 16:30:00', NULL, 'Chờ phê duyệt', NULL),
  ('PAXL2611090013', 'CLKK261109000009', NULL, 'Ghi nhận hao hụt', 'NV000003', 'NV000002', '2026-10-26 16:30:00', '2026-10-26 17:00:00', 'Đã phê duyệt', 'Cần xác nhận trước khi điều chỉnh tồn'),
    ('PAXL2611100001', NULL, 'HBT2611100001', 'Tiêu hủy', 'NV000003', 'NV000002', '2026-10-27 14:00:00', '2026-10-27 14:30:00', 'Đã phê duyệt', 'Đã duyệt phương án tiêu hủy, chờ quyết định hội đồng'),
    ('PAXL2611100002', NULL, 'HBT2611100002', 'Tiêu hủy', 'NV000003', 'NV000002', '2026-10-27 14:00:00', '2026-10-27 14:30:00', 'Đã từ chối', 'Chưa kiểm kê đối chiếu trước khi tiêu hủy'),
    ('PAXL2611100003', NULL, 'HBT2611100003', 'Xuất trả nhà cung cấp', 'NV000003', NULL, '2026-10-27 14:00:00', NULL, 'Chờ phê duyệt', NULL),
    ('PAXL2611100004', 'CLKK261111000001', NULL, 'Điều chỉnh sổ sách giảm', 'NV000003', 'NV000002', '2026-10-27 17:30:00', '2026-10-27 18:00:00', 'Đã thi hành', 'Đã duyệt điều chỉnh giảm sổ sách theo kết quả kiểm kê'),
    ('PAXL2611100005', 'CLKK261111000002', NULL, 'Điều chỉnh sổ sách tăng', 'NV000003', 'NV000002', '2026-10-27 17:30:00', '2026-10-27 18:00:00', 'Đã thi hành', 'Đã duyệt điều chỉnh tăng sổ sách theo kết quả kiểm kê'),
    ('PAXL2607250001', 'CLKK260725000001', NULL, 'Điều chỉnh sổ sách giảm', 'NV000003', 'NV000002', '2026-07-25 13:00:00', '2026-07-25 14:00:00', 'Đã thi hành', 'Duyệt điều chỉnh giảm theo tỷ lệ hao hụt định mức'),
    ('PAXL2607250002', 'CLKK260725000002', NULL, 'Điều chỉnh sổ sách tăng', 'NV000003', 'NV000002', '2026-07-25 13:30:00', '2026-07-25 14:30:00', 'Đã thi hành', 'Duyệt điều chỉnh tăng khớp thẻ kho thực tế'),
    ('PAXL2607260003', NULL, 'HBT2607260001', 'Xuất trả nhà cung cấp', 'NV000003', 'NV000002', '2026-07-26 14:00:00', '2026-07-26 15:00:00', 'Đã thi hành', 'Đồng ý xuất trả nhà cung cấp thu hồi'),
    ('PAXL2608250001', 'CLKK260825000001', NULL, 'Điều chỉnh sổ sách giảm', 'NV000003', 'NV000002', '2026-08-25 13:00:00', '2026-08-25 14:00:00', 'Đã thi hành', 'Duyệt điều chỉnh giảm theo tỷ lệ hao hụt định mức'),
    ('PAXL2608250002', 'CLKK260825000002', NULL, 'Điều chỉnh sổ sách tăng', 'NV000003', 'NV000002', '2026-08-25 13:30:00', '2026-08-25 14:30:00', 'Đã thi hành', 'Duyệt điều chỉnh tăng khớp thẻ kho thực tế'),
    ('PAXL2608260003', NULL, 'HBT2608260001', 'Xuất trả nhà cung cấp', 'NV000003', 'NV000002', '2026-08-26 14:00:00', '2026-08-26 15:00:00', 'Đã thi hành', 'Đồng ý xuất trả nhà cung cấp thu hồi'),
    ('PAXL2609250001', 'CLKK260925000001', NULL, 'Điều chỉnh sổ sách giảm', 'NV000003', 'NV000002', '2026-09-25 13:00:00', '2026-09-25 14:00:00', 'Đã thi hành', 'Duyệt điều chỉnh giảm theo tỷ lệ hao hụt định mức'),
    ('PAXL2609250002', 'CLKK260925000002', NULL, 'Điều chỉnh sổ sách tăng', 'NV000003', 'NV000002', '2026-09-25 13:30:00', '2026-09-25 14:30:00', 'Đã thi hành', 'Duyệt điều chỉnh tăng khớp thẻ kho thực tế'),
    ('PAXL2609260003', NULL, 'HBT2609260001', 'Xuất trả nhà cung cấp', 'NV000003', 'NV000002', '2026-09-26 14:00:00', '2026-09-26 15:00:00', 'Đã thi hành', 'Đồng ý xuất trả nhà cung cấp thu hồi'),
    ('PAXL2609260004', NULL, 'HBT2609260002', 'Tiêu hủy', 'NV000003', 'NV000002', '2026-09-26 15:30:00', '2026-09-26 16:30:00', 'Đã thi hành', 'Tiêu hủy theo quy trình an toàn sinh học'),
    ('PAXL2610257001', 'CLKK261025007001', NULL, 'Điều chỉnh sổ sách giảm', 'NV000003', 'NV000002', '2026-10-25 13:00:00', '2026-10-25 14:00:00', 'Đã thi hành', 'Duyệt điều chỉnh giảm theo tỷ lệ hao hụt định mức'),
    ('PAXL2610257002', 'CLKK261025007002', NULL, 'Điều chỉnh sổ sách tăng', 'NV000003', 'NV000002', '2026-10-25 13:30:00', '2026-10-25 14:30:00', 'Đã thi hành', 'Duyệt điều chỉnh tăng khớp thẻ kho thực tế'),
    ('PAXL2610267003', NULL, 'HBT2610267001', 'Xuất trả nhà cung cấp', 'NV000003', 'NV000002', '2026-10-26 14:00:00', '2026-10-26 15:00:00', 'Đã thi hành', 'Đồng ý xuất trả nhà cung cấp thu hồi'),
    ('PAXL2610267004', NULL, 'HBT2610267002', 'Tiêu hủy', 'NV000003', 'NV000002', '2026-10-26 15:30:00', '2026-10-26 16:30:00', 'Đã thi hành', 'Tiêu hủy theo quy trình an toàn sinh học'),
    ('PAXL2611258001', 'CLKK261125008001', NULL, 'Điều chỉnh sổ sách giảm', 'NV000003', 'NV000002', '2026-11-25 13:00:00', '2026-11-25 14:00:00', 'Đã thi hành', 'Duyệt điều chỉnh giảm theo tỷ lệ hao hụt định mức'),
    ('PAXL2611258002', 'CLKK261125008002', NULL, 'Điều chỉnh sổ sách tăng', 'NV000003', 'NV000002', '2026-11-25 13:30:00', '2026-11-25 14:30:00', 'Đã thi hành', 'Duyệt điều chỉnh tăng khớp thẻ kho thực tế'),
    ('PAXL2611268003', NULL, 'HBT2611268001', 'Xuất trả nhà cung cấp', 'NV000003', 'NV000002', '2026-11-26 14:00:00', '2026-11-26 15:00:00', 'Đã thi hành', 'Đồng ý xuất trả nhà cung cấp thu hồi'),
    ('PAXL2611268004', NULL, 'HBT2611268002', 'Tiêu hủy', 'NV000003', 'NV000002', '2026-11-26 15:30:00', '2026-11-26 16:30:00', 'Đã thi hành', 'Tiêu hủy theo quy trình an toàn sinh học');

-- [37/38] PhieuDieuChinhTonKho | 17 dong
-- Đủ Tăng/Giảm/Hủy; chỉ DaThiHanh ảnh hưởng tồn
INSERT INTO `PhieuDieuChinhTonKho` (`maPhieuDieuChinh`, `maPhuongAn`, `maLoHang`, `maViTri`, `loaiDieuChinh`, `soLuongDieuChinh`, `maNhanVienThiHanh`, `ngayThiHanh`, `trangThai`, `ghiChu`) VALUES
  ('PDCTK2611090001', 'PAXL2611090001', 'LO2611020001', 'VT010301010005', 'Giảm', 20, 'NV000003', '2026-10-26 18:00:00', 'Đã thi hành', 'Phiếu điều chỉnh riceDecrease; chỉ DaThiHanh ghi sổ'),
  ('PDCTK2611090002', 'PAXL2611090002', 'LO2611010003', 'VT010202010004', 'Tăng', 10, 'NV000003', '2026-10-26 18:00:00', 'Đã thi hành', 'Phiếu điều chỉnh soyIncrease; chỉ DaThiHanh ghi sổ'),
  ('PDCTK2611090003', 'PAXL2611090009', 'LO2611020005', 'VT010101010043', 'Giảm', 1, 'NV000003', '2026-10-26 18:00:00', 'Đã hủy', 'Phiếu điều chỉnh canceledAdjust; chỉ DaThiHanh ghi sổ'),
  ('PDCTK2611090004', 'PAXL2611090004', 'LO2611010001', 'VT010101010001', 'Tăng', 10, 'NV000003', '2026-10-26 18:00:00', 'Đã hủy', 'Phiếu điều chỉnh tăng bị hủy do phương án xử lý bị từ chối'),
    ('PDCTK2611100001', 'PAXL2611100004', 'LO2611010003', 'VT010202010004', 'Giảm', 10, 'NV000003', '2026-10-27 18:30:00', 'Đã thi hành', 'Điều chỉnh giảm 10 kg cám gạo theo BBKK2611110001'),
    ('PDCTK2611100002', 'PAXL2611100005', 'LO2611010001', 'VT010102010080', 'Tăng', 10, 'NV000003', '2026-10-27 18:30:00', 'Đã thi hành', 'Điều chỉnh tăng 10 kg ngô hạt theo BBKK2611110004'),
    ('PDCTK2611100003', 'PAXL2611100002', 'LO2611020003', 'VT010000010013', 'Giảm', 15, 'NV000003', '2026-10-27 17:30:00', 'Đã hủy', 'Hủy phiếu điều chỉnh giảm do PAXL2611100002 bị từ chối phê duyệt'),
    ('PDCTK2607250001', 'PAXL2607250001', 'LO2607040001', 'VT010101010001', 'Giảm', 10, 'NV000003', '2026-07-25 15:00:00', 'Đã thi hành', 'Điều chỉnh giảm hao hụt định mức'),
    ('PDCTK2607250002', 'PAXL2607250002', 'LO2607040001', 'VT010301010005', 'Tăng', 10, 'NV000003', '2026-07-25 15:30:00', 'Đã thi hành', 'Điều chỉnh tăng khớp pallet'),
    ('PDCTK2608250001', 'PAXL2608250001', 'LO2608040001', 'VT010101010001', 'Giảm', 10, 'NV000003', '2026-08-25 15:00:00', 'Đã thi hành', 'Điều chỉnh giảm hao hụt định mức'),
    ('PDCTK2608250002', 'PAXL2608250002', 'LO2608040001', 'VT010301010005', 'Tăng', 10, 'NV000003', '2026-08-25 15:30:00', 'Đã thi hành', 'Điều chỉnh tăng khớp pallet'),
    ('PDCTK2609250001', 'PAXL2609250001', 'LO2609040001', 'VT010101010001', 'Giảm', 10, 'NV000003', '2026-09-25 15:00:00', 'Đã thi hành', 'Điều chỉnh giảm hao hụt định mức'),
    ('PDCTK2609250002', 'PAXL2609250002', 'LO2609040001', 'VT010301010005', 'Tăng', 10, 'NV000003', '2026-09-25 15:30:00', 'Đã thi hành', 'Điều chỉnh tăng khớp pallet'),
    ('PDCTK2610257001', 'PAXL2610257001', 'LO2610047001', 'VT010101010001', 'Giảm', 10, 'NV000003', '2026-10-25 15:00:00', 'Đã thi hành', 'Điều chỉnh giảm hao hụt định mức'),
    ('PDCTK2610257002', 'PAXL2610257002', 'LO2610047001', 'VT010301010005', 'Tăng', 10, 'NV000003', '2026-10-25 15:30:00', 'Đã thi hành', 'Điều chỉnh tăng khớp pallet'),
    ('PDCTK2611258001', 'PAXL2611258001', 'LO2611048001', 'VT010101010001', 'Giảm', 10, 'NV000003', '2026-11-25 15:00:00', 'Đã thi hành', 'Điều chỉnh giảm hao hụt định mức'),
    ('PDCTK2611258002', 'PAXL2611258002', 'LO2611048001', 'VT010301010005', 'Tăng', 10, 'NV000003', '2026-11-25 15:30:00', 'Đã thi hành', 'Điều chỉnh tăng khớp pallet');

-- [38/38] BienBanTraHang | 22 dong
-- Chờ/đã trả/NCC từ chối; ngày trả chỉ khi DaTraHang
INSERT INTO `BienBanTraHang` (`maBienBanTraHang`, `maLoHang`, `maPhieuGiao`, `soLuongTra`, `maNhanVienLap`, `ngayTraHang`, `lyDoTraHang`, `daiDienNhaCungCap`, `trangThai`) VALUES
  ('BBTH2611050001', 'LO2611040001', 'PG2611040001', 300, 'NV000007', '2026-10-22 15:00:00', 'Lô bị QC từ chối trước nhập; không giảm TonKho lần nữa', 'Đại diện NCC thử nghiệm', 'Đã trả hàng'),
  ('BBTH2611090001', 'LO2611010003', 'PG2611010001', 500, 'NV000007', '2026-10-26 15:00:00', 'Đã xuất kho trả NCC 10 bao: đối chiếu PXK XuatTraNCC', 'Đại diện NCC thử nghiệm', 'Đã trả hàng'),
  ('BBTH2611100001', 'LO2611020002', 'PG2611020001', 75, 'NV000007', NULL, 'Lập biên bản đề nghị trả 3 bao, chưa xuất', NULL, 'Chờ xuất trả'),
  ('BBTH2611100002', 'LO2611020001', 'PG2611020001', 40, 'NV000007', NULL, 'NCC chưa chấp thuận nguyên nhân trả', NULL, 'Bị từ chối nhận'),
  ('BBTH2611100003', 'LO2611020005', NULL, 25, 'NV000007', NULL, 'Chưa truy xuất chứng từ gốc, chờ đối chiếu phiếu giao', NULL, 'Chờ xuất trả'),
  ('BBTH2611100004', 'LO2611020003', 'PG2611020002', 50, 'NV000007', NULL, 'Hàng lỗi quy cách đang làm việc thủ tục trả NCC', 'Nguyễn Văn Đại Diện', 'Chờ xuất trả'),
  ('BBTH2611100005', 'LO2611020004', 'PG2611020002', 20, 'NV000007', NULL, 'Hủy yêu cầu trả hàng do nhà cung cấp đồng ý giảm trừ công nợ', NULL, 'Đã hủy'),
    ('BBTH2611100006', 'LO2611020002', 'PG2611020001', 50, 'NV000007', '2026-10-27 15:30:00', 'Đã xuất kho trả nhà cung cấp 50 kg bột mì lỗi quy cách', 'Nguyễn Văn Đại Diện NCC', 'Đã trả hàng'),
    ('BBTH2611100007', 'LO2611020002', 'PG2611020001', 30, 'NV000007', NULL, 'Lập biên bản chờ nhà cung cấp xác nhận phương án thu hồi', 'Trần Thị Giao Nhận NCC', 'Chờ xuất trả'),
    ('BBTH2611100008', 'LO2611010003', 'PG2611010001', 20, 'NV000007', NULL, 'Nhà cung cấp từ chối nhận lại do lỗi bảo quản phía kho khách hàng', NULL, 'Bị từ chối nhận'),
    ('BBTH2607280001', 'LO2607040001', 'PG2607040001', 20, 'NV000007', '2026-07-28 10:00:00', 'Rách vỡ bao bì được NCC đồng ý đổi mới', 'Đại diện nhà cung cấp tiếp nhận', 'Đã trả hàng'),
    ('BBTH2607290002', 'LO2607040001', 'PG2607040001', 20, 'NV000007', NULL, 'Rách vỡ bao bì được NCC đồng ý đổi mới', 'Đại diện nhà cung cấp tiếp nhận', 'Chờ xuất trả'),
    ('BBTH2608280001', 'LO2608040001', 'PG2608040001', 20, 'NV000007', '2026-08-28 10:00:00', 'Rách vỡ bao bì được NCC đồng ý đổi mới', 'Đại diện nhà cung cấp tiếp nhận', 'Đã trả hàng'),
    ('BBTH2608290002', 'LO2608040001', 'PG2608040001', 20, 'NV000007', NULL, 'Rách vỡ bao bì được NCC đồng ý đổi mới', 'Đại diện nhà cung cấp tiếp nhận', 'Chờ xuất trả'),
    ('BBTH2609280001', 'LO2609040001', 'PG2609040001', 20, 'NV000007', '2026-09-28 10:00:00', 'Rách vỡ bao bì được NCC đồng ý đổi mới', 'Đại diện nhà cung cấp tiếp nhận', 'Đã trả hàng'),
    ('BBTH2609290002', 'LO2609040001', 'PG2609040001', 20, 'NV000007', NULL, 'Rách vỡ bao bì được NCC đồng ý đổi mới', 'Đại diện nhà cung cấp tiếp nhận', 'Chờ xuất trả'),
    ('BBTH2610287001', 'LO2610047001', 'PG2610047001', 20, 'NV000007', '2026-10-28 10:00:00', 'Rách vỡ bao bì được NCC đồng ý đổi mới', 'Đại diện nhà cung cấp tiếp nhận', 'Đã trả hàng'),
    ('BBTH2610297002', 'LO2610047001', 'PG2610047001', 20, 'NV000007', NULL, 'Rách vỡ bao bì được NCC đồng ý đổi mới', 'Đại diện nhà cung cấp tiếp nhận', 'Chờ xuất trả'),
    ('BBTH2610307003', 'LO2610047001', 'PG2610047001', 20, 'NV000007', NULL, 'Rách vỡ bao bì được NCC đồng ý đổi mới', 'Đại diện nhà cung cấp tiếp nhận', 'Bị từ chối nhận'),
    ('BBTH2611288001', 'LO2611048001', 'PG2611048001', 20, 'NV000007', '2026-11-28 10:00:00', 'Rách vỡ bao bì được NCC đồng ý đổi mới', 'Đại diện nhà cung cấp tiếp nhận', 'Đã trả hàng'),
    ('BBTH2611298002', 'LO2611048001', 'PG2611048001', 20, 'NV000007', NULL, 'Rách vỡ bao bì được NCC đồng ý đổi mới', 'Đại diện nhà cung cấp tiếp nhận', 'Chờ xuất trả'),
    ('BBTH2611308003', 'LO2611048001', 'PG2611048001', 20, 'NV000007', NULL, 'Rách vỡ bao bì được NCC đồng ý đổi mới', 'Đại diện nhà cung cấp tiếp nhận', 'Bị từ chối nhận');


COMMIT;

-- ---------------------------------------------------------------------
-- [39-40] Pham vi vi tri + so sach dong bang cho cac bien ban kiem ke mau (UC24)
--   Dan xuat tu KetQuaKiemKe da seed de du lieu mau tu nhat quan (bien ban da ghi ket qua
--   thi phai co pham vi vi tri + snapshot tuong ung).
-- ---------------------------------------------------------------------
INSERT INTO `PhamViKiemKe` (`maBienBanKiemKe`, `maViTri`, `trangThaiKiemTra`, `maNhanVienKiemTra`, `thoiDiemKiemTra`)
SELECT q.`maBienBanKiemKe`, q.`maViTri`, 'Đã kiểm tra', MIN(q.`maNhanVienKiemKe`), MIN(b.`ngayBatDau`) + INTERVAL 2 HOUR
FROM `KetQuaKiemKe` q
JOIN `BienBanKiemKe` b ON b.`maBienBanKiemKe` = q.`maBienBanKiemKe`
GROUP BY q.`maBienBanKiemKe`, q.`maViTri`;

INSERT INTO `SnapshotTonKhoKiemKe` (`maBienBanKiemKe`, `maLoHang`, `maViTri`, `soLuongTon`, `soLuongDaGiu`)
SELECT q.`maBienBanKiemKe`, q.`maLoHang`, q.`maViTri`, q.`soLuongSoSach`,
       LEAST(COALESCE((SELECT t.`soLuongDaGiu` FROM `TonKho` t
                       WHERE t.`maLoHang` = q.`maLoHang` AND t.`maViTri` = q.`maViTri`), 0), q.`soLuongSoSach`)
FROM `KetQuaKiemKe` q
WHERE NOT EXISTS (SELECT 1 FROM `SnapshotTonKhoKiemKe` s
                  WHERE s.`maBienBanKiemKe` = q.`maBienBanKiemKe`
                    AND s.`maLoHang` = q.`maLoHang` AND s.`maViTri` = q.`maViTri`);

-- =====================================================================
-- DOI SOAT SAU IMPORT: Chay cac SELECT nay de kiem tra du lieu (READ-ONLY)
-- =====================================================================
SELECT COUNT(*) AS `so_bang_co_du_lieu`
FROM information_schema.tables
WHERE table_schema = DATABASE() AND table_type='BASE TABLE';

-- Bat buoc: 0 dong sai lech ton so cai - TonKho.
SELECT t.maLoHang, t.maViTri, t.soLuongTon,
       COALESCE(b.tongBienDong,0) AS tonTheoSoCai
FROM `TonKho` t
LEFT JOIN (
  SELECT maLoHang, maViTri, SUM(soLuongBienDong) AS tongBienDong
  FROM `LichSuBienDongTonKho` GROUP BY maLoHang,maViTri
) b ON b.maLoHang=t.maLoHang AND b.maViTri=t.maViTri
WHERE ABS(t.soLuongTon-COALESCE(b.tongBienDong,0)) > 0.000001;

-- Bat buoc: 0 dong sai lech giu cho - picking dang giu.
SELECT t.maLoHang, t.maViTri, t.soLuongDaGiu,
       COALESCE(d.tongDangGiu,0) AS giuTheoPicking
FROM `TonKho` t
LEFT JOIN (
  SELECT maLoHang, maViTri, SUM(soLuongDeXuat) AS tongDangGiu
  FROM `DeXuatLoHang` WHERE trangThai='Đã giữ chỗ'
  GROUP BY maLoHang,maViTri
) d ON d.maLoHang=t.maLoHang AND d.maViTri=t.maViTri
WHERE ABS(t.soLuongDaGiu-COALESCE(d.tongDangGiu,0)) > 0.000001;

-- Bat buoc: 0 dong vuot suc chua vi tri.
SELECT v.maViTri, v.tenViTri, v.sucChuaToiDa,
       SUM(t.soLuongTon) AS tongKhoiLuong
FROM `ViTriLuuTru` v JOIN `TonKho` t ON t.maViTri=v.maViTri
GROUP BY v.maViTri,v.tenViTri,v.sucChuaToiDa
HAVING SUM(t.soLuongTon)>v.sucChuaToiDa+0.000001;

-- #####################################################################
-- # PHẦN: thong-bao.sql
-- #####################################################################
-- FeedWare: bảng ThongBao (chuông thông báo) cho CSDL feed_wms.
-- Chạy SAU schema.sql và seed_data.sql:  mysql -u root < database/thong-bao.sql
USE `feed_wms`;
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS `ThongBao` (
  `maThongBao`  BIGINT       NOT NULL AUTO_INCREMENT,
  `maNhanVien`  VARCHAR(8)   NOT NULL COMMENT 'Người nhận',
  `tieuDe`      VARCHAR(150) NOT NULL,
  `noiDung`     VARCHAR(500) NULL,
  `duongDan`    VARCHAR(255) NULL COMMENT 'Route đích (xem routes/web.php), có thể kèm tham số',
  `loai`        VARCHAR(20)  NOT NULL DEFAULT 'info',
  `daDoc`       TINYINT(1)   NOT NULL DEFAULT 0,
  `thoiDiemTao` DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `thoiDiemDoc` DATETIME     NULL,
  PRIMARY KEY (`maThongBao`),
  CONSTRAINT `ck_ThongBao_1` CHECK (`loai` IN ('info','success','warning','danger')),
  CONSTRAINT `fk_ThongBao_1` FOREIGN KEY (`maNhanVien`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX `idx_ThongBao_nguoiNhan` (`maNhanVien`, `daDoc`, `thoiDiemTao`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Thông báo mẫu để thử chuông (thông báo thật do code gọi ThongBao::notifyUser / notifyRole)
INSERT INTO `ThongBao` (`maNhanVien`,`tieuDe`,`noiDung`,`duongDan`,`loai`,`daDoc`,`thoiDiemTao`,`thoiDiemDoc`) VALUES
('NV000001','Chào mừng đến với FeedWare','Bạn đang dùng tài khoản quản trị viên.','dashboard','success',0,NOW() - INTERVAL 2 MINUTE,NULL),
('NV000002','Báo cáo tồn kho đã sẵn sàng','Xem báo cáo tồn kho mới nhất.','bao-cao','info',0,NOW() - INTERVAL 1 HOUR,NULL),
('NV000004','Có lô hàng chờ xác nhận kết quả kiểm tra','Lô hàng đã có kết quả kiểm tra chất lượng.','chat-luong','warning',0,NOW() - INTERVAL 5 MINUTE,NULL),
('NV000004','Yêu cầu xuất kho chờ phê duyệt','Có yêu cầu xuất kho mới cần bạn duyệt.','xuat-kho/yeu-cau','info',0,NOW() - INTERVAL 40 MINUTE,NULL),
('NV000009','Có phiếu giao hàng chờ tiếp nhận','Nhà cung cấp đã gửi phiếu giao hàng mới.','tiep-nhan','info',0,NOW() - INTERVAL 10 MINUTE,NULL),
('NV000009','Yêu cầu xuất kho đã được duyệt','Bạn có thể lập phiếu xuất kho.','xuat-kho/yeu-cau','success',1,NOW() - INTERVAL 1 DAY,NOW() - INTERVAL 20 HOUR),
('NV000018','Có lô hàng cần kiểm tra chất lượng','Vui lòng ghi nhận kết quả kiểm tra.','chat-luong','warning',0,NOW() - INTERVAL 15 MINUTE,NULL);

-- Mỗi nhân viên đang làm việc mà chưa có thông báo nào sẽ có một thông báo chào mừng (chạy lại file này không tạo trùng)
INSERT INTO `ThongBao` (`maNhanVien`,`tieuDe`,`noiDung`,`duongDan`,`loai`,`daDoc`,`thoiDiemTao`)
SELECT n.`maNhanVien`, 'Chào mừng đến với FeedWare', 'Thông báo về công việc của bạn sẽ hiện ở đây.', 'dashboard', 'success', 0, NOW()
FROM `NhanVien` n
WHERE n.`trangThai` = 'Đang làm việc'
  AND NOT EXISTS (SELECT 1 FROM `ThongBao` t WHERE t.`maNhanVien` = n.`maNhanVien`);

-- #####################################################################
-- # PHẦN: MIGRATION (01 → 17)
-- #####################################################################
USE `feed_wms`;
SET NAMES utf8mb4;

-- ---------------------------------------------------------------------
-- [1] 20261130_01_phancongkho.sql
-- ---------------------------------------------------------------------
-- =====================================================================
-- FeedWare - Migration 2026-11-30/01: bảng phân công kho (D-19/C-2)
-- Chạy trên CSDL đích: mysql -u root <db> < 20261130_01_phancongkho.sql
-- Additive, an toàn khi chạy lại (CREATE TABLE IF NOT EXISTS).
-- =====================================================================
CREATE TABLE IF NOT EXISTS `PhanCongKho` (
  `maPhanCong` BIGINT NOT NULL AUTO_INCREMENT,
  `maNhanVien` VARCHAR(8) NOT NULL,
  `maKho` VARCHAR(7) NOT NULL,
  `tuNgay` DATE NULL,
  `denNgay` DATE NULL,
  `trangThai` NVARCHAR(15) NOT NULL DEFAULT 'Đang hiệu lực',
  `ngayTao` DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`maPhanCong`),
  CONSTRAINT `uq_PhanCongKho_1` UNIQUE (`maNhanVien`, `maKho`),
  CONSTRAINT `ck_PhanCongKho_1` CHECK (`trangThai` IN ('Đang hiệu lực', 'Đã kết thúc')),
  CONSTRAINT `ck_PhanCongKho_2` CHECK (`denNgay` IS NULL OR `tuNgay` IS NULL OR `denNgay` >= `tuNgay`),
  CONSTRAINT `fk_PhanCongKho_1` FOREIGN KEY (`maNhanVien`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  CONSTRAINT `fk_PhanCongKho_2` FOREIGN KEY (`maKho`) REFERENCES `Kho`(`maKho`) ON DELETE RESTRICT ON UPDATE RESTRICT,
  INDEX `idx_PhanCongKho_kho` (`maKho`, `trangThai`),
  INDEX `idx_PhanCongKho_nv` (`maNhanVien`, `trangThai`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ---------------------------------------------------------------------
-- [2] 20261130_02_ycxk_kho.sql
-- ---------------------------------------------------------------------
-- =====================================================================
-- FeedWare - Migration 2026-11-30/02: kho trên yêu cầu xuất kho (D-20/C-5)
-- Chạy trên CSDL đích: mysql -u root <db> < 20261130_02_ycxk_kho.sql
-- Additive: cột NULL, không làm hỏng dữ liệu cũ. FK chỉ thêm một lần.
-- =====================================================================
ALTER TABLE `PhieuYeuCauXuatKho`
  ADD COLUMN IF NOT EXISTS `maKho` VARCHAR(7) NULL AFTER `maNhanVienLap`,
  ADD INDEX IF NOT EXISTS `idx_PYCXK_kho_tt` (`maKho`, `trangThai`, `ngayYeuCau`);

ALTER TABLE `PhieuYeuCauXuatKho`
  ADD CONSTRAINT `fk_PhieuYeuCauXuatKh_5`
  FOREIGN KEY (`maKho`) REFERENCES `Kho`(`maKho`) ON DELETE RESTRICT ON UPDATE RESTRICT;

-- ---------------------------------------------------------------------
-- [3] 20261130_03_chungtu_khonhan.sql
-- ---------------------------------------------------------------------
-- =====================================================================
-- FeedWare - Migration 2026-11-30/03: kho nhận trên chứng từ (D-22/C-3)
-- Chạy trên CSDL đích: mysql -u root <db> < 20261130_03_chungtu_khonhan.sql
-- Additive: cột NULL; FK chỉ thêm một lần.
-- =====================================================================
ALTER TABLE `PhieuGiaoNCC`
  ADD COLUMN IF NOT EXISTS `maKhoNhan` VARCHAR(7) NULL AFTER `maNCC`,
  ADD INDEX IF NOT EXISTS `idx_PhieuGiaoNCC_kho` (`maKhoNhan`, `trangThai`);

ALTER TABLE `PhieuGiaoNCC`
  ADD CONSTRAINT `fk_PhieuGiaoNCC_2`
  FOREIGN KEY (`maKhoNhan`) REFERENCES `Kho`(`maKho`) ON DELETE RESTRICT ON UPDATE RESTRICT;

ALTER TABLE `PhieuYeuCauNhapKho`
  ADD COLUMN IF NOT EXISTS `maKhoNhan` VARCHAR(7) NULL AFTER `maXuong`,
  ADD INDEX IF NOT EXISTS `idx_PYCNK_khonhan` (`maKhoNhan`, `trangThai`);

ALTER TABLE `PhieuYeuCauNhapKho`
  ADD CONSTRAINT `fk_PhieuYeuCauNhapKh_4`
  FOREIGN KEY (`maKhoNhan`) REFERENCES `Kho`(`maKho`) ON DELETE RESTRICT ON UPDATE RESTRICT;

-- ---------------------------------------------------------------------
-- [4] 20261130_04_tonkho_cachly.sql
-- ---------------------------------------------------------------------
-- =====================================================================
-- FeedWare - Migration 2026-11-30/04: số lượng cách ly hàng bất thường (C-1/D-23)
-- Chạy trên CSDL đích: mysql -u root <db> < 20261130_04_tonkho_cachly.sql
-- Additive: mặc định 0, không đổi tồn vật lý. CHECK chỉ thêm một lần.
-- Công thức khả dụng: soLuongTon - soLuongCachLy (C-6: không dùng soLuongDaGiu).
-- =====================================================================
ALTER TABLE `TonKho`
  ADD COLUMN IF NOT EXISTS `soLuongCachLy` DOUBLE NOT NULL DEFAULT 0 AFTER `soLuongDaGiu`;

ALTER TABLE `TonKho`
  ADD CONSTRAINT `ck_TonKho_4`
  CHECK (`soLuongCachLy` >= 0 AND `soLuongTon` >= `soLuongCachLy`);

-- ---------------------------------------------------------------------
-- [5] 20261130_05_backfill_ycxk_kho.sql
-- ---------------------------------------------------------------------
-- =====================================================================
-- FeedWare - Dữ liệu 2026-11-30/05: backfill kho cho YCXK (C-5) + báo cáo giữ chỗ (Q-C6/G-1)
-- Chạy SAU các migration 01-04, trên CSDL đích.
-- Nguyên tắc:
--   * Chỉ gán kho khi bằng chứng dữ liệu cho DUY NHẤT một kho.
--   * Phiếu không xác định được kho giữ NULL (chờ xác nhận); KHÔNG tự gán.
--   * KHÔNG chuyển đổi dữ liệu giữ chỗ (G-1): chỉ báo cáo để đối soát.
-- =====================================================================
SET NAMES utf8mb4;

START TRANSACTION;

-- (1) Từ phiếu xuất đã lập (mỗi yêu cầu chỉ một kho)
UPDATE `PhieuYeuCauXuatKho` y
JOIN (
    SELECT `maYeuCauXuat`, MIN(`maKho`) AS k, COUNT(DISTINCT `maKho`) AS c
    FROM `PhieuXuatKho`
    GROUP BY `maYeuCauXuat`
) x ON x.maYeuCauXuat = y.maYeuCauXuat
SET y.maKho = x.k
WHERE y.maKho IS NULL AND x.c = 1;

-- (2) Từ vị trí đã đề xuất/giữ chỗ (chỉ khi tất cả vị trí thuộc cùng một kho)
UPDATE `PhieuYeuCauXuatKho` y
JOIN (
    SELECT d.`maYeuCauXuat`, MIN(kv.`maKho`) AS k, COUNT(DISTINCT kv.`maKho`) AS c
    FROM `DeXuatLoHang` d
    JOIN `ViTriLuuTru` vt ON vt.`maViTri` = d.`maViTri`
    JOIN `KhuVuc` kv ON kv.`maKhuVuc` = vt.`maKhuVuc`
    GROUP BY d.`maYeuCauXuat`
) x ON x.maYeuCauXuat = y.maYeuCauXuat
SET y.maKho = x.k
WHERE y.maKho IS NULL AND x.c = 1;

COMMIT;

-- Báo cáo sau backfill (đọc, không sửa)
SELECT 'YCXK_TOTAL' AS chiTieu, COUNT(*) AS giaTri FROM `PhieuYeuCauXuatKho`
UNION ALL
SELECT 'YCXK_CHUA_XAC_DINH_KHO', COUNT(*) FROM `PhieuYeuCauXuatKho` WHERE `maKho` IS NULL
UNION ALL
SELECT 'TONKHO_SO_LUONG_DA_GIU', COALESCE(SUM(`soLuongDaGiu`), 0) FROM `TonKho`
UNION ALL
SELECT 'DEXUATLOHANG_DANG_GIU', COUNT(*) FROM `DeXuatLoHang` WHERE `trangThai` = 'Đã giữ chỗ';

-- ---------------------------------------------------------------------
-- [6] 20261130_06_backfill_ycxk_theo_loai_hang.sql
-- ---------------------------------------------------------------------
-- =====================================================================
-- FeedWare - Dữ liệu 2026-11-30/06: bổ sung kho còn thiếu cho YCXK theo loại hàng
-- Chạy sau migration 02 + 05. Chỉ gán khi tất cả dòng hàng của yêu cầu
-- ánh xạ tới DUY NHẤT một kho đang hoạt động theo Kho.loaiKho = HangHoa.loaiHangHoa.
-- Phiếu vẫn không xác định được kho giữ NULL (chờ xác nhận), KHÔNG tự gán.
-- Client khuyến nghị: --default-character-set=utf8 (cột NVARCHAR dùng utf8 3-byte).
-- =====================================================================
SET NAMES utf8;

START TRANSACTION;

UPDATE `PhieuYeuCauXuatKho` y
JOIN (
    SELECT ct.`maYeuCauXuat`, MIN(k.`maKho`) AS k, COUNT(DISTINCT k.`maKho`) AS c
    FROM `ChiTietYeuCauXuatKho` ct
    JOIN `HangHoa` h ON h.`maHangHoa` = ct.`maHangHoa`
    JOIN `Kho` k ON k.`loaiKho` = h.`loaiHangHoa` AND k.`trangThai` = 'Đang hoạt động'
    GROUP BY ct.`maYeuCauXuat`
) x ON x.maYeuCauXuat = y.maYeuCauXuat
SET y.maKho = x.k
WHERE y.maKho IS NULL AND x.c = 1;

COMMIT;

SELECT 'YCXK_CHUA_XAC_DINH_KHO' AS chiTieu, COUNT(*) AS giaTri
FROM `PhieuYeuCauXuatKho` WHERE `maKho` IS NULL;

-- ---------------------------------------------------------------------
-- [7] 20261130_07_giai_phong_giu_cho.sql
-- ---------------------------------------------------------------------
-- =====================================================================
-- 20261130_07_giai_phong_giu_cho.sql
-- Q5 (lựa chọn C) + C-6: bỏ cơ chế giữ chỗ; đưa phần đang giữ chỗ về luồng
-- gán vị trí (UC16) để chọn vị trí hoặc xử lý tiếp.
--
-- Phạm vi:
--  1) Các dòng DeXuatLoHang đang ở trạng thái 'Đã giữ chỗ' -> 'Đã giải phóng'.
--  2) Giảm TonKho.soLuongDaGiu tương ứng ĐÚNG số lượng của các dòng đó
--     (không âm, không vượt quá giá trị hiện có).
--  3) Dòng giữ chỗ KHÔNG đối soát được (không khớp lô/vị trí) -> GIỮ NGUYÊN
--     theo G-1, chỉ báo cáo để đối soát thủ công.
--
-- Chạy sau migration 01–06. Client khuyến nghị: --default-character-set=utf8
-- =====================================================================
SET NAMES utf8;

START TRANSACTION;

-- (0) Ảnh chụp trước khi chuyển đổi
SELECT 'TRUOC - DeXuatLoHang giu cho' AS buoc, COUNT(*) AS soDong,
       IFNULL(SUM(soLuongDeXuat - soLuongThucLay), 0) AS khoiLuong
FROM `DeXuatLoHang` WHERE `trangThai` = 'Đã giữ chỗ';

SELECT 'TRUOC - TonKho.soLuongDaGiu' AS buoc, COUNT(*) AS soDong,
       IFNULL(SUM(`soLuongDaGiu`), 0) AS khoiLuong
FROM `TonKho` WHERE `soLuongDaGiu` > 0;

-- (1) Giải phóng giữ chỗ trên TonKho theo đúng dòng đề xuất đang giữ
UPDATE `TonKho` t
JOIN (
    SELECT `maLoHang`, `maViTri`, SUM(`soLuongDeXuat` - `soLuongThucLay`) AS giu
    FROM `DeXuatLoHang`
    WHERE `trangThai` = 'Đã giữ chỗ'
    GROUP BY `maLoHang`, `maViTri`
) d ON d.`maLoHang` = t.`maLoHang` AND d.`maViTri` = t.`maViTri`
SET t.`soLuongDaGiu` = GREATEST(0, t.`soLuongDaGiu` - d.giu),
    t.`ngayCapNhatCuoi` = NOW()
WHERE t.`soLuongDaGiu` > 0;

-- (2) Đánh dấu đề xuất đã giải phóng (hàng trở lại trạng thái chờ gán vị trí)
UPDATE `DeXuatLoHang`
SET `trangThai` = 'Đã giải phóng'
WHERE `trangThai` = 'Đã giữ chỗ';

COMMIT;

-- (3) Báo cáo sau chuyển đổi + danh sách cần đối soát thủ công (G-1)
SELECT 'SAU - TonKho.soLuongDaGiu' AS buoc, COUNT(*) AS soDong,
       IFNULL(SUM(`soLuongDaGiu`), 0) AS khoiLuong
FROM `TonKho` WHERE `soLuongDaGiu` > 0;

SELECT t.`maLoHang`, t.`maViTri`, t.`soLuongTon`, t.`soLuongDaGiu`
FROM `TonKho` t
WHERE t.`soLuongDaGiu` > 0
ORDER BY t.`maLoHang`, t.`maViTri`;

-- ---------------------------------------------------------------------
-- [8] 20261130_08_backfill_cach_ly.sql
-- ---------------------------------------------------------------------
-- =====================================================================
-- 20261130_08_backfill_cach_ly.sql
-- D-23/C-1: đồng bộ TonKho.soLuongCachLy với các bản ghi hàng bất thường
-- đang mở (Đang cách ly / Đang xử lý). Idempotent (dùng GREATEST + LEAST).
-- =====================================================================
SET NAMES utf8;

START TRANSACTION;

SELECT 'TRUOC - cach ly' AS buoc, COUNT(*) AS soDong, IFNULL(SUM(soLuongCachLy), 0) AS khoiLuong
FROM `TonKho` WHERE `soLuongCachLy` > 0;

UPDATE `TonKho` t
JOIN (
    SELECT `maLoHang`, `maViTri`, SUM(`soLuong`) AS sl
    FROM `HangBatThuong`
    WHERE `trangThai` IN ('Đang cách ly', 'Đang xử lý')
    GROUP BY `maLoHang`, `maViTri`
) h ON h.`maLoHang` = t.`maLoHang` AND h.`maViTri` = t.`maViTri`
SET t.`soLuongCachLy` = LEAST(t.`soLuongTon`, GREATEST(t.`soLuongCachLy`, h.sl)),
    t.`ngayCapNhatCuoi` = NOW();

COMMIT;

SELECT 'SAU - cach ly' AS buoc, COUNT(*) AS soDong, IFNULL(SUM(soLuongCachLy), 0) AS khoiLuong
FROM `TonKho` WHERE `soLuongCachLy` > 0;

SELECT t.`maLoHang`, t.`maViTri`, t.`soLuongTon`, t.`soLuongCachLy`
FROM `TonKho` t WHERE t.`soLuongCachLy` > 0 ORDER BY t.`maLoHang`, t.`maViTri`;

-- ---------------------------------------------------------------------
-- [9] 20261130_09_phieuxuat_pheduyet.sql
-- ---------------------------------------------------------------------
-- =====================================================================
-- 20261130_09_phieuxuat_pheduyet.sql
-- Batch 3F: phiếu xuất kho do Quản lý kho lập phải được Ban giám đốc duyệt.
--  - Mở rộng trạng thái phiếu xuất: thêm 'Chờ duyệt'.
--  - Bổ sung người duyệt / thời điểm duyệt để truy vết.
--  - Trừ tồn kho CHỈ xảy ra khi BGĐ duyệt (code xử lý ở PhieuXuatKho::approveDraft).
-- Idempotent ở mức: chạy 1 lần cho mỗi CSDL.
-- =====================================================================
SET NAMES utf8;

START TRANSACTION;

-- (1) Người duyệt / thời điểm duyệt (idempotent)
ALTER TABLE `PhieuXuatKho`
    ADD COLUMN IF NOT EXISTS `maNhanVienDuyet` VARCHAR(8) NULL AFTER `maNhanVienThuKho`,
    ADD COLUMN IF NOT EXISTS `ngayDuyet` DATETIME NULL AFTER `ngayXuatKho`;

ALTER TABLE `PhieuXuatKho` DROP FOREIGN KEY IF EXISTS `fk_PhieuXuatKho_4`;
ALTER TABLE `PhieuXuatKho`
    ADD CONSTRAINT `fk_PhieuXuatKho_4` FOREIGN KEY (`maNhanVienDuyet`) REFERENCES `NhanVien`(`maNhanVien`) ON DELETE RESTRICT ON UPDATE RESTRICT;

-- (2) Mở rộng trạng thái (idempotent)
ALTER TABLE `PhieuXuatKho` DROP CONSTRAINT IF EXISTS `ck_PhieuXuatKho_2`;
ALTER TABLE `PhieuXuatKho` DROP CONSTRAINT IF EXISTS `ck_PhieuXuatKho_3`;

ALTER TABLE `PhieuXuatKho`
    ADD CONSTRAINT `ck_PhieuXuatKho_2` CHECK (trangThai IN ('Chờ duyệt', 'Đang bốc hàng', 'Đã xuất kho', 'Đã hủy')),
    ADD CONSTRAINT `ck_PhieuXuatKho_3` CHECK (
        (trangThai = 'Đã xuất kho' AND ngayXuatKho IS NOT NULL)
        OR (trangThai IN ('Chờ duyệt', 'Đang bốc hàng', 'Đã hủy') AND ngayXuatKho IS NULL)
    );

COMMIT;

SELECT COLUMN_NAME, COLUMN_TYPE, IS_NULLABLE
FROM information_schema.COLUMNS
WHERE TABLE_SCHEMA = DATABASE() AND TABLE_NAME = 'PhieuXuatKho'
ORDER BY ORDINAL_POSITION;

SELECT CHECK_CLAUSE FROM information_schema.CHECK_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = DATABASE() AND TABLE_NAME = 'PhieuXuatKho';

-- ---------------------------------------------------------------------
-- [10] 20261130_10_backfill_phancong_qc.sql
-- ---------------------------------------------------------------------
-- =====================================================================
-- 20261130_10_backfill_phancong_qc.sql
-- D-19/C-2: khởi tạo phân công QC–kho từ BẰNG CHỨNG lịch sử kiểm định.
--
-- Nguồn bằng chứng: BienBanKiemDinhChatLuong.maNhanVienQC + maLoHang
--                    → TonKho (lô hiện đang lưu ở kho nào).
-- Chỉ tạo phân công cho nhân viên QC đang làm việc, và chỉ khi chưa có phân công trùng.
-- QC không có bằng chứng nào sẽ KHÔNG được tự gán kho (chờ quản trị phân công).
-- Idempotent: chạy lại không tạo trùng (UNIQUE + NOT EXISTS).
-- =====================================================================
SET NAMES utf8;

START TRANSACTION;

-- (0) Ảnh chụp trước
SELECT 'QC dang lam viec' AS buoc, COUNT(*) AS soNguoi
FROM `NhanVien` WHERE `vaiTro` = 'Nhân viên QC' AND `trangThai` = 'Đang làm việc';

SELECT 'PhanCong truoc' AS buoc, COUNT(*) AS soDong FROM `PhanCongKho`;

-- (1) Tạo phân công theo bằng chứng
INSERT INTO `PhanCongKho` (`maNhanVien`, `maKho`, `trangThai`)
SELECT e.`maNhanVien`, e.`maKho`, 'Đang hiệu lực'
FROM (
    SELECT DISTINCT bb.`maNhanVienQC` AS maNhanVien, kv.`maKho` AS maKho
    FROM `BienBanKiemDinhChatLuong` bb
    JOIN `TonKho` tk ON tk.`maLoHang` = bb.`maLoHang`
    JOIN `ViTriLuuTru` v ON v.`maViTri` = tk.`maViTri`
    JOIN `KhuVuc` kv ON kv.`maKhuVuc` = v.`maKhuVuc`
    JOIN `NhanVien` n ON n.`maNhanVien` = bb.`maNhanVienQC`
    WHERE n.`vaiTro` = 'Nhân viên QC' AND n.`trangThai` = 'Đang làm việc'
) e
WHERE NOT EXISTS (
    SELECT 1 FROM `PhanCongKho` pc
    WHERE pc.`maNhanVien` = e.`maNhanVien` AND pc.`maKho` = e.`maKho`
);

COMMIT;

-- (2) Báo cáo sau khi tạo
SELECT 'PhanCong sau' AS buoc, COUNT(*) AS soDong FROM `PhanCongKho`;

SELECT pc.`maNhanVien`, n.`hoTen`, pc.`maKho`, k.`tenKho`, pc.`trangThai`
FROM `PhanCongKho` pc
JOIN `NhanVien` n ON n.`maNhanVien` = pc.`maNhanVien`
JOIN `Kho` k ON k.`maKho` = pc.`maKho`
ORDER BY pc.`maNhanVien`, pc.`maKho`;

-- (3) QC chưa được phân công kho nào (cần quản trị xử lý)
SELECT n.`maNhanVien`, n.`hoTen` AS qc_chua_phan_cong
FROM `NhanVien` n
WHERE n.`vaiTro` = 'Nhân viên QC' AND n.`trangThai` = 'Đang làm việc'
  AND NOT EXISTS (
      SELECT 1 FROM `PhanCongKho` pc
      WHERE pc.`maNhanVien` = n.`maNhanVien` AND pc.`trangThai` = 'Đang hiệu lực'
  );

-- ---------------------------------------------------------------------
-- [11] 20261130_11_backfill_khonhan_chungtu.sql
-- ---------------------------------------------------------------------
-- =====================================================================
-- 20261130_11_backfill_khonhan_chungtu.sql
-- D-22/C-3: mỗi chứng từ nhập phải thuộc MỘT kho nhận.
-- Backfill theo bằng chứng:
--   1) Phiếu giao NCC: kho của vị trí tiếp nhận tạm đã dùng trong PhieuTiepNhan.
--      Chỉ nhận khi tất cả phiếu tiếp nhận của chứng từ cùng một kho.
--   2) Yêu cầu nhập từ xưởng: suy ra khi toàn bộ dòng hàng ánh xạ duy nhất một kho
--      đang hoạt động theo Kho.loaiKho = HangHoa.loaiHangHoa.
-- Không xác định được -> giữ NULL (chờ Quản trị viên/Quản lý kho chỉ định trên giao diện).
-- Idempotent: chỉ cập nhật khi maKhoNhan đang NULL.
-- =====================================================================
SET NAMES utf8;

START TRANSACTION;

SELECT 'TRUOC - PG chua chi dinh' AS buoc, COUNT(*) AS soDong
FROM `PhieuGiaoNCC` WHERE `maKhoNhan` IS NULL;
SELECT 'TRUOC - YCNK chua chi dinh' AS buoc, COUNT(*) AS soDong
FROM `PhieuYeuCauNhapKho` WHERE `maKhoNhan` IS NULL;

-- (1) Phiếu giao NCC theo vị trí tiếp nhận tạm
UPDATE `PhieuGiaoNCC` pg
JOIN (
    SELECT pt.`maPhieuGiao`, MIN(kv.`maKho`) AS k, COUNT(DISTINCT kv.`maKho`) AS c
    FROM `PhieuTiepNhan` pt
    JOIN `ViTriLuuTru` vt ON vt.`maViTri` = pt.`maViTriTam`
    JOIN `KhuVuc` kv ON kv.`maKhuVuc` = vt.`maKhuVuc`
    WHERE pt.`maPhieuGiao` IS NOT NULL
    GROUP BY pt.`maPhieuGiao`
) e ON e.`maPhieuGiao` = pg.`maPhieuGiao`
SET pg.`maKhoNhan` = e.k
WHERE pg.`maKhoNhan` IS NULL AND e.c = 1;

-- (2) Yêu cầu nhập từ xưởng theo nhóm hàng ánh xạ duy nhất một kho
UPDATE `PhieuYeuCauNhapKho` y
JOIN (
    SELECT ct.`maYeuCauNhap`, MIN(k.`maKho`) AS k, COUNT(DISTINCT k.`maKho`) AS c
    FROM `ChiTietYeuCauNhapKho` ct
    JOIN `HangHoa` h ON h.`maHangHoa` = ct.`maHangHoa`
    JOIN `Kho` k ON k.`loaiKho` = h.`loaiHangHoa` AND k.`trangThai` = 'Đang hoạt động'
    GROUP BY ct.`maYeuCauNhap`
) x ON x.`maYeuCauNhap` = y.`maYeuCauNhap`
SET y.`maKhoNhan` = x.k
WHERE y.`maKhoNhan` IS NULL AND x.c = 1;

COMMIT;

SELECT 'SAU - PG chua chi dinh' AS buoc, COUNT(*) AS soDong
FROM `PhieuGiaoNCC` WHERE `maKhoNhan` IS NULL;
SELECT 'SAU - YCNK chua chi dinh' AS buoc, COUNT(*) AS soDong
FROM `PhieuYeuCauNhapKho` WHERE `maKhoNhan` IS NULL;

-- ---------------------------------------------------------------------
-- [12] 20261130_12_doi_soat_dieu_chuyen_thieu_dich.sql
-- ---------------------------------------------------------------------
-- =====================================================================
-- 20261130_12_doi_soat_dieu_chuyen_thieu_dich.sql
-- Đối soát sổ cái ↔ số dư tồn kho (R-01 trong SYSTEM_TEST_REPORT).
--
-- Trường hợp phát hiện: phiếu điều chuyển 'Đã hoàn tất' nhưng
--   - vị trí ĐÍCH không có dòng TonKho (hàng "mất" khỏi hệ thống),
--   - sổ cái đã ghi 'Điều chuyển đi' ở nguồn,
--   - TonKho nguồn vẫn giữ nguyên số cũ (cao hơn số dư sổ cái).
--
-- Cách xử lý (bảo toàn tổng tồn):
--   1) Tạo dòng TonKho tại vị trí đích = số lượng thực chuyển.
--   2) Ghi bút toán 'Điều chuyển đến' tại đích.
--   3) Đưa TonKho nguồn về đúng số dư cuối sổ cái (chỉ hạ xuống, không tự tăng).
-- Idempotent: các bước đều có điều kiện (chỉ áp dụng khi còn thiếu/lệch).
-- =====================================================================
SET NAMES utf8;

START TRANSACTION;

-- (0) Ảnh chụp trước
SELECT 'TRUOC - tong ton' AS buoc, IFNULL(SUM(soLuongTon), 0) AS khoiLuong FROM `TonKho`;
SELECT 'TRUOC - phieu thieu dich' AS buoc, COUNT(*) AS soPhieu
FROM `PhieuDieuChuyen` p
LEFT JOIN `TonKho` t ON t.`maLoHang` = p.`maLoHang` AND t.`maViTri` = p.`maViTriDich`
WHERE p.`trangThai` = 'Đã hoàn tất' AND t.`maTonKho` IS NULL;

-- (1) Danh sách phiếu cần bổ sung tồn đích (kèm số dư sổ cái đã có tại đích)
DROP TEMPORARY TABLE IF EXISTS tmp_pdc_fix;
CREATE TEMPORARY TABLE tmp_pdc_fix AS
SELECT p.`maPhieuDieuChuyen`, p.`maLoHang`, p.`maViTriDich`,
       COALESCE(p.`soLuongThucChuyen`, p.`soLuongDuKien`) AS soLuong,
       COALESCE(p.`maNhanVienThucHien`, p.`maNhanVienDuyet`, p.`maNhanVienYeuCau`) AS maNhanVien,
       (SELECT COUNT(*) FROM `LichSuBienDongTonKho` l
         WHERE l.`maLoHang` = p.`maLoHang` AND l.`maViTri` = p.`maViTriDich`) AS soButToanDich,
       IFNULL((SELECT SUM(l.`soLuongBienDong`) FROM `LichSuBienDongTonKho` l
               WHERE l.`maLoHang` = p.`maLoHang` AND l.`maViTri` = p.`maViTriDich`), 0) AS soDuDich
FROM `PhieuDieuChuyen` p
LEFT JOIN `TonKho` t ON t.`maLoHang` = p.`maLoHang` AND t.`maViTri` = p.`maViTriDich`
WHERE p.`trangThai` = 'Đã hoàn tất' AND t.`maTonKho` IS NULL;

-- (2) Tạo dòng tồn kho tại vị trí đích.
--     Nếu đích ĐÃ có bút toán nhận hàng thì dùng đúng số dư sổ cái (không ghi trùng).
INSERT INTO `TonKho` (`maLoHang`, `maViTri`, `soLuongTon`, `soLuongDaGiu`, `soLuongCachLy`)
SELECT f.`maLoHang`, f.`maViTriDich`,
       CASE WHEN f.soButToanDich > 0 AND f.soDuDich > 0 THEN f.soDuDich ELSE f.soLuong END,
       0, 0
FROM tmp_pdc_fix f;

-- (3) Chỉ ghi bút toán 'Điều chuyển đến' khi đích CHƯA có bút toán nào
SET @prefix := CONCAT('BDTK', DATE_FORMAT(CURDATE(), '%y%m%d'));
SET @base := (
    SELECT IFNULL(CAST(RIGHT(MAX(`maBienDong`), 6) AS UNSIGNED), 0)
    FROM `LichSuBienDongTonKho` WHERE `maBienDong` LIKE CONCAT(@prefix, '%')
);

INSERT INTO `LichSuBienDongTonKho`
    (`maBienDong`, `maLoHang`, `maViTri`, `loaiGiaoDich`, `soLuongBienDong`,
     `soLuongTonTruoc`, `soLuongTonSau`, `maChungTuLienQuan`, `maNhanVienThucHien`, `ghiChu`)
SELECT CONCAT(@prefix, LPAD((@base := @base + 1), 6, '0')),
       f.`maLoHang`, f.`maViTriDich`, 'Điều chuyển đến', f.soLuong, 0, f.soLuong,
       f.`maPhieuDieuChuyen`, f.maNhanVien,
       CONCAT('Đối soát: hoàn tất bút toán nhận hàng điều chuyển ', f.`maPhieuDieuChuyen`)
FROM tmp_pdc_fix f
WHERE f.soButToanDich = 0;

-- (4) Đưa TonKho nguồn về đúng số dư sổ cái (chỉ khi tồn đang CAO hơn sổ cái)
UPDATE `TonKho` t
JOIN (
    SELECT `maLoHang`, `maViTri`, SUM(`soLuongBienDong`) AS soDu
    FROM `LichSuBienDongTonKho`
    GROUP BY `maLoHang`, `maViTri`
) l ON l.`maLoHang` = t.`maLoHang` AND l.`maViTri` = t.`maViTri`
SET t.`soLuongTon` = GREATEST(t.`soLuongCachLy`, l.soDu),
    t.`ngayCapNhatCuoi` = NOW()
WHERE t.`soLuongTon` - l.soDu > 0.0001;

DROP TEMPORARY TABLE IF EXISTS tmp_pdc_fix;

COMMIT;

-- (5) Kiểm tra sau xử lý
SELECT 'SAU - tong ton' AS buoc, IFNULL(SUM(soLuongTon), 0) AS khoiLuong FROM `TonKho`;
SELECT 'SAU - phieu thieu dich' AS buoc, COUNT(*) AS soPhieu
FROM `PhieuDieuChuyen` p
LEFT JOIN `TonKho` t ON t.`maLoHang` = p.`maLoHang` AND t.`maViTri` = p.`maViTriDich`
WHERE p.`trangThai` = 'Đã hoàn tất' AND t.`maTonKho` IS NULL;
SELECT 'SAU - dong lech so cai' AS buoc, COUNT(*) AS soDong
FROM (
    SELECT t.`maLoHang`, t.`maViTri`, t.`soLuongTon`,
           IFNULL((SELECT SUM(l.`soLuongBienDong`) FROM `LichSuBienDongTonKho` l
                   WHERE l.`maLoHang` = t.`maLoHang` AND l.`maViTri` = t.`maViTri`), 0) AS soDu
    FROM `TonKho` t
) x WHERE ABS(x.`soLuongTon` - x.soDu) > 0.0001;

-- ---------------------------------------------------------------------
-- [13] 20261130_13_tieuchi_5nhom.sql
-- ---------------------------------------------------------------------
-- =====================================================================
-- 20261130_13_tieuchi_5nhom.sql  (G-02)
-- Mở rộng tiêu chí kiểm tra chất lượng cho đủ 5 nhóm hàng.
--   * Bán thành phẩm lưu tại kho nguyên liệu (Q6/Q17) — không tạo kho BTP riêng.
--   * Chỉ mở CHECK và BỔ SUNG tiêu chí; không sửa/xoá tiêu chí hiện có.
-- Idempotent: DROP IF EXISTS + INSERT ... WHERE NOT EXISTS.
-- =====================================================================
SET NAMES utf8;

START TRANSACTION;

-- (1) Mở rộng CHECK loaiHangHoa của TieuChiKiemTra
ALTER TABLE `TieuChiKiemTra` DROP CONSTRAINT IF EXISTS `ck_TieuChiKiemTra_3`;
ALTER TABLE `TieuChiKiemTra`
    ADD CONSTRAINT `ck_TieuChiKiemTra_3` CHECK (
        `loaiHangHoa` IN ('Nguyên liệu', 'Thành phẩm', 'Phụ gia', 'Bao bì', 'Bán thành phẩm', 'Chung')
    );

-- (2) Tiêu chí QC cho BAO BÌ
INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900101', 'Kích thước và in ấn đúng mẫu', 'Bao bì', 'Định tính', NULL, NULL, 'Đối chiếu mẫu duyệt'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900101');

INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900102', 'Độ bền đường may/ghép mí', 'Bao bì', 'Định tính', NULL, NULL, 'Kiểm tra bằng tay, thử tải'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900102');

INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900103', 'Màu sắc, độ đồng nhất lô', 'Bao bì', 'Định tính', NULL, NULL, 'Quan sát, so mẫu'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900103');

INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900104', 'Số lượng/đóng gói đủ theo chứng từ', 'Bao bì', 'Định tính', NULL, NULL, 'Đếm, đối chiếu chứng từ'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900104');

-- (3) Tiêu chí QC cho BÁN THÀNH PHẨM (lưu tại kho nguyên liệu)
INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900201', 'Độ ẩm', 'Bán thành phẩm', '%', 0, 14, 'Sấy 105°C'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900201');

INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900202', 'Độ mịn', 'Bán thành phẩm', '%', 90, 100, 'Sàng tiêu chuẩn'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900202');

INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900203', 'Cảm quan màu, mùi', 'Bán thành phẩm', 'Định tính', NULL, NULL, 'Quan sát, ngửi'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900203');

INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900204', 'Tạp chất lạ', 'Bán thành phẩm', 'Định tính', NULL, NULL, 'Quan sát, sàng'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900204');

COMMIT;

SELECT 'TIÊU CHÍ THEO NHÓM' AS buoc, loaiHangHoa, COUNT(*) AS soTieuChi
FROM `TieuChiKiemTra` GROUP BY loaiHangHoa ORDER BY loaiHangHoa;

-- ---------------------------------------------------------------------
-- [14] 20261130_14_bo_sung_kho_du_lieu_mau.sql
-- ---------------------------------------------------------------------
-- =====================================================================
-- 20261130_14_bo_sung_kho_du_lieu_mau.sql   (C-04 đã được chủ dự án phê duyệt)
-- Bổ sung kho cho các chứng từ mẫu còn thiếu, theo quy tắc:
--   - YCXK:   kho của NHÓM HÀNG có tổng số lượng lớn nhất trong phiếu
--   - PG/YCNK: kho của NHÓM HÀNG có tổng số lượng lớn nhất trong chứng từ
-- Ánh xạ nhóm → kho thực tế của nhà máy:
--   Nguyên liệu, Bán thành phẩm → K010001 (BTP lưu kho nguyên liệu)
--   Bao bì → K040001 · Phụ gia → K030001 · Thành phẩm → K020001
-- Chỉ cập nhật bản ghi đang NULL; không sửa bản ghi đã có kho.
-- =====================================================================
SET NAMES utf8;
START TRANSACTION;

-- (1) Yêu cầu xuất kho
UPDATE `PhieuYeuCauXuatKho` y
JOIN (
    SELECT x.`maYeuCauXuat`,
           SUBSTRING_INDEX(GROUP_CONCAT(x.loai ORDER BY x.sl DESC), ',', 1) AS loai
    FROM (
        SELECT ct.`maYeuCauXuat`, h.`loaiHangHoa` AS loai, SUM(ct.`soLuongYeuCau`) AS sl
        FROM `ChiTietYeuCauXuatKho` ct
        JOIN `HangHoa` h ON h.`maHangHoa` = ct.`maHangHoa`
        GROUP BY ct.`maYeuCauXuat`, h.`loaiHangHoa`
    ) x
    GROUP BY x.`maYeuCauXuat`
) m ON m.`maYeuCauXuat` = y.`maYeuCauXuat`
SET y.`maKho` = CASE m.loai
        WHEN 'Nguyên liệu'    THEN 'K010001'
        WHEN 'Bán thành phẩm' THEN 'K010001'
        WHEN 'Bao bì'         THEN 'K040001'
        WHEN 'Phụ gia'        THEN 'K030001'
        ELSE 'K020001' END
WHERE y.`maKho` IS NULL;

-- (2) Phiếu giao nhà cung cấp
UPDATE `PhieuGiaoNCC` p
JOIN (
    SELECT x.`maPhieuGiao`,
           SUBSTRING_INDEX(GROUP_CONCAT(x.loai ORDER BY x.sl DESC), ',', 1) AS loai
    FROM (
        SELECT ct.`maPhieuGiao`, h.`loaiHangHoa` AS loai, SUM(ct.`soLuongGiao`) AS sl
        FROM `ChiTietPhieuGiaoNCC` ct
        JOIN `HangHoa` h ON h.`maHangHoa` = ct.`maHangHoa`
        GROUP BY ct.`maPhieuGiao`, h.`loaiHangHoa`
    ) x
    GROUP BY x.`maPhieuGiao`
) m ON m.`maPhieuGiao` = p.`maPhieuGiao`
SET p.`maKhoNhan` = CASE m.loai
        WHEN 'Nguyên liệu'    THEN 'K010001'
        WHEN 'Bán thành phẩm' THEN 'K010001'
        WHEN 'Bao bì'         THEN 'K040001'
        WHEN 'Phụ gia'        THEN 'K030001'
        ELSE 'K020001' END
WHERE p.`maKhoNhan` IS NULL;

-- (3) Yêu cầu nhập kho
UPDATE `PhieuYeuCauNhapKho` y
JOIN (
    SELECT x.`maYeuCauNhap`,
           SUBSTRING_INDEX(GROUP_CONCAT(x.loai ORDER BY x.sl DESC), ',', 1) AS loai
    FROM (
        SELECT ct.`maYeuCauNhap`, h.`loaiHangHoa` AS loai, SUM(ct.`soLuongYeuCau`) AS sl
        FROM `ChiTietYeuCauNhapKho` ct
        JOIN `HangHoa` h ON h.`maHangHoa` = ct.`maHangHoa`
        GROUP BY ct.`maYeuCauNhap`, h.`loaiHangHoa`
    ) x
    GROUP BY x.`maYeuCauNhap`
) m ON m.`maYeuCauNhap` = y.`maYeuCauNhap`
SET y.`maKhoNhan` = CASE m.loai
        WHEN 'Nguyên liệu'    THEN 'K010001'
        WHEN 'Bán thành phẩm' THEN 'K010001'
        WHEN 'Bao bì'         THEN 'K040001'
        WHEN 'Phụ gia'        THEN 'K030001'
        ELSE 'K020001' END
WHERE y.`maKhoNhan` IS NULL;

COMMIT;

SELECT 'YCXK thieu kho' AS chiTieu, COUNT(*) AS soDong FROM `PhieuYeuCauXuatKho` WHERE `maKho` IS NULL
UNION ALL SELECT 'PG thieu kho nhan', COUNT(*) FROM `PhieuGiaoNCC` WHERE `maKhoNhan` IS NULL
UNION ALL SELECT 'YCNK thieu kho nhan', COUNT(*) FROM `PhieuYeuCauNhapKho` WHERE `maKhoNhan` IS NULL;

-- ---------------------------------------------------------------------
-- [15] 20261201_15_demo_data_fix_kiem_ke.sql
-- ---------------------------------------------------------------------
-- 15) Sua du lieu demo (R-10): truong doan bien ban kiem ke, phieu nhap cu, bien ban kiem ke moi co snapshot
-- Chay tren CSDL dang dung: SAO LUU truoc khi chay. Idempotent (co the chay lai).

-- 1. Truong doan bien ban kiem ke phai la nhan vien thuoc dung kho (khong dung Ban giam doc)
UPDATE BienBanKiemKe SET maNhanVienTruongDoan = 'NV000009' WHERE maBienBanKiemKe = 'BBKK2611100001';
UPDATE BienBanKiemKe SET maNhanVienTruongDoan = 'NV000011' WHERE maBienBanKiemKe = 'BBKK2611110002';
UPDATE BienBanKiemKe SET maNhanVienTruongDoan = 'NV000022' WHERE maBienBanKiemKe = 'BBKK2611169901';

-- 2. Phieu nhap mau cu con treo (lo LO2611060001 chua vao ton) -> huy de khong lam ban danh sach
UPDATE PhieuNhapKho SET trangThai = 'Đã hủy', ngayNhapKho = NULL,
       ghiChu = '[Demo] Phieu mau cu theo luong xep ke, khong dung cho demo.'
WHERE maPhieuNhapKho = 'PNK2611060001' AND trangThai = 'Đang xếp kệ';

-- 3. Bien ban kiem ke demo moi (pham vi kho K010001 - khu vuc KV010001, truong doan NV000009) de demo duoc ca luong
INSERT INTO BienBanKiemKe (maBienBanKiemKe, maKho, maKhuVuc, maViTri, maNhanVienTruongDoan, ngayBatDau, ngayKetThuc, loaiKiemKe, trangThai, ghiChu)
SELECT 'BBKK2612010001', 'K010001', 'KV010001', NULL, 'NV000009', NOW(), NULL, 'DinhKy', 'Chờ xử lý', '[Demo] Bien ban kiem ke mau - dung de trinh dien luong kiem ke'
WHERE NOT EXISTS (SELECT 1 FROM BienBanKiemKe WHERE maBienBanKiemKe = 'BBKK2612010001');

-- ---------------------------------------------------------------------
-- [16] 20261201_16_backfill_kho_nhan_con_lai.sql
-- ---------------------------------------------------------------------
-- 16) Bo sung kho nhan cho chung tu nhap con thieu (B-01) - idempotent
-- Truoc day viec nay duoc sua tay tren CSDL dev nen ban cai moi van con 1 PG + 1 YCNK thieu kho nhan.
-- Quy uoc: hang nguyen lieu nhap ve kho nguyen lieu K010001 (giong du lieu mau).

UPDATE phieugiaoncc SET maKhoNhan = 'K010001' WHERE maKhoNhan IS NULL OR maKhoNhan = '';
UPDATE phieuyeucaunhapkho SET maKhoNhan = 'K010001' WHERE maKhoNhan IS NULL OR maKhoNhan = '';

-- ---------------------------------------------------------------------
-- [17] 20261208_17_backfill_thieu_ycnk_ncc.sql
-- ---------------------------------------------------------------------
-- 17: Bo sung yeu cau nhap nguon NCC cho lo da tiep nhan, QC dat va phan bo du vi tri,
-- nhung thieu ban ghi YCNK ma PhieuNhapKho bat buoc tham chieu.
-- Idempotent: chi tao neu lo demo LO2612080002 van thieu lien ket hoat dong.
START TRANSACTION;

SET @maYeuCauNcc = (
    SELECT CONCAT('YCNK', DATE_FORMAT(CURDATE(), '%y%m%d'),
        LPAD(COALESCE(MAX(CAST(RIGHT(maYeuCauNhap, 4) AS UNSIGNED)), 0) + 1, 4, '0'))
    FROM PhieuYeuCauNhapKho
    WHERE maYeuCauNhap LIKE CONCAT('YCNK', DATE_FORMAT(CURDATE(), '%y%m%d'), '%')
);

INSERT INTO PhieuYeuCauNhapKho
    (maYeuCauNhap, nguonNhap, maPhieuGiao, maXuong, maKhoNhan, maNhanVienLap, ngayYeuCau, trangThai, lyDoNhap)
SELECT @maYeuCauNcc, 'Nhà cung cấp', ptn.maPhieuGiao, NULL, kv.maKho,
       ptn.maNhanVienTiepNhan, NOW(), 'Đang nhập kho', 'Bổ sung liên kết cho lô đã tiếp nhận và QC đạt'
FROM LoHang lh
JOIN PhieuTiepNhan ptn ON ptn.maPhieuTiepNhan = lh.maPhieuTiepNhan
JOIN ViTriLuuTru vt ON vt.maViTri = ptn.maViTriTam
JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc
WHERE lh.maLoHang = 'LO2612080002'
  AND ptn.maPhieuGiao IS NOT NULL
  AND BINARY lh.trangThaiQC = BINARY 'Đã đạt chuẩn'
  AND BINARY lh.trangThaiVongDoi = BINARY 'Đã tạo'
  AND EXISTS (SELECT 1 FROM LuuKho lk WHERE lk.maLoHang = lh.maLoHang AND lk.maPhieuNhapKho IS NULL)
  AND NOT EXISTS (
      SELECT 1 FROM PhieuYeuCauNhapKho y
      JOIN ChiTietYeuCauNhapKho ct ON ct.maYeuCauNhap = y.maYeuCauNhap
      WHERE y.nguonNhap = 'Nhà cung cấp' AND y.maPhieuGiao = ptn.maPhieuGiao
        AND BINARY y.trangThai IN (BINARY 'Chờ xử lý', BINARY 'Đang nhập kho') AND ct.maHangHoa = lh.maHangHoa
  );

INSERT INTO ChiTietYeuCauNhapKho (maYeuCauNhap, maHangHoa, soLuongYeuCau, donViTinh)
SELECT @maYeuCauNcc, lh.maHangHoa,
       SUM(lh.soLuongBanDau / IF(hh.donViTinhChuan = 'kg', 1, hh.heSoQuyDoi)), hh.donViTinhChuan
FROM LoHang lh
JOIN PhieuTiepNhan ptn ON ptn.maPhieuTiepNhan = lh.maPhieuTiepNhan
JOIN HangHoa hh ON hh.maHangHoa = lh.maHangHoa
JOIN ViTriLuuTru vt ON vt.maViTri = ptn.maViTriTam
JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc
WHERE lh.maLoHang = 'LO2612080002'
  AND EXISTS (SELECT 1 FROM PhieuYeuCauNhapKho y WHERE y.maYeuCauNhap = @maYeuCauNcc COLLATE utf8mb4_unicode_ci)
  AND NOT EXISTS (SELECT 1 FROM ChiTietYeuCauNhapKho ct WHERE ct.maYeuCauNhap = @maYeuCauNcc COLLATE utf8mb4_unicode_ci AND ct.maHangHoa = lh.maHangHoa)
GROUP BY lh.maHangHoa, hh.donViTinhChuan;

COMMIT;

-- Hết file cài đặt FeedWare V0.0.
