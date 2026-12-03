-- 15) Sua du lieu demo (R-10): truong doan bien ban kiem ke, phieu nhap cu, bien ban kiem ke moi co snapshot
-- Chay tren CSDL dang dung: SAO LUU truoc khi chay. Idempotent (co the chay lai).

-- 1. Truong doan bien ban kiem ke phai la nhan vien thuoc dung kho (khong dung Ban giam doc)
UPDATE BienBanKiemKe SET maNhanVienTruongDoan = 'NV000009' WHERE maBienBanKiemKe = 'BBKK2611100001';
UPDATE BienBanKiemKe SET maNhanVienTruongDoan = 'NV000011' WHERE maBienBanKiemKe = 'BBKK2611110002';
UPDATE BienBanKiemKe SET maNhanVienTruongDoan = 'NV000022' WHERE maBienBanKiemKe = 'BBKK2611169901';

-- 2. Phieu nhap mau cu con treo (lo LO2611060001 chua vao ton) -> huy de khong lam ban danh sach
UPDATE PhieuNhapKho SET trangThai = 'Đã hủy', ngayNhapKho = NULL,
       ghiChu = '[Demo] Phieu mau cu theo luong xep ke, khong dung cho demo.'
WHERE maPhieuNhapKho = 'PNK2611060001' AND trangThai = 'Đang xếp kệ';

-- 3. Bien ban kiem ke demo moi (pham vi kho K010001 - khu vuc KV010001, truong doan NV000009) de demo duoc ca luong
INSERT INTO BienBanKiemKe (maBienBanKiemKe, maKho, maKhuVuc, maViTri, maNhanVienTruongDoan, ngayBatDau, ngayKetThuc, loaiKiemKe, trangThai, ghiChu)
SELECT 'BBKK2612010001', 'K010001', 'KV010001', NULL, 'NV000009', NOW(), NULL, 'DinhKy', 'Chờ xử lý', '[Demo] Bien ban kiem ke mau - dung de trinh dien luong kiem ke'
WHERE NOT EXISTS (SELECT 1 FROM BienBanKiemKe WHERE maBienBanKiemKe = 'BBKK2612010001');
