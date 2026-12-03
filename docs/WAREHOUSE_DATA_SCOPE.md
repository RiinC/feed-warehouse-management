# PHẠM VI DỮ LIỆU THEO KHO — FEEDWARE

Cập nhật: 30/11/2026 · Nguồn: `app/Models/PhamViKho.php`, `app/Models/PhanCongKho.php`, `app/Controllers/Controller.php`, `config/permissions.php`

## 1. Hai lớp kiểm soát (bắt buộc đồng thời)

1. **Quyền chức năng** — `config/permissions.php` + `core/Permission::can(module, action)`, kiểm tại `Router::dispatch()` cho mọi route (GET/POST).
2. **Phạm vi dữ liệu theo kho** — `PhamViKho::maKho()` / `Controller::warehouseScope()`, áp **trong SQL của Model**, không lọc ở giao diện.

```mermaid
flowchart TD
    U[Người dùng đăng nhập] --> R{Vai trò}
    R -->|admin| N[null: xem mọi kho<br/>không thao tác nghiệp vụ]
    R -->|director| N2[null: xem/duyệt theo ma trận]
    R -->|manager / warehouse| K1[NhanVien.maKho<br/>một kho cố định]
    R -->|inventory (QC)| K2[PhanCongKho đang hiệu lực<br/>chọn kho trong phiên]
    K1 --> S[Scope áp vào SQL]
    K2 --> S
    N --> S
    N2 --> S
```

## 2. Giá trị phạm vi và cách xử lý

| Giá trị | Ý nghĩa | Hệ quả |
|---|---|---|
| `null` | Không giới hạn kho | Admin/BGĐ xem toàn bộ |
| `'K......'` | Kho đang làm việc | Chỉ dữ liệu thuộc kho này |
| `''` | Vai trò bị giới hạn nhưng **chưa được phân công kho** | **Fail-closed**: không thấy dữ liệu kho nào; trang danh sách rỗng, thao tác nghiệp vụ bị từ chối |

## 3. Cơ chế xác định kho làm việc

- **Quản lý kho / Nhân viên kho**: `NhanVien.maKho` (1 người – 1 kho; CHECK `ck_NhanVien_5` bắt buộc).
- **Nhân viên QC**: bảng `PhanCongKho` (nhiều kho, có thời hạn `tuNgay/denNgay`, trạng thái `Đang hiệu lực/Đã kết thúc`).
  - `PhanCongKho::scopeForStaff()`: kho chọn trong phiên (`$_SESSION['khoLamViec']`, chỉ nhận kho đã được phân công) → nếu không có, dùng kho đầu tiên được phân công.
  - QC đổi kho bằng ô **“Kho làm việc”** trên thanh tiêu đề (POST `tai-khoan/kho-lam-viec`, có CSRF).
- **Ban giám đốc / Quản trị viên**: không gán kho (CHECK cấm), phạm vi `null`.

## 4. Áp dụng theo module (đã đối chiếu code)

| Module | Cách áp phạm vi |
|---|---|
| Hàng hóa | Lọc theo nhóm hàng suy từ `Kho.loaiKho` của kho người dùng |
| Lô hàng, Tồn kho, Vị trí | `maKho` trong truy vấn (join vị trí → khu vực → kho) |
| Tiếp nhận / Kho nhận chứng từ | Chỉ chứng từ có `maKhoNhan` = kho người dùng; chặn tiếp nhận sai kho (model) |
| Nhập kho, Gán lô, Điều chuyển | Kho lấy từ phân công; chặn vị trí/lô ngoài kho |
| Yêu cầu xuất kho | Danh sách/chi tiết/FEFO/lập phiếu lọc theo `PhieuYeuCauXuatKho.maKho` |
| Phiếu xuất kho | Kiểm tra lô/vị trí thuộc `PhieuXuatKho.maKho` khi duyệt và khi xuất |
| Kiểm kê | Biên bản theo kho người lập; nhân viên chỉ ghi nhận vị trí được giao |
| Hàng bất thường | Kho của lô/vị trí; nhân viên chỉ thấy bản ghi mình phát hiện |
| Báo cáo / Tồn kho | Manager: kho mình; BGĐ: toàn bộ; QC: kho đang làm việc |

## 5. Chống truy cập trái phép (IDOR)

Với mọi bản ghi nhận `id` từ URL/POST, backend kiểm **3 điều kiện**: (a) có quyền chức năng; (b) bản ghi thuộc phạm vi kho; (c) đúng trạng thái/người thao tác. Ví dụ đã cài: `PhieuYeuCauXuatKho::find($id, $scope)`, `BienBanKiemKe::canAccess()`, `PhieuXuatKho::approveDraft()` kiểm `maKho` của từng dòng tồn.

## 6. Trường hợp người dùng chưa được phân công kho

Không tự chọn kho mặc định, không trả về kho đầu tiên trong danh sách. Hệ thống: danh sách rỗng, thao tác nghiệp vụ bị chặn, thông báo yêu cầu quản trị phân công (`tai-khoan/phancong`).

## 7. Quy tắc quản trị phân công

- Admin: phân công cho mọi kho. Quản lý kho: **chỉ kho mình** (chặn ở `PhanCongKho::assign()`).
- Chỉ phân công cho vai trò **Nhân viên QC**; kết thúc phân công **không xoá** dòng (giữ lịch sử).
- Đổi vai trò/kho nhân sự: `Hệ thống → Nhân sự` (chỉ admin), có chặn tự đổi vai trò và hạ quyền admin cuối.
