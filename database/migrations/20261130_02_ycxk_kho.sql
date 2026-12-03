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
