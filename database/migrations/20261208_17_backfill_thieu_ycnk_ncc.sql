-- 17: Bo sung yeu cau nhap nguon NCC cho lo da tiep nhan, QC dat va phan bo du vi tri,
-- nhung thieu ban ghi YCNK ma PhieuNhapKho bat buoc tham chieu.
-- Idempotent: chi tao neu lo demo LO2612080002 van thieu lien ket hoat dong.
START TRANSACTION;

SET @maYeuCauNcc = (
    SELECT CONCAT('YCNK', DATE_FORMAT(CURDATE(), '%y%m%d'),
        LPAD(COALESCE(MAX(CAST(RIGHT(maYeuCauNhap, 4) AS UNSIGNED)), 0) + 1, 4, '0'))
    FROM PhieuYeuCauNhapKho
    WHERE maYeuCauNhap LIKE CONCAT('YCNK', DATE_FORMAT(CURDATE(), '%y%m%d'), '%')
);

INSERT INTO PhieuYeuCauNhapKho
    (maYeuCauNhap, nguonNhap, maPhieuGiao, maXuong, maKhoNhan, maNhanVienLap, ngayYeuCau, trangThai, lyDoNhap)
SELECT @maYeuCauNcc, 'Nhà cung cấp', ptn.maPhieuGiao, NULL, kv.maKho,
       ptn.maNhanVienTiepNhan, NOW(), 'Đang nhập kho', 'Bổ sung liên kết cho lô đã tiếp nhận và QC đạt'
FROM LoHang lh
JOIN PhieuTiepNhan ptn ON ptn.maPhieuTiepNhan = lh.maPhieuTiepNhan
JOIN ViTriLuuTru vt ON vt.maViTri = ptn.maViTriTam
JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc
WHERE lh.maLoHang = 'LO2612080002'
  AND ptn.maPhieuGiao IS NOT NULL
  AND BINARY lh.trangThaiQC = BINARY 'Đã đạt chuẩn'
  AND BINARY lh.trangThaiVongDoi = BINARY 'Đã tạo'
  AND EXISTS (SELECT 1 FROM LuuKho lk WHERE lk.maLoHang = lh.maLoHang AND lk.maPhieuNhapKho IS NULL)
  AND NOT EXISTS (
      SELECT 1 FROM PhieuYeuCauNhapKho y
      JOIN ChiTietYeuCauNhapKho ct ON ct.maYeuCauNhap = y.maYeuCauNhap
      WHERE y.nguonNhap = 'Nhà cung cấp' AND y.maPhieuGiao = ptn.maPhieuGiao
        AND BINARY y.trangThai IN (BINARY 'Chờ xử lý', BINARY 'Đang nhập kho') AND ct.maHangHoa = lh.maHangHoa
  );

INSERT INTO ChiTietYeuCauNhapKho (maYeuCauNhap, maHangHoa, soLuongYeuCau, donViTinh)
SELECT @maYeuCauNcc, lh.maHangHoa,
       SUM(lh.soLuongBanDau / IF(hh.donViTinhChuan = 'kg', 1, hh.heSoQuyDoi)), hh.donViTinhChuan
FROM LoHang lh
JOIN PhieuTiepNhan ptn ON ptn.maPhieuTiepNhan = lh.maPhieuTiepNhan
JOIN HangHoa hh ON hh.maHangHoa = lh.maHangHoa
JOIN ViTriLuuTru vt ON vt.maViTri = ptn.maViTriTam
JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc
WHERE lh.maLoHang = 'LO2612080002'
  AND EXISTS (SELECT 1 FROM PhieuYeuCauNhapKho y WHERE y.maYeuCauNhap = @maYeuCauNcc COLLATE utf8mb4_unicode_ci)
  AND NOT EXISTS (SELECT 1 FROM ChiTietYeuCauNhapKho ct WHERE ct.maYeuCauNhap = @maYeuCauNcc COLLATE utf8mb4_unicode_ci AND ct.maHangHoa = lh.maHangHoa)
GROUP BY lh.maHangHoa, hh.donViTinhChuan;

COMMIT;
