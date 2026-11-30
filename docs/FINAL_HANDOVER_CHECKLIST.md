# CHECKLIST BÀN GIAO — FEEDWARE

Ngày: 30/11/2026 · Trạng thái nghiệm thu: **READY WITH LIMITATIONS**

## 1. Hạng mục bắt buộc trong gói nộp

| # | Hạng mục | Đã có | Ghi chú |
|---|---|---|---|
| 1 | Source code (`app/`, `core/`, `config/`, `routes/`, `public/`) | ✅ | 21 controller, 30 model, 47 tài liệu |
| 2 | `database/schema.sql` + `database/seed_data.sql` | ✅ | **Lưu ý F-01**: cài từ schema+seed chưa đạt, xem hướng dẫn |
| 3 | `database/migrations/` (14 file) | ✅ | Thứ tự 01→14 bắt buộc |
| 4 | Dump CSDL mẫu để phục hồi nhanh | ✅ (cục bộ) | `database/backups/` — **KHÔNG đóng gói** (chứa dữ liệu) |
| 5 | `README.md` | ✅ | Có mô tả dự án, công nghệ, cấu trúc |
| 6 | Hướng dẫn cài đặt | ✅ | `docs/INSTALLATION_GUIDE.md`, `docs/FINAL_INSTALLATION_AND_DEMO_GUIDE.md` |
| 7 | Hướng dẫn quản trị / sử dụng | ✅ | `docs/ADMIN_GUIDE.md`, `docs/USER_GUIDE.md` |
| 8 | Tài liệu kiến trúc / CSDL / thiết kế UI | ✅ | `SYSTEM_ARCHITECTURE.md`, `DATABASE_DOCUMENTATION.md`, `DESIGN_SYSTEM.md` |
| 9 | Tài liệu phân quyền & phạm vi kho | ✅ | `PERMISSION_MATRIX.md`, `WAREHOUSE_DATA_SCOPE.md` |
| 10 | Tài liệu quy trình phê duyệt | ✅ | `APPROVAL_WORKFLOW.md` |
| 11 | Báo cáo kiểm thử | ✅ | `SYSTEM_TEST_REPORT.md`, `QA_G03_BROWSER_TEST_REPORT.md`, `FINAL_USE_CASE_TEST_MATRIX.md` |
| 12 | Changelog | ✅ | `docs/CHANGELOG.md` (15 batch) |
| 13 | Kịch bản demo | ✅ | §4 của `FINAL_INSTALLATION_AND_DEMO_GUIDE.md` |
| 14 | Tài khoản demo | ✅ | Dùng bộ hiện có; mật khẩu mẫu chỉ cho demo |

## 2. Việc cần làm trước khi nén gói

| # | Việc | Trạng thái |
|---|---|---|
| 1 | Loại trừ `database/backups/` khỏi gói nộp | ☐ cần làm khi đóng gói |
| 2 | Loại trừ file tạm (`_*`), thư mục `tests/` nếu không dùng | ☐ |
| 3 | Kiểm tra không có mật khẩu thật/khóa API trong mã nguồn | ✅ `config/database.php` chỉ có cấu hình XAMPP mặc định |
| 4 | Xác nhận `config/app.php` để `debug=false` mặc định | ✅ |
| 5 | Commit local (chủ dự án tự thực hiện — C-06) | ☐ |
| 6 | Chụp ảnh màn hình demo (nếu bài yêu cầu) | ☐ |

## 3. Hồ sơ nghiệm thu đã hoàn thành

`FINAL_PRE_ACCEPTANCE_REVIEW.md` · `FINAL_USE_CASE_TEST_MATRIX.md` · `FINAL_ACCEPTANCE_REPORT.md` · `FINAL_INSTALLATION_AND_DEMO_GUIDE.md` · `FINAL_HANDOVER_CHECKLIST.md` · (tổng hợp chi tiết liên module/phân quyền/UI trong `FINAL_ACCEPTANCE_REPORT.md` §2–§3 và các tài liệu chuyên đề đã có).

## 4. Công bố hạn chế khi nộp

1. ~~**F-01**~~ **RESOLVED (Batch 17)**: cài mới theo thứ tự **`schema.sql` → `seed_data.sql` → migrations 01–14** đã chạy được (kiểm chứng: 41 bảng, 23 tài khoản, 103 dòng tồn kho).
2. ~~**F-02**~~ **RESOLVED (Batch 17)**: gán vị trí đã chuyển tồn kho từ vị trí giữ hàng sang vị trí đích + 2 bút toán sổ cái; **cần hồi quy trên trình duyệt** để xác nhận tổng tồn không đổi và sức chứa không tính kép.
3. ~~**F-04**~~ **RESOLVED (Batch 17)**: 5 action xử lý chênh lệch kiểm kê đã kiểm tra phạm vi kho.
4. **F-03 (MEDIUM)**: kiểm kê đang dùng số dư hiện tại thay ảnh chụp `SnapshotTonKhoKiemKe` — chưa sửa (ngoài phê duyệt đợt này).
5. **F-05 (MEDIUM)**: dữ liệu mẫu còn 5 YCXK có >1 phiếu xuất và 1 YCXK lệch trạng thái — **giữ nguyên theo C-03**, không dùng các phiếu này khi demo.
6. **F-06 (BLOCKED)**: UI/JS/modal/responsive/console, POST HTTP thật và kiểm thử **đồng thời** chưa thực hiện do môi trường không có trình duyệt. CSRF đã kiểm ở mức hàm (3/3 PASS).

**Tài liệu trong `docs/` đã được tinh gọn:** giữ **21 tài liệu thiết yếu** (kiến trúc, CSDL, thiết kế UI, phân quyền, phạm vi kho, phê duyệt, quyết định nghiệp vụ, backlog, changelog, hướng dẫn cài đặt/quản trị/sử dụng, 7 báo cáo nghiệm thu, test report). Các báo cáo theo từng batch và tài liệu phân tích trung gian (31 file) đã được nén vào `database/backups/docs-archive-20261130.zip` — **không đóng gói khi nộp**.

