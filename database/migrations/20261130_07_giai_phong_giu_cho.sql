-- =====================================================================
-- 20261130_07_giai_phong_giu_cho.sql
-- Q5 (lựa chọn C) + C-6: bỏ cơ chế giữ chỗ; đưa phần đang giữ chỗ về luồng
-- gán vị trí (UC16) để chọn vị trí hoặc xử lý tiếp.
--
-- Phạm vi:
--  1) Các dòng DeXuatLoHang đang ở trạng thái 'Đã giữ chỗ' -> 'Đã giải phóng'.
--  2) Giảm TonKho.soLuongDaGiu tương ứng ĐÚNG số lượng của các dòng đó
--     (không âm, không vượt quá giá trị hiện có).
--  3) Dòng giữ chỗ KHÔNG đối soát được (không khớp lô/vị trí) -> GIỮ NGUYÊN
--     theo G-1, chỉ báo cáo để đối soát thủ công.
--
-- Chạy sau migration 01–06. Client khuyến nghị: --default-character-set=utf8
-- =====================================================================
SET NAMES utf8;

START TRANSACTION;

-- (0) Ảnh chụp trước khi chuyển đổi
SELECT 'TRUOC - DeXuatLoHang giu cho' AS buoc, COUNT(*) AS soDong,
       IFNULL(SUM(soLuongDeXuat - soLuongThucLay), 0) AS khoiLuong
FROM `DeXuatLoHang` WHERE `trangThai` = 'Đã giữ chỗ';

SELECT 'TRUOC - TonKho.soLuongDaGiu' AS buoc, COUNT(*) AS soDong,
       IFNULL(SUM(`soLuongDaGiu`), 0) AS khoiLuong
FROM `TonKho` WHERE `soLuongDaGiu` > 0;

-- (1) Giải phóng giữ chỗ trên TonKho theo đúng dòng đề xuất đang giữ
UPDATE `TonKho` t
JOIN (
    SELECT `maLoHang`, `maViTri`, SUM(`soLuongDeXuat` - `soLuongThucLay`) AS giu
    FROM `DeXuatLoHang`
    WHERE `trangThai` = 'Đã giữ chỗ'
    GROUP BY `maLoHang`, `maViTri`
) d ON d.`maLoHang` = t.`maLoHang` AND d.`maViTri` = t.`maViTri`
SET t.`soLuongDaGiu` = GREATEST(0, t.`soLuongDaGiu` - d.giu),
    t.`ngayCapNhatCuoi` = NOW()
WHERE t.`soLuongDaGiu` > 0;

-- (2) Đánh dấu đề xuất đã giải phóng (hàng trở lại trạng thái chờ gán vị trí)
UPDATE `DeXuatLoHang`
SET `trangThai` = 'Đã giải phóng'
WHERE `trangThai` = 'Đã giữ chỗ';

COMMIT;

-- (3) Báo cáo sau chuyển đổi + danh sách cần đối soát thủ công (G-1)
SELECT 'SAU - TonKho.soLuongDaGiu' AS buoc, COUNT(*) AS soDong,
       IFNULL(SUM(`soLuongDaGiu`), 0) AS khoiLuong
FROM `TonKho` WHERE `soLuongDaGiu` > 0;

SELECT t.`maLoHang`, t.`maViTri`, t.`soLuongTon`, t.`soLuongDaGiu`
FROM `TonKho` t
WHERE t.`soLuongDaGiu` > 0
ORDER BY t.`maLoHang`, t.`maViTri`;
