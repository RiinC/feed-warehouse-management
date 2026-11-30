# MODULE MAP
Bảng module → Controller → Model → Route → Bảng dữ liệu: xem `README.md` mục “Tóm tắt” và `docs/SYSTEM_ARCHITECTURE.md` §2; ma trận chi tiết trong tài liệu gốc `docs/DATABASE_DOCUMENTATION.md`.
**Phụ thuộc chính**: Tiếp nhận → QC → Nhập kho → Gán vị trí → Điều chuyển/Xuất kho → Kiểm kê → Báo cáo. Module Tài khoản/Nhân sự cung cấp **phạm vi kho** cho mọi module.
**Module có logic nhạy cảm**: `xuat-kho` (FEFO + duyệt 2 cấp), `kiem-ke` (chênh lệch + phương án), `hang-bat-thuong` (cách ly), `gan-lo-hang` (chuyển tồn), `ton-kho` (truy vấn tổng hợp).