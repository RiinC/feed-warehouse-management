# PERMISSION MATRIX (bản tiếp nhận)
Nguồn chuẩn: `docs/PERMISSION_MATRIX.md` (chi tiết theo module/action). Tóm tắt thực tế đang áp dụng:
| Vai trò | Phạm vi dữ liệu | Quyền chính |
|---|---|---|
| Quản trị viên | Toàn hệ thống | Xem mọi dữ liệu nghiệp vụ; quản trị tài khoản/nhân sự/phân quyền/phân công; **không** tạo/sửa/duyệt/thực hiện giao dịch kho |
| Quản lý kho | `NhanVien.maKho` (1 kho) | Duyệt YCXK cùng kho, duyệt điều chuyển, lập phiếu xuất (chờ BGĐ duyệt), kiểm kê, xử lý bất thường, phân công QC trong kho mình |
| Nhân viên kho | `NhanVien.maKho` | Lập YCXK, tiếp nhận, nhập kho, gán vị trí, thực hiện điều chuyển/xuất |
| Nhân viên QC | `PhanCongKho` (nhiều kho) | Xem tồn/lô trong kho được phân công; ghi nhận kết quả QC; không quản trị |
| Ban giám đốc | Toàn hệ thống (xem) | Duyệt YCXK/phiếu xuất do QL lập, duyệt phương án xử lý; không lập biên bản kiểm kê |
**Kiểm soát**: quyền chức năng tại `Router` (`config/permissions.php`); phạm vi kho tại `PhamViKho`/`warehouseScope()`; `''` (chưa phân công) → **fail-closed**. Admin được `view/inventory/history` + action hệ thống cấp riêng.

**Cập nhật 01/12/2026:** kiểm kê — đề xuất: QL kho + NV kho; phê duyệt: Ban giám đốc; thi hành: QL kho. Xuất kho — phiếu xuất & FEFO: chỉ QL kho (BGĐ duyệt); NV kho lập YCXK. Chi tiết: `docs/PERMISSION_MATRIX.md`.
