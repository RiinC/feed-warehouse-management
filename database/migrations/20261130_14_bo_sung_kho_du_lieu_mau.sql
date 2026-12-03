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
