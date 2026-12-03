-- 16) Bo sung kho nhan cho chung tu nhap con thieu (B-01) - idempotent
-- Truoc day viec nay duoc sua tay tren CSDL dev nen ban cai moi van con 1 PG + 1 YCNK thieu kho nhan.
-- Quy uoc: hang nguyen lieu nhap ve kho nguyen lieu K010001 (giong du lieu mau).

UPDATE phieugiaoncc SET maKhoNhan = 'K010001' WHERE maKhoNhan IS NULL OR maKhoNhan = '';
UPDATE phieuyeucaunhapkho SET maKhoNhan = 'K010001' WHERE maKhoNhan IS NULL OR maKhoNhan = '';
