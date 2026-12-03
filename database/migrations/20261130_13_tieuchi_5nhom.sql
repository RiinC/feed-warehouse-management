-- =====================================================================
-- 20261130_13_tieuchi_5nhom.sql  (G-02)
-- Mở rộng tiêu chí kiểm tra chất lượng cho đủ 5 nhóm hàng.
--   * Bán thành phẩm lưu tại kho nguyên liệu (Q6/Q17) — không tạo kho BTP riêng.
--   * Chỉ mở CHECK và BỔ SUNG tiêu chí; không sửa/xoá tiêu chí hiện có.
-- Idempotent: DROP IF EXISTS + INSERT ... WHERE NOT EXISTS.
-- =====================================================================
SET NAMES utf8;

START TRANSACTION;

-- (1) Mở rộng CHECK loaiHangHoa của TieuChiKiemTra
ALTER TABLE `TieuChiKiemTra` DROP CONSTRAINT IF EXISTS `ck_TieuChiKiemTra_3`;
ALTER TABLE `TieuChiKiemTra`
    ADD CONSTRAINT `ck_TieuChiKiemTra_3` CHECK (
        `loaiHangHoa` IN ('Nguyên liệu', 'Thành phẩm', 'Phụ gia', 'Bao bì', 'Bán thành phẩm', 'Chung')
    );

-- (2) Tiêu chí QC cho BAO BÌ
INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900101', 'Kích thước và in ấn đúng mẫu', 'Bao bì', 'Định tính', NULL, NULL, 'Đối chiếu mẫu duyệt'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900101');

INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900102', 'Độ bền đường may/ghép mí', 'Bao bì', 'Định tính', NULL, NULL, 'Kiểm tra bằng tay, thử tải'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900102');

INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900103', 'Màu sắc, độ đồng nhất lô', 'Bao bì', 'Định tính', NULL, NULL, 'Quan sát, so mẫu'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900103');

INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900104', 'Số lượng/đóng gói đủ theo chứng từ', 'Bao bì', 'Định tính', NULL, NULL, 'Đếm, đối chiếu chứng từ'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900104');

-- (3) Tiêu chí QC cho BÁN THÀNH PHẨM (lưu tại kho nguyên liệu)
INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900201', 'Độ ẩm', 'Bán thành phẩm', '%', 0, 14, 'Sấy 105°C'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900201');

INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900202', 'Độ mịn', 'Bán thành phẩm', '%', 90, 100, 'Sàng tiêu chuẩn'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900202');

INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900203', 'Cảm quan màu, mùi', 'Bán thành phẩm', 'Định tính', NULL, NULL, 'Quan sát, ngửi'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900203');

INSERT INTO `TieuChiKiemTra`
    (`maTieuChi`, `tenTieuChi`, `loaiHangHoa`, `donViDo`, `giaTriToiThieu`, `giaTriToiDa`, `phuongPhapKiemTra`)
SELECT 'TC900204', 'Tạp chất lạ', 'Bán thành phẩm', 'Định tính', NULL, NULL, 'Quan sát, sàng'
WHERE NOT EXISTS (SELECT 1 FROM `TieuChiKiemTra` WHERE `maTieuChi` = 'TC900204');

COMMIT;

SELECT 'TIÊU CHÍ THEO NHÓM' AS buoc, loaiHangHoa, COUNT(*) AS soTieuChi
FROM `TieuChiKiemTra` GROUP BY loaiHangHoa ORDER BY loaiHangHoa;
