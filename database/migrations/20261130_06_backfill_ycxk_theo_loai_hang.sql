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
