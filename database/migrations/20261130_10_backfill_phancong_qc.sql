-- =====================================================================
-- 20261130_10_backfill_phancong_qc.sql
-- D-19/C-2: khởi tạo phân công QC–kho từ BẰNG CHỨNG lịch sử kiểm định.
--
-- Nguồn bằng chứng: BienBanKiemDinhChatLuong.maNhanVienQC + maLoHang
--                    → TonKho (lô hiện đang lưu ở kho nào).
-- Chỉ tạo phân công cho nhân viên QC đang làm việc, và chỉ khi chưa có phân công trùng.
-- QC không có bằng chứng nào sẽ KHÔNG được tự gán kho (chờ quản trị phân công).
-- Idempotent: chạy lại không tạo trùng (UNIQUE + NOT EXISTS).
-- =====================================================================
SET NAMES utf8;

START TRANSACTION;

-- (0) Ảnh chụp trước
SELECT 'QC dang lam viec' AS buoc, COUNT(*) AS soNguoi
FROM `NhanVien` WHERE `vaiTro` = 'Nhân viên QC' AND `trangThai` = 'Đang làm việc';

SELECT 'PhanCong truoc' AS buoc, COUNT(*) AS soDong FROM `PhanCongKho`;

-- (1) Tạo phân công theo bằng chứng
INSERT INTO `PhanCongKho` (`maNhanVien`, `maKho`, `trangThai`)
SELECT e.`maNhanVien`, e.`maKho`, 'Đang hiệu lực'
FROM (
    SELECT DISTINCT bb.`maNhanVienQC` AS maNhanVien, kv.`maKho` AS maKho
    FROM `BienBanKiemDinhChatLuong` bb
    JOIN `TonKho` tk ON tk.`maLoHang` = bb.`maLoHang`
    JOIN `ViTriLuuTru` v ON v.`maViTri` = tk.`maViTri`
    JOIN `KhuVuc` kv ON kv.`maKhuVuc` = v.`maKhuVuc`
    JOIN `NhanVien` n ON n.`maNhanVien` = bb.`maNhanVienQC`
    WHERE n.`vaiTro` = 'Nhân viên QC' AND n.`trangThai` = 'Đang làm việc'
) e
WHERE NOT EXISTS (
    SELECT 1 FROM `PhanCongKho` pc
    WHERE pc.`maNhanVien` = e.`maNhanVien` AND pc.`maKho` = e.`maKho`
);

COMMIT;

-- (2) Báo cáo sau khi tạo
SELECT 'PhanCong sau' AS buoc, COUNT(*) AS soDong FROM `PhanCongKho`;

SELECT pc.`maNhanVien`, n.`hoTen`, pc.`maKho`, k.`tenKho`, pc.`trangThai`
FROM `PhanCongKho` pc
JOIN `NhanVien` n ON n.`maNhanVien` = pc.`maNhanVien`
JOIN `Kho` k ON k.`maKho` = pc.`maKho`
ORDER BY pc.`maNhanVien`, pc.`maKho`;

-- (3) QC chưa được phân công kho nào (cần quản trị xử lý)
SELECT n.`maNhanVien`, n.`hoTen` AS qc_chua_phan_cong
FROM `NhanVien` n
WHERE n.`vaiTro` = 'Nhân viên QC' AND n.`trangThai` = 'Đang làm việc'
  AND NOT EXISTS (
      SELECT 1 FROM `PhanCongKho` pc
      WHERE pc.`maNhanVien` = n.`maNhanVien` AND pc.`trangThai` = 'Đang hiệu lực'
  );
