-- =====================================================================
-- FEEDWARE — GỘP TOÀN BỘ MIGRATION (01 → 17)
-- SINH TỰ ĐỘNG bởi database/build_install.php — KHÔNG SỬA TAY.
-- Dùng để NÂNG CẤP CSDL cũ. Cài mới: import FEEDWARE_V0.0_INSTALL.sql (đã gồm file này).
-- Client khuyến nghị: --default-character-set=utf8mb4
-- =====================================================================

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
