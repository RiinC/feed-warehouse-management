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
