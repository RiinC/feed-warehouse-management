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
