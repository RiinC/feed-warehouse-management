# TEST DATA & DEMO GUIDE
## Tài khoản demo (dùng bộ hiện có; mật khẩu mẫu chỉ để trình diễn)
| Vai trò | Tài khoản | Phạm vi |
|---|---|---|
| Quản trị viên | `admin` | Xem toàn bộ + quản trị, không giao dịch kho |
| Ban giám đốc | `giamdoc` | Duyệt YCXK/phiếu xuất do QL lập; duyệt phương án xử lý |
| Quản lý kho | `qlkho01`…`qlkho06` | Mỗi người 1 kho K01–K06 |
| Nhân viên QC | `qc01`…`qc03` | Theo `PhanCongKho`, chọn kho ở thanh tiêu đề |
| Nhân viên kho | tài khoản NV kho | Kho được phân công |
## Dữ liệu mẫu hiện có
6 kho · 19 khu vực · 99 vị trí · 120 hàng hóa (5 nhóm) · 96 lô · 105 dòng tồn · 48 YCXK · 39 phiếu xuất · 32 biên bản kiểm kê; tổng tồn 282.505,5 kg, cách ly 436 kg.
## Kịch bản demo 10 bước
Xem `docs/FINAL_INSTALLATION_AND_DEMO_GUIDE.md §4`.
## Lưu ý
- Không dùng 5 YCXK nhiều phiếu xuất và 1 YCXK lệch trạng thái (F-05).
- Chứng từ/YCXK chưa xác định kho sẽ bị chặn — chỉ định kho trước khi demo luồng đó.