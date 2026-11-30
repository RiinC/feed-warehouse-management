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
