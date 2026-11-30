# CLAUDE REVIEW GUIDE (tài liệu điều phối chính)

## 1. Trước khi sửa bất cứ thứ gì
- Đọc `README.md` (thư mục này) + `docs/SYSTEM_ARCHITECTURE.md` + `docs/DATABASE_DOCUMENTATION.md`.
- Chạy `php -l` toàn bộ `app/`, `core/`, `config/`, `routes/` trước và sau khi sửa.
- Kiểm tra `git status` — dự án đang có **nhiều thay đổi chưa commit** trên nhánh `merge-code`; **không** commit/push/reset khi chưa được yêu cầu.
- CSDL chính `feed_wms` là dữ liệu demo quan trọng: **không reset/seed lại**. Dùng bản sao `feed_wms_test_b2` cho thử nghiệm làm thay đổi dữ liệu.

## 2. Nguyên tắc sửa
- Sửa đúng nguyên nhân gốc, thay đổi tối thiểu, giữ kiến trúc MVC hiện tại.
- Không thêm chức năng ngoài phạm vi; không tạo dữ liệu giả để che lỗi.
- Mọi truy vấn qua Model, prepared statement; phân quyền kiểm ở **backend** (`Router` + Model), không chỉ ẩn nút.
- Thay đổi CSDL phải là migration additive trong `database/migrations/`, chạy bản sao trước, có backup.

## 3. Khu vực cần đặc biệt thận trọng
- **Tồn kho**: `TonKho`, `LichSuBienDongTonKho`, `PhieuXuatKho::issue/approveDraft`, `PhieuDieuChuyen`, `PhieuDieuChinhTonKho::post`, `LuuKho::assign` (đã sửa F-02: chuyển tồn + 2 bút toán), `ViTriLuuTru::quantities` (daDung theo TonKho).
- **Phạm vi kho**: `PhamViKho`, `Controller::warehouseScope()`, `PhanCongKho`, `BienBanKiemKe::canAccess`.
- **Phê duyệt**: chống tự duyệt trong `PhieuYeuCauXuatKho::approve/reject`, `PhieuXuatKho::approveDraft`, `PhieuDieuChuyen`.
- **Cấu hình**: `config/permissions.php` (ma trận quyền), `config/menu-layout.php` (sidebar theo vai trò).

## 4. Hạng mục cần review tiếp
1. F-03: kiểm kê dùng `TonKho` hiện tại thay `SnapshotTonKhoKiemKe`.
2. F-06: UI/JS/responsive/console, POST HTTP thật, kiểm thử đồng thời (môi trường chưa có trình duyệt).
3. F-05: 5 YCXK nhiều phiếu xuất + 1 YCXK lệch trạng thái (dữ liệu demo, đang giữ theo quyết định C-03).
4. Đồng bộ UX: ẩn bộ lọc/cột dư thừa theo phạm vi kho ở `ton-kho`, `vi-tri-luu-tru`, `kiem-ke`, `xuat-kho` (đã làm cho `lo-hang`, `hang-hoa`).