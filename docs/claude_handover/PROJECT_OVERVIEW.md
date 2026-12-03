# PROJECT OVERVIEW
Chi tiết đầy đủ: `docs/` (xem `README.md` trong thư mục này) và `docs/FINAL_ACCEPTANCE_REPORT.md`.
**Tóm tắt**: FeedWare — WMS nội bộ cho **một nhà máy thức ăn chăn nuôi, nhiều kho** (Nguyên liệu, Thành phẩm, Phụ gia, Bao bì, Tổng hợp, Hàng lỗi). Quản lý hàng hóa 5 nhóm → lô → tồn theo kho/khu vực/vị trí; kiểm soát tiếp nhận – QC – nhập kho – lưu trữ – điều chuyển – xuất kho – kiểm kê – báo cáo; phân quyền theo vai trò **và phạm vi kho**.
**Công nghệ**: PHP thuần MVC tự xây, MariaDB, mysqli prepared statement, HTML/CSS/JS, XAMPP. Không dùng framework/Composer.
**Trạng thái**: READY WITH LIMITATIONS (nghiệp vụ đạt, tồn kho 0 lệch; còn F-03/F-05 và UI/POST chưa kiểm thử).