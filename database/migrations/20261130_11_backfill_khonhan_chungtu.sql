-- =====================================================================
-- 20261130_11_backfill_khonhan_chungtu.sql
-- D-22/C-3: mỗi chứng từ nhập phải thuộc MỘT kho nhận.
-- Backfill theo bằng chứng:
--   1) Phiếu giao NCC: kho của vị trí tiếp nhận tạm đã dùng trong PhieuTiepNhan.
--      Chỉ nhận khi tất cả phiếu tiếp nhận của chứng từ cùng một kho.
--   2) Yêu cầu nhập từ xưởng: suy ra khi toàn bộ dòng hàng ánh xạ duy nhất một kho
--      đang hoạt động theo Kho.loaiKho = HangHoa.loaiHangHoa.
-- Không xác định được -> giữ NULL (chờ Quản trị viên/Quản lý kho chỉ định trên giao diện).
-- Idempotent: chỉ cập nhật khi maKhoNhan đang NULL.
-- =====================================================================
SET NAMES utf8;

START TRANSACTION;

SELECT 'TRUOC - PG chua chi dinh' AS buoc, COUNT(*) AS soDong
FROM `PhieuGiaoNCC` WHERE `maKhoNhan` IS NULL;
SELECT 'TRUOC - YCNK chua chi dinh' AS buoc, COUNT(*) AS soDong
FROM `PhieuYeuCauNhapKho` WHERE `maKhoNhan` IS NULL;

-- (1) Phiếu giao NCC theo vị trí tiếp nhận tạm
UPDATE `PhieuGiaoNCC` pg
JOIN (
    SELECT pt.`maPhieuGiao`, MIN(kv.`maKho`) AS k, COUNT(DISTINCT kv.`maKho`) AS c
    FROM `PhieuTiepNhan` pt
    JOIN `ViTriLuuTru` vt ON vt.`maViTri` = pt.`maViTriTam`
    JOIN `KhuVuc` kv ON kv.`maKhuVuc` = vt.`maKhuVuc`
    WHERE pt.`maPhieuGiao` IS NOT NULL
    GROUP BY pt.`maPhieuGiao`
) e ON e.`maPhieuGiao` = pg.`maPhieuGiao`
SET pg.`maKhoNhan` = e.k
WHERE pg.`maKhoNhan` IS NULL AND e.c = 1;

-- (2) Yêu cầu nhập từ xưởng theo nhóm hàng ánh xạ duy nhất một kho
UPDATE `PhieuYeuCauNhapKho` y
JOIN (
    SELECT ct.`maYeuCauNhap`, MIN(k.`maKho`) AS k, COUNT(DISTINCT k.`maKho`) AS c
    FROM `ChiTietYeuCauNhapKho` ct
    JOIN `HangHoa` h ON h.`maHangHoa` = ct.`maHangHoa`
    JOIN `Kho` k ON k.`loaiKho` = h.`loaiHangHoa` AND k.`trangThai` = 'Đang hoạt động'
    GROUP BY ct.`maYeuCauNhap`
) x ON x.`maYeuCauNhap` = y.`maYeuCauNhap`
SET y.`maKhoNhan` = x.k
WHERE y.`maKhoNhan` IS NULL AND x.c = 1;

COMMIT;

SELECT 'SAU - PG chua chi dinh' AS buoc, COUNT(*) AS soDong
FROM `PhieuGiaoNCC` WHERE `maKhoNhan` IS NULL;
SELECT 'SAU - YCNK chua chi dinh' AS buoc, COUNT(*) AS soDong
FROM `PhieuYeuCauNhapKho` WHERE `maKhoNhan` IS NULL;
