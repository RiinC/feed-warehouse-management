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
