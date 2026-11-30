# BÁO CÁO KIỂM THỬ UI/UX & RESPONSIVE (N4)

Ngày: 30/11/2026 · **Trạng thái tổng: PARTIAL — phần lớn kiểm thử giao diện BLOCKED**

## 1. Điều kiện kiểm thử

| Hạng mục | Trạng thái |
|---|---|
| Môi trường có trình duyệt (Chrome/Edge) | ❌ Không có |
| Devtools (Console/Network) | ❌ Không có |
| Web server + phiên đăng nhập thật | ❌ Không có (PHP built-in server bị dừng khi đóng terminal) |
| Render HTML phía server theo vai trò | ✅ Có (13+ kịch bản 200/403) |
| Kiểm tra thành phần CSS/HTML bằng đọc mã | ✅ Có |

## 2. Những gì ĐÃ kiểm tra được (có bằng chứng)

| Hạng mục | Kết quả |
|---|---|
| Layout, sidebar theo quyền, breadcrumb, page title | Render 200 đúng cho 5 vai trò; `menu-layout` + `Menu::tree()` lọc theo `canRoute()` |
| Danh sách: STT liên tục | Thực thi helper: trang 3 (10 dòng/trang) → **21, 22**; trang 1 → 1 |
| Danh sách: dòng “Hiển thị x–y trong tổng số N” | Thực thi: “1–10/125”, “11–20/125”, “21–25/25”, “Không có bản ghi phù hợp” |
| Phân trang giữ tham số lọc | `render_pagination()` dựng link từ `$_GET` |
| Trang chi tiết dùng `dl.detail-grid` | Đã chuẩn hoá ở phiếu xuất, tài khoản, nhân sự |
| Form: nhãn, trường bắt buộc `.req`, lưới 2 cột, nút Lưu/Huỷ | Đọc view; validate server-side bổ trợ |
| Xác nhận thao tác nguy hiểm | `data-confirm` nêu mã phiếu/tài khoản/hệ quả |
| Thông báo lỗi nghiệp vụ cụ thể | Chuỗi lỗi từ Model (VD “Số lượng vượt tồn khả dụng…”) |
| KPI/FEFO hiển thị | Render 200; số liệu khớp truy vấn SQL độc lập |
| Empty state | Có tham số `empty`/`emptyMessage`; một số danh sách chưa phân biệt “chưa phân công kho” |

## 3. Những gì CHƯA kiểm thử (BLOCKED — không ghi PASS)

1. Hiển thị thực tế trên trình duyệt (font, màu, khoảng cách, tràn bảng).
2. JavaScript: modal xác nhận, validate client, menu mobile, dropdown phụ thuộc.
3. Responsive 1920 / 1366 / 768 / 390 px.
4. Console errors, Network 404 cho CSS/JS/ảnh.
5. Submit form thật, flash message sau redirect, trạng thái loading.
6. Kiểm tra “gửi form nhiều lần” trên trình duyệt (server đã có CAS chống trùng ở nghiệp vụ).

## 4. Khuyến nghị kiểm thử khi có trình duyệt
Mở Apache (XAMPP) → duyệt 10 bước kịch bản demo → ở mỗi trang: kiểm console, thử submit thiếu trường, submit 2 lần, đổi kích thước cửa sổ theo 4 mốc → ghi lại ảnh chụp làm minh chứng nghiệm thu.
