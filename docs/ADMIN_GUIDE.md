# HƯỚNG DẪN QUẢN TRỊ — FEEDWARE

Áp dụng cho Quản trị viên (giám sát hệ thống) và Quản lý kho (quản trị trong phạm vi kho).

## 1. Nguyên tắc phân quyền

| Nguyên tắc | Diễn giải |
|---|---|
| Quyền chức năng | Khai báo ở `config/permissions.php`, kiểm tra tại Router cho **mọi** route (GET/POST) |
| Phạm vi kho | Kiểm tra tại Model/Controller qua `PhamViKho::maKho()` — không lọc ở giao diện |
| Quản trị viên | **Chỉ xem** dữ liệu nghiệp vụ + quản trị; không tạo/sửa/duyệt/thực hiện giao dịch kho (G-6) |
| Quản lý kho | Chỉ dữ liệu kho mình; phân công QC chỉ trong kho mình |
| QC | Kho được phân công trong `PhanCongKho`; nhiều kho thì chọn kho làm việc trên thanh tiêu đề |

## 2. Phân công nhân viên QC theo kho (D-19)

1. Menu **Hệ thống → Phân công QC – kho**.
2. Chọn **Nhân viên QC**, **Kho**, có thể đặt **Từ ngày/Đến ngày** (để trống = không thời hạn).
3. Bấm **Lưu phân công**. Một nhân viên có thể có nhiều kho.
4. Kết thúc: bấm **Kết thúc** ở dòng tương ứng (giữ lịch sử, không xoá).

Lưu ý: QC chưa được phân công kho sẽ **không thấy dữ liệu** (fail-closed) — hệ thống không tự chọn kho.

## 3. Chỉ định kho nhận chứng từ (D-22)

1. Menu **Tiếp nhận hàng vào kho**.
2. Chứng từ hiển thị cột **Kho nhận**; nếu “Chưa chỉ định”, chọn kho và bấm **Chỉ định kho**.
3. Sau khi chỉ định **không đổi được** sang kho khác — muốn nhập nhiều kho phải tách chứng từ.

## 4. Duyệt phiếu (Ban giám đốc)

| Phiếu | Người lập | Người duyệt |
|---|---|---|
| Yêu cầu xuất kho (YCXK) | Nhân viên kho | Quản lý kho **cùng kho** hoặc BGĐ (`xuat-kho/yeu-cau/approve-director`) |
| YCXK do Quản lý kho lập | Quản lý kho | **Chỉ BGĐ** |
| Phiếu xuất kho do Quản lý kho lập | Quản lý kho | **Chỉ BGĐ** (`xuat-kho/phieu-xuat/approve`) — tồn kho chỉ trừ khi duyệt |
| Phiếu xuất kho do Nhân viên kho lập | Nhân viên kho | Không cần duyệt — trừ tồn ngay |

Hệ thống chặn **tự duyệt** ở cả YCXK và phiếu xuất (backend, không chỉ ẩn nút).

## 5. Tồn kho & hàng cách ly

- Tồn khả dụng = `soLuongTon − soLuongCachLy`.
- Ghi nhận hàng bất thường → số lượng vào `soLuongCachLy` (không xuất/điều chuyển/FEFO được).
- Xử lý trả NCC/tiêu hủy → giảm cả `soLuongTon` và `soLuongCachLy`; hạ cấp chất lượng → giải phóng cách ly.
- Cơ chế “giữ chỗ” (`soLuongDaGiu`) đã bị loại bỏ (C-6); giá trị hiện tại = 0.

## 6. Nhật ký & truy vết

| Dữ liệu | Nơi lưu |
|---|---|
| Biến động tồn | `LichSuBienDongTonKho` (chỉ ghi, trigger chặn UPDATE/DELETE) |
| Người lập/duyệt phiếu | Cột `maNhanVienLap`, `maNhanVienDuyet`, `ngayDuyet` trên phiếu |
| Phân công kho | `PhanCongKho` (kết thúc giữ lịch sử) |
| Thông báo | `ThongBao` (theo người nhận) |

## 7. Vận hành định kỳ

1. Sao lưu CSDL hằng ngày (`mysqldump`), giữ tối thiểu 7 bản gần nhất.
2. Kiểm tra chứng từ chưa chỉ định kho / YCXK chưa xác định kho (menu tương ứng).
3. Rà soát tồn kho theo báo cáo; chênh lệch phải xử lý qua kiểm kê + phương án được duyệt.
4. Kiểm tra tài khoản: khoá tài khoản nghỉ việc; không khoá tài khoản quản trị cuối cùng.

## 8. Cảnh báo đã biết

- `config/app.php` đang `debug => true` ⇒ **phải tắt** khi chạy thật.
- 6 chứng từ nhập và 7 YCXK mẫu chưa xác định kho — cần chỉ định/xử lý thủ công.
- Chưa có màn hình quản lý tài khoản đầy đủ (chỉ có trang phân công kho).
