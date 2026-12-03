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
