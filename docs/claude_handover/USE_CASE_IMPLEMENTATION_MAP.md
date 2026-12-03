# USE CASE IMPLEMENTATION MAP (UC01–UC30)
Bằng chứng chi tiết: `docs/FINAL_USE_CASE_TEST_MATRIX.md`.
Tổng hợp: **25 PASS · 4 PARTIAL · 0 FAIL · 0 NOT TESTED**.
| UC | Chức năng | Trạng thái |
|---|---|---|
| 01–03 | Thêm / Sửa / Ngừng sử dụng hàng hóa | Implemented |
| 04–05 | Tra cứu hàng hóa / lô hàng | Implemented |
| 06 | Tiếp nhận hàng | Partially (POST chưa chạy) |
| 07–09 | Lô cần kiểm / Ghi nhận QC / Xác nhận QC | Implemented |
| 10 | Lập phiếu nhập kho | Partially (POST chưa chạy) |
| 11 | Lịch sử nhập kho | Implemented |
| 12–14 | Thêm / Sửa / Ngừng vị trí | Implemented |
| 15–16 | Tra cứu vị trí / Gán lô vào vị trí | Implemented (F-02 đã sửa, cần hồi quy) |
| 17 | Điều chuyển nội bộ | Implemented |
| 18–21 | YCXK: lập / sửa / tra cứu / duyệt 2 cấp | Implemented |
| 22–23 | FEFO / Phiếu xuất (QL→BGĐ duyệt) | Implemented |
| 24 | Lập biên bản kiểm kê | Implemented |
| 25 | Ghi nhận kết quả kiểm kê | Partially (F-03 snapshot) |
| 26 | Đối chiếu số liệu kiểm kê | Partially (POST chưa chạy) |
| 27 | Xử lý chênh lệch | Implemented (F-04 đã sửa) |
| 28 | Hàng bất thường / cách ly | Implemented |
| 29–30 | Tra cứu tồn kho / Báo cáo + KPI + FEFO | Implemented |

**Cập nhật 01/12/2026:** UC10/UC16 đổi thứ tự: phân bổ vị trí (UC16) trước, nhập kho chính thức (UC10) sau; UC22–23 phiếu xuất do QL kho lập; UC27 BGĐ duyệt. POST UC06/UC10/UC26 đã chạy bằng HTTP thật (xem FINAL_PRODUCT_REVIEW_REPORT).
