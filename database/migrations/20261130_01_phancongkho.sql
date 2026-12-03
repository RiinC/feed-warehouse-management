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
