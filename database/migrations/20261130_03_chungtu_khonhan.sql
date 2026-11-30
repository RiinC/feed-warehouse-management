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
