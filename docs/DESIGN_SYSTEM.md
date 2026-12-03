# DESIGN SYSTEM — FEEDWARE

Cập nhật: 30/11/2026 · Nguồn: `public/assets/css/*` và `app/Helpers/*` (không mô tả thành phần chưa tồn tại)

## 1. Nguyên tắc

Giao diện phần mềm nghiệp vụ: tối giản, rõ thứ bậc, ưu tiên bảng dữ liệu và form; màu chỉ dùng cho trạng thái; không hiệu ứng trang trí. Mọi module dùng **thành phần dùng chung** trong `components.css`; CSS riêng của trang chỉ đặt trong `pages/*.css`.

## 2. Cấu trúc CSS

| Tệp | Vai trò |
|---|---|
| `reset.css` | Chuẩn hóa mặc định |
| `variables.css` | Biến màu/khoảng cách: `--primary`, `--line`, `--surface`, `--muted`, `--radius`, `--shadow` |
| `layout.css` | Khung ứng dụng: sidebar, topbar, content; `.muted`, `.topbar-kho` |
| `components.css` | Card, bảng, form, badge, alert, nút; `.inline-form`, `.result-summary`, `.cell-actions`, `.text-muted` |
| `pages/*.css` | Phần đặc thù trang (VD `receiving.css`, `inventory.css`, `storage.css`) |

## 3. Thành phần chuẩn

| Thành phần | Class / helper | Ghi chú |
|---|---|---|
| Khung trang | `layouts/main.php` | Sidebar theo quyền, breadcrumb, page title, vùng actions |
| Card | `.card` + `.card-head` | Mỗi card một khối nội dung |
| Bảng dữ liệu | `render_data_table()` | STT tự liên tục theo `?page=`; cột thao tác `.cell-actions` |
| Phân trang | `render_pagination()` | Kèm dòng “Hiển thị x–y trong tổng số N bản ghi” |
| Dòng tổng kết | `render_result_summary()` | Tham số `emptyMessage` cho trạng thái rỗng đặc thù |
| Form lọc | `render_search_form()` | GET, giữ tham số, có nút “Đặt lại” |
| Form nhập | `.form-grid` (2 cột) + `.field` + `.full` | Nhãn, trường bắt buộc `.req`, lỗi cạnh trường |
| Nút | `.btn`, `.btn-primary`, `.btn-danger`, `.btn-ghost`, `.btn-sm` | Chỉ hiện thao tác đúng quyền + trạng thái |
| Nhãn trạng thái | `.badge`, `.badge-ok/warn/danger/info` | Dùng hàm badge của từng module |
| Thông báo | `render_alert($type, $msg)` | Nêu kết quả + nguyên nhân |
| Xác nhận | `data-confirm="…"` | Câu xác nhận nêu rõ đối tượng/số lượng |
| Chi tiết | `dl.detail-grid` (dt/dd) | Thống nhất ở mọi trang chi tiết |
| Thao tác nhanh trong bảng | `.inline-form` | Không dùng ngoài ô bảng |
| Chọn kho làm việc (QC) | `.topbar-kho` | Chỉ hiện khi QC được phân công > 1 kho |

## 4. Quy chuẩn trang danh sách

1) Tiêu đề + mô tả ngắn · 2) tìm kiếm/bộ lọc · 3) nút tạo mới nếu có quyền · 4) bảng cột thiết yếu · 5) thao tác theo dòng đúng trạng thái · 6) phân trang 10 dòng + dòng tổng kết · 7) trạng thái rỗng phân biệt (không có dữ liệu / không khớp lọc / chưa phân công kho).

## 5. Quy chuẩn form

Nhóm trường theo nghiệp vụ; trường hệ thống (người tạo, thời gian, kho) readonly; dropdown phụ thuộc Kho → Khu vực → Vị trí; giữ dữ liệu khi validation lỗi; nút Lưu/Hủy rõ ràng; không cho sửa trường đã bị cố định bởi quy trình.

## 6. Quy chuẩn phản hồi

Thành công: nêu đối tượng cụ thể (mã phiếu, số lượng) và bước tiếp theo. Thất bại: nêu nguyên nhân nghiệp vụ + cách xử lý. Không hiển thị SQL/stack trace. Thao tác nguy hiểm luôn có xác nhận nêu hệ quả.

## 7. Responsive

Mốc kiểm tra: 1920 / 1366 / 768 / 390 px. Bảng cuộn trong `.table-wrap`; `.form-grid` và `.detail-grid` chuyển 1 cột ở ≤ 640px. **Chưa kiểm thử trên trình duyệt thật** — ghi nhận tại `QA_G03_BROWSER_TEST_REPORT.md`.
