# FEATURE BACKLOG — chức năng chờ triển khai (FeedWare)

Tài liệu này ghi lại các route/trang con **đã gỡ khỏi Sidebar và khỏi bảng định tuyến** trong đợt tinh gọn điều hướng. Đây **không phải** danh sách chức năng bị hủy: nghiệp vụ vẫn thuộc phạm vi dự án, chỉ là chưa được cài đặt (hiện chỉ có trang giữ chỗ).

## Nguyên tắc điều hướng mới

- **Sidebar**: chỉ liệt kê nhóm/module chính (`config/menu-layout.php`), mỗi mục mở thẳng trang quản lý chính của module.
- **Trang quản lý chính**: nơi đặt mọi thao tác (Thêm mới ở đầu bảng; Xem/Sửa/Ngừng sử dụng… ở từng dòng; Modal/Drawer hoặc trang chi tiết). Nút thao tác hiển thị theo `can(module, action)`.
- **Breadcrumb**: `Tổng quan / <Module> / <Thao tác>` (`app/Helpers/breadcrumb.php`); cấp cha chỉ là liên kết khi vai trò hiện tại có quyền mở.
- **Phân quyền** không đổi: `config/permissions.php` và quyền gắn ở từng route (`routes/web.php`) vẫn là nơi quyết định; ẩn menu chỉ là giao diện, Router vẫn trả 403 ở backend.

## Cách khôi phục một chức năng

1. Bỏ comment dòng route tương ứng trong khối **CHỜ TRIỂN KHAI** cuối `routes/web.php` (Controller và View đã có sẵn khung).
2. Cài đặt Model/Controller/View; đặt nút thao tác vào trang chính của module, bọc bằng `if (can('<module>', '<action>'))`.
3. Với thao tác POST (lưu/sửa/ngừng sử dụng): thêm `$router->post(...)` cùng module + action để Router kiểm tra quyền và CSRF.
4. Xóa dòng tương ứng khỏi tài liệu này.

## Đã lập trình, CHỜ NGHIỆM THU (UC01–UC06)

Chưa coi là hoàn thành: xem `docs/KIEM-THU-UC01-UC06.md` (kết quả kiểm thử, kiểm thử thủ công còn lại, câu hỏi nghiệp vụ Q1–Q12).

| UC | Chức năng | Nơi thực hiện trong giao diện | Quyền |
|---|---|---|---|
| UC01 | Thêm thông tin hàng hóa | `hang-hoa` → nút "Thêm hàng hóa" (cửa sổ) · `POST hang-hoa/store` | `hang-hoa/create` |
| UC02 | Sửa thông tin hàng hóa | `hang-hoa` → "Sửa" ở từng dòng · `POST hang-hoa/update` | `hang-hoa/edit` |
| UC03 | Ngừng sử dụng hàng hóa | `hang-hoa` → "Ngừng sử dụng" ở từng dòng · `POST hang-hoa/stop` | `hang-hoa/stop` |
| UC04 | Tra cứu thông tin hàng hóa | `hang-hoa` (tìm kiếm, lọc, "Xem" chi tiết) | `hang-hoa/view` |
| UC05 | Tra cứu thông tin lô hàng | `lo-hang` (tìm kiếm, lọc, "Xem chi tiết") | `lo-hang/view` |
| UC06 | Tiếp nhận hàng vào kho | `tiep-nhan` → "Tiếp nhận" → xác nhận · `POST tiep-nhan/xac-nhan`, `tiep-nhan/luu` | `tiep-nhan/create` |

Ghi chú triển khai và giới hạn của CSDL `feed_wms`:
- **Lý do/ngày ngừng sử dụng hàng hóa**: CSDL không có cột riêng, nên được ghi vào cuối cột `moTa` dạng ` [Ngừng sử dụng dd/mm/yyyy HH:ii: lý do]` (kích hoạt lại thì tự bỏ). Nếu cần truy vấn/báo cáo theo lý do, nên bổ sung cột `ngayNgungSuDung`, `lyDoNgungSuDung` vào `HangHoa`.
- **Trạng thái hiển thị** theo tài liệu UC: "Đang sử dụng" = `Đang kinh doanh`; "Ngừng sử dụng" = `Đã ngừng sử dụng`.
- **Thời gian nhập/xuất** của hàng hóa lấy từ `LichSuBienDongTonKho` (lần nhập/xuất gần nhất); **số lượng tồn** cộng từ `TonKho` (kg).
- **Tiếp nhận (UC06)** tạo `PhieuTiepNhan` ('Chờ kiểm định') và mỗi dòng một `LoHang` ('Chờ kiểm tra', số lượng quy đổi ra kg); chưa ghi `TonKho` (thuộc bước nhập kho). Phiếu giao NCC chuyển 'Đang tiếp nhận' (một phần) hoặc 'Đã tiếp nhận'; phiếu yêu cầu nhập từ xưởng chuyển 'Đang nhập kho' (không theo dõi tiếp nhận một phần vì không có cột số lượng đã nhận). Chưa cập nhật "số lượng thực tế" của `KeHoachSanXuat` vì CSDL không liên kết phiếu xưởng với kế hoạch cụ thể.
- Nhân viên kho chỉ chọn được vị trí tạm trong kho của mình; quản trị viên chọn được mọi kho.

## Danh sách chờ triển khai

### Kiểm tra chất lượng  _(trang chính: `chat-luong`)_

| UC | Chức năng | Route (đang comment) | Quyền | Vai trò được phép* | Controller → View (còn nguyên) | Gợi ý bố trí trong trang chính |
|---|---|---|---|---|---|---|
| UC08 | Ghi nhận kết quả kiểm tra chất lượng | `chat-luong/record-result` | `chat-luong/record` | Quản trị viên, QC | `ChatLuongController::recordResult` → `app/Views/chat-luong/record-result.php` | Thao tác "Ghi nhận kết quả" theo dòng/lô cần xử lý |
| UC09 | Xác nhận kết quả kiểm tra chất lượng | `chat-luong/confirm-result` | `chat-luong/confirm` | Quản trị viên, Quản lý kho, QC | `ChatLuongController::confirmResult` → `app/Views/chat-luong/confirm-result.php` | Thao tác "Xác nhận kết quả" theo dòng |

### Nhập hàng vào kho › Nhập kho  _(trang chính: `nhap-kho`)_

| UC | Chức năng | Route (đang comment) | Quyền | Vai trò được phép* | Controller → View (còn nguyên) | Gợi ý bố trí trong trang chính |
|---|---|---|---|---|---|---|
| UC10 | Lập phiếu nhập kho | `nhap-kho/create` | `nhap-kho/create` | Quản trị viên, Nhân viên kho, QC | `NhapKhoController::create` → `app/Views/nhap-kho/create.php` | Nút "Thêm mới" phía trên bảng → Modal/Drawer (hoặc trang form) — chỉ hiện khi có quyền |

### Quản lý kho › Điều chuyển nội bộ  _(trang chính: `dieu-chuyen`)_

| UC | Chức năng | Route (đang comment) | Quyền | Vai trò được phép* | Controller → View (còn nguyên) | Gợi ý bố trí trong trang chính |
|---|---|---|---|---|---|---|
| UC17 | Lập phiếu điều chuyển | `dieu-chuyen/create` | `dieu-chuyen/create` | Quản trị viên, Nhân viên kho | `DieuChuyenController::create` → `app/Views/dieu-chuyen/create.php` | Nút "Thêm mới" phía trên bảng → Modal/Drawer (hoặc trang form) — chỉ hiện khi có quyền |

### Quản lý vị trí lưu trữ  _(trang chính: `vi-tri-luu-tru`)_

| UC | Chức năng | Route (đang comment) | Quyền | Vai trò được phép* | Controller → View (còn nguyên) | Gợi ý bố trí trong trang chính |
|---|---|---|---|---|---|---|
| UC12 | Thêm thông tin vị trí lưu trữ | `vi-tri-luu-tru/create` | `vi-tri-luu-tru/create` | Quản trị viên, Quản lý kho | `ViTriLuuTruController::create` → `app/Views/vi-tri-luu-tru/create.php` | Nút "Thêm mới" phía trên bảng → Modal/Drawer (hoặc trang form) — chỉ hiện khi có quyền |
| UC13 | Sửa thông tin vị trí lưu trữ | `vi-tri-luu-tru/edit` | `vi-tri-luu-tru/edit` | Quản trị viên, Quản lý kho | `ViTriLuuTruController::edit` → `app/Views/vi-tri-luu-tru/edit.php` | Nút "Sửa" ở từng dòng → Modal/Drawer |
| UC14 | Ngừng sử dụng vị trí lưu trữ | `vi-tri-luu-tru/stop-using` | `vi-tri-luu-tru/stop` | Quản trị viên, Quản lý kho | `ViTriLuuTruController::stopUsing` → `app/Views/vi-tri-luu-tru/stop-using.php` | Nút "Ngừng sử dụng" ở từng dòng, có hộp thoại xác nhận |

### Xuất kho  _(trang chính: `xuat-kho/yeu-cau`)_

| UC | Chức năng | Route (đang comment) | Quyền | Vai trò được phép* | Controller → View (còn nguyên) | Gợi ý bố trí trong trang chính |
|---|---|---|---|---|---|---|
| UC18 | Lập yêu cầu xuất kho | `xuat-kho/yeu-cau/create` | `xuat-kho/request` | Quản trị viên, Nhân viên kho | `XuatKhoController::createRequest` → `app/Views/xuat-kho/yeu-cau/create.php` | Nút "Thêm mới" phía trên bảng → Modal/Drawer (hoặc trang form) — chỉ hiện khi có quyền |
| UC19 | Sửa yêu cầu xuất kho | `xuat-kho/yeu-cau/edit` | `xuat-kho/request` | Quản trị viên, Nhân viên kho | `XuatKhoController::editRequest` → `app/Views/xuat-kho/yeu-cau/edit.php` | Nút "Sửa" ở từng dòng → Modal/Drawer |
| UC21 | Phê duyệt yêu cầu xuất kho | `xuat-kho/yeu-cau/approve` | `xuat-kho/approve` | Quản trị viên, Quản lý kho | `XuatKhoController::approveRequest` → `app/Views/xuat-kho/yeu-cau/approve.php` | Nút "Phê duyệt" ở từng dòng yêu cầu (chỉ người có quyền approve) |
| UC22 | Đề xuất lô hàng xuất kho theo FEFO | `xuat-kho/fefo` | `xuat-kho/fefo` | Quản trị viên, Nhân viên kho | `XuatKhoController::fefo` → `app/Views/xuat-kho/fefo.php` | Khối đề xuất lô FEFO trong luồng lập phiếu xuất (không cần trang riêng) |
| UC23 | Lập phiếu xuất kho | `xuat-kho/phieu-xuat` | `xuat-kho/issue` | Quản trị viên, Nhân viên kho | `XuatKhoController::issue` → `app/Views/xuat-kho/phieu-xuat.php` | Thao tác "Lập phiếu xuất" từ yêu cầu đã duyệt (theo dòng) |

### Kiểm kê  _(trang chính: `kiem-ke`)_

| UC | Chức năng | Route (đang comment) | Quyền | Vai trò được phép* | Controller → View (còn nguyên) | Gợi ý bố trí trong trang chính |
|---|---|---|---|---|---|---|
| UC24 | Lập biên bản kiểm kê | `kiem-ke/create` | `kiem-ke/create` | Quản trị viên, Quản lý kho | `KiemKeController::create` → `app/Views/kiem-ke/create.php` | Nút "Thêm mới" phía trên bảng → Modal/Drawer (hoặc trang form) — chỉ hiện khi có quyền |
| UC25 | Ghi nhận kết quả kiểm kê | `kiem-ke/record-result` | `kiem-ke/record` | Quản trị viên, Quản lý kho, QC | `KiemKeController::recordResult` → `app/Views/kiem-ke/record-result.php` | Thao tác "Ghi nhận kết quả" theo dòng/lô cần xử lý |
| UC26 | Đối chiếu số liệu kiểm kê | `kiem-ke/reconcile` | `kiem-ke/reconcile` | Quản trị viên, Quản lý kho | `KiemKeController::reconcile` → `app/Views/kiem-ke/reconcile.php` | Bước/Tab "Đối chiếu" trong trang Kiểm kê |
| UC27 | Xử lý chênh lệch kiểm kê | `kiem-ke/handle-discrepancy` | `kiem-ke/handle` | Quản trị viên, Quản lý kho | `KiemKeController::handleDiscrepancy` → `app/Views/kiem-ke/handle-discrepancy.php` | Bước/Tab "Xử lý chênh lệch" trong trang Kiểm kê |

### Báo cáo  _(trang chính: `bao-cao`)_

| UC | Chức năng | Route (đang comment) | Quyền | Vai trò được phép* | Controller → View (còn nguyên) | Gợi ý bố trí trong trang chính |
|---|---|---|---|---|---|---|
| UC30 | Báo cáo tồn kho | `bao-cao/inventory` | `bao-cao/view` | Quản trị viên, Quản lý kho, Ban giám đốc | `BaoCaoController::inventory` → `app/Views/bao-cao/inventory.php` | Tab báo cáo "Tồn kho" trong trang Báo cáo |
| UC30 | Báo cáo hạn sử dụng theo FEFO | `bao-cao/expiry-fefo` | `bao-cao/view` | Quản trị viên, Quản lý kho, Ban giám đốc | `BaoCaoController::expiryFefo` → `app/Views/bao-cao/expiry-fefo.php` | Tab báo cáo "Hạn sử dụng (FEFO)" trong trang Báo cáo |

\* Lấy từ `config/permissions.php` tại thời điểm tái cấu trúc; Quản trị viên luôn được phép.

## Mục Sidebar đã loại bỏ (thao tác trở thành nút trong trang chính)

Lập phiếu nhập kho · Ghi nhận/Xác nhận kết quả kiểm tra chất lượng · Thêm/Sửa/Ngừng sử dụng vị trí lưu trữ · Lập phiếu điều chuyển · Lập/Sửa/Phê duyệt yêu cầu xuất kho · Đề xuất lô FEFO · Lập phiếu xuất kho · Lập biên bản/Ghi nhận/Đối chiếu/Xử lý chênh lệch kiểm kê · Báo cáo tồn kho/Báo cáo hạn sử dụng (thành tab trong Báo cáo).

## Ghi nhận cần xác nhận thêm (chưa tự suy đoán)

1. **Vai trò QC không có quyền `nhap-kho/view`** (chỉ `create`, `history`): Sidebar của QC trỏ mục "Nhập kho" tới `nhap-kho/history`. Nếu muốn QC vào trang `nhap-kho`, cần quyết định thay đổi ma trận quyền (đang giữ nguyên).
2. **Quyền `kiem-ke` cho vai trò QC** chỉ có `view` và `record`, trong khi schema `feed_wms` không còn vai trò "Nhân viên kiểm kê" riêng; việc ai được kiểm kê cần chốt lại với nghiệp vụ.
3. **Hai trang báo cáo** (`bao-cao/inventory`, `bao-cao/expiry-fefo`) đang được coi là tab của trang Báo cáo; nếu thực tế là hai báo cáo độc lập cần menu riêng thì cần xác nhận.
4. **Xuất kho**: trang chính được chọn là `xuat-kho/yeu-cau` (danh sách yêu cầu xuất kho), vì module không có trang tổng hợp riêng.
5. **Quản lý kho** hiện không có mục Sidebar "Kiểm tra chất lượng"/"Tồn kho" dù có quyền xem (theo bố cục cũ, vẫn truy cập qua Tổng quan) — giữ nguyên.

---

## CẬP NHẬT 30/11/2026 — Trạng thái thực tế sau review PROMPT 1–2

> Phần trên được **giữ nguyên làm lịch sử**. Mục này thay thế cách hiểu "chờ triển khai" đối với các UC đã có route trong `routes/web.php`. Nguồn quyết định: `docs/BUSINESS_DECISIONS.md`; chi tiết: `docs/USE_CASE_REVIEW_MATRIX.md`.

### 1. Đã có route + Controller/Model/View (không còn "chờ triển khai")

| UC | Route đã đăng ký | Ghi chú trạng thái |
|---|---|---|
| UC01–UC03 | `hang-hoa/store|update|stop` | Chạy; còn D-12 (cột ngừng SD) và D-18 (admin) |
| UC04–UC05 | `hang-hoa`, `lo-hang` | Chạy; có phạm vi kho |
| UC06 | `tiep-nhan/xac-nhan`, `tiep-nhan/luu` | Chạy; **cần D-21/D-22** |
| UC07–UC09 | `chat-luong`, `chat-luong/record-result`, `chat-luong/confirm-result` | Chạy; **cần D-07/D-19** |
| UC10–UC11 | `nhap-kho/create`, `nhap-kho/history` | Chạy; **cần D-07**, mã phiếu theo ngày |
| UC12–UC15 | `vi-tri-luu-tru` (+ create/edit/stop/detail) | Chạy |
| UC16 | `gan-lo-hang`, `gan-lo-hang/assign` | Chạy; **lỗi N2 (không chuyển tồn)** |
| UC17 | `dieu-chuyen/*` | Chạy, đạt chuẩn mẫu |
| UC18–UC23 | `xuat-kho/*` | Chạy; **cần D-04/D-05/D-20/D-23** |
| UC24–UC27 | `kiem-ke/*` | Chạy; **cần N3/N4/N5 + D-06** |
| UC28 | `hang-bat-thuong/*` | Chạy; **cần D-23** |
| UC29 | `ton-kho`, `ton-kho/detail`, `ton-kho/print` | Chạy |
| UC30 | `bao-cao`, `bao-cao/send|history|detail|read|delete` | Chạy; `expiry-fefo` **chưa có nghiệp vụ** |

### 2. Backlog mới phát sinh từ quyết định (chưa triển khai)

| Mã | Hạng mục | Quyết định | Ưu tiên |
|---|---|---|---|
| BL-D18 | Tách quyền admin thành view-only + quản trị; bỏ wildcard; bỏ admin bypass trong Model | D-18 | P1 |
| BL-D19 | Bảng phân công QC–kho + chọn kho làm việc theo phiên + lọc dữ liệu chất lượng theo kho | D-19 | P1 |
| BL-D20 | `PhieuYeuCauXuatKho.maKho` + phân cấp duyệt NV→QL/BGĐ, QL→BGĐ + chống tự duyệt | D-20, D-04, D-05 | P1 |
| BL-D21 | Liên kết `PhieuYeuCauNhapKho.maKeHoach` (nếu chốt) + truy xuất nguồn sản xuất | D-21 | P2 |
| BL-D22 | `maKhoNhan` trên chứng từ + chức năng "chỉ định kho nhận" + chặn nhận chéo kho | D-22 | P1 |
| BL-D23 | Giữ riêng hàng bất thường (`soLuongCachLy`) + loại khỏi tồn khả dụng + giải phóng khi xử lý | D-23 | P1 |
| BL-N2 | Thống nhất mô hình vị trí thực: gán vị trí phải chuyển tồn (hoặc bỏ tính kép `LuuKho`) | N2 | P1 |
| BL-N3 | Bổ sung `canAccess` + scope cho xử lý chênh lệch kiểm kê | N3 | P1 |
| BL-N4 | Kiểm kê dùng `SnapshotTonKhoKiemKe` khi ghi kết quả | N4 | P2 |
| BL-N5 | Chặn đóng biên bản khi còn chênh lệch/phương án chưa xử lý | N5 | P2 |
| BL-D07 | Nhập kho/QC cho đủ 5 nhóm hàng (bỏ hard-code NL/TP; mở rộng tiêu chí Bao bì/BTP) | D-07 | P2 |
| BL-D06 | Bỏ hard-code loại trừ K05 khỏi kiểm kê | D-06 | P2 |
| BL-D12 | Thêm cột ngày/lý do ngừng sử dụng hàng hóa | D-12 | P3 |
| BL-D13 | Triển khai quản lý tài khoản/nhân sự/phân công kho | D-13 | P2 |
| BL-D14 | Số liệu Tổng quan + báo cáo hạn dùng FEFO | D-14 | P3 |
| BL-UX1 | STT liên tục + "Hiển thị x–y / N" + giữ bộ lọc + empty state 6 trạng thái | UX spec | P2 |
| BL-UX2 | Câu xác nhận động (số lượng/vị trí/kho) | UX spec | P3 |
| BL-DOC1 | Đồng bộ tài liệu theo code; dọn khối "CHỜ TRIỂN KHAI" đã chạy; bổ sung đặc tả Use Case | N11 | P2 |

### 3. Ghi chú điều hướng

- Các UC đã triển khai vẫn giữ nguyên nguyên tắc "thao tác là nút trong trang quản lý chính" (không thêm mục Sidebar riêng).
- Bổ sung chức năng mới (chỉ định kho nhận, phân công QC, quản lý tài khoản) sẽ là **trang quản lý chính mới** khi được duyệt, không gộp vào thao tác dòng.

---

## CẬP NHẬT 30/11/2026 (lần 2) — Chốt C-1 → C-7 và Q-C6/Q-C7/Q-PM1→4

> Nguồn: `docs/BUSINESS_DECISIONS.md §5`, `docs/INTEGRATION_IMPLEMENTATION_PLAN.md`. Các mục dưới đây **bổ sung** backlog, không thay thế lịch sử phía trên.

| Mã | Hạng mục | Quyết định | Ưu tiên | Trạng thái |
|---|---|---|---|---|
| BL-C1 | Thêm `TonKho.soLuongCachLy` + sửa mọi công thức tồn khả dụng (`ton − cachLy`) | C-1/Q-C6 | P0 | Chờ Đợt 4 |
| BL-C1b | Ghi nhận/giải phóng cách ly khi hàng bất thường; FEFO/xuất loại phần cách ly | C-1 | P0 | Chờ Đợt 4–7 |
| BL-C2 | Bảng `PhanCongKho`; màn hình phân công QC (Admin + Quản lý kho); chọn kho làm việc | C-2 | P1 | Chờ Đợt 4–5 |
| BL-C3 | `maKhoNhan` trên chứng từ + màn hình **chỉ định kho nhận** + chặn hai kho cùng nhận | C-3 | P1 | Chờ Đợt 4–5 |
| BL-C4 | `PhieuYeuCauNhapKho.maKeHoach`; `ChiTietKeHoachSanXuat.loaiDong` thêm `BanThanhPham` | C-4/Q-PM4 | P2 | Chờ Đợt 4 |
| BL-C5 | `PhieuYeuCauXuatKho.maKho`; backfill theo bằng chứng; màn hình “xác nhận kho” cho phiếu thiếu kho; chặn duyệt/xuất | C-5 | P0 | Chờ Đợt 4–5 |
| BL-C6 | Đối soát + chuyển đổi 1.100 kg `soLuongDaGiu` & 46 `DeXuatLoHang`; **loại bỏ cơ chế giữ chỗ** | C-6/Q-C6 | P0 | Chờ Đợt 4 |
| BL-C7 | Admin view-only: bỏ wildcard, khai báo `view` toàn bộ phiếu/báo cáo, bỏ admin bypass, test 403 | C-7/Q-C7 | P1 | Chờ Đợt 5 |
| BL-PM1 | Chạy `cap-nhat-db-cu.sql` trên **bản sao backup**; xác nhận 2 bảng + 2 cột + CHECK | Q-PM1 | P0 | Chờ Đợt 4 |
| BL-PM2 | `git rm --cached feedware-github` (giữ lịch sử) | Q-PM2 | P2 | Chờ xác nhận thời điểm |
| BL-PM3 | Tích hợp `PhamViKiemKe`/`SnapshotTonKhoKiemKe` (sinh snapshot + đánh dấu vị trí) | Q-PM3 | P1 | Chờ Đợt 4/7 |
| BL-PM8 | Chuyển 4 SQL từ `KiemKeController` sang Model/DanhMuc | PM-003 | P2 | Chờ Đợt 7 |
| BL-PM9 | `debug=false` + checklist phát hành | PM-009 | P1 | Chờ Đợt 8 |
| BL-PM10 | Đồng bộ README/docs theo trạng thái thật | PM-010 | P2 | Chờ Đợt 8 |

### Ghi chú thay đổi so với backlog cũ

- **BL-D09 (giữ chỗ)**: **đóng** — không triển khai; thay bằng BL-C6 (chuyển đổi dữ liệu).
- **BL-D23**: chốt `soLuongCachLy`; công thức không trừ `soLuongDaGiu`.
- **BL-D18**: admin được xem **toàn bộ phiếu và báo cáo** (Q-C7), không chỉ một số module.
- **BL-D19**: bổ sung quyền phân công cho **Quản lý kho** (không chỉ admin).
- **BL-D20**: bổ sung trạng thái “chờ xác nhận kho” cho phiếu thiếu kho (C-5).
- **BL-D21**: chốt thêm `maKeHoach` và giá trị `BanThanhPham`.
- **BL-D22**: chốt quan hệ 1 phiếu – 1 kho nhận.
- **BL-UX1**: giữ nguyên; bổ sung hiển thị “cách ly/khả dụng” và “kho đang làm việc”.

### Chốt G-1 → G-7 (30/11/2026)

- **G-1:** dòng giữ chỗ không xác định → giữ nguyên, đánh dấu cần đối soát, chặn chuyển đổi.
- **G-2:** chỉ chạy migration trên CSDL chính sau khi test bản sao + backup + xác nhận thời điểm.
- **G-3:** `git rm --cached feedware-github` trước bàn giao, bảo toàn lịch sử.
- **G-4:** BGĐ có route/action + permission duyệt YCXK riêng (`xuat-kho/approve-director` đề xuất).
- **G-5:** Báo cáo là **menu riêng**, không phải tab → giữ/khôi phục view báo cáo.
- **G-6:** Admin `view` toàn bộ phiếu/báo cáo, không thao tác.
- **G-7:** CSDL `BanThanhPham`, nhãn “Bán thành phẩm”; chỉ thêm dòng BTP khi D-21 xác nhận.

### Batch 1 — đã triển khai (30/11/2026)

- **A-04**: trang 403 hiển thị lý do cụ thể (`Controller::forbidden` + `ErrorController::show`).
- **A-01**: bỏ đọc `$_GET` trong view chi tiết báo cáo; Controller truyền biến.
- **PM-003**: chuyển 4 SQL trong `KiemKeController` sang `DanhMuc`/`TonKho`.
- Chi tiết: `docs/BATCH_1_REPORT.md`. Không đổi CSDL/quyền/route.

### Batch 2 — đã kiểm thử trên bản sao (30/11/2026)

- Tạo `feed_wms_test_b2`, chạy `cap-nhat-db-cu.sql` với tên CSDL thay thế (phương án B).
- Kết quả: 42 bảng, đủ cột/bảng/CHECK mới; dữ liệu nguyên vẹn. **CSDL chính đã backup và migrate thành công.**
- Chi tiết: `docs/BATCH_2_REPORT.md`.

### Batch 3A — admin view-only (30/11/2026)

- `Permission`: admin chỉ `view/inventory/history`; bỏ ngoại lệ admin trong kiểm kê/QC.
- Admin xem được báo cáo/lịch sử; không ghi/duyệt.
- Chi tiết: `docs/BATCH_3A_REPORT.md`. 3B (phạm vi kho) chờ migration CSDL chính.

### Batch 3B — hạ tầng CSDL (30/11/2026)

- Backup `feed_wms` → `database/backups/feed_wms_before_3b_20261130.sql`.
- Migrations: `PhanCongKho`, `YCXK.maKho`, `maKhoNhan` (2 bảng), `TonKho.soLuongCachLy`.
- Backfill: 36/48 YCXK có kho; **12 phiếu NULL** chờ xác nhận; giữ chỗ 1.100 kg không chuyển đổi.
- **Code sử dụng cột/bảng mới chưa triển khai** (Batch 3C/4). Chi tiết: `docs/BATCH_3B_SCHEMA_REPORT.md`.

### Batch 3C — YCXK theo kho, backend (30/11/2026)

- Lập YCXK gán `maKho` theo phân công; chặn phiếu thiếu kho ở sửa/duyệt/từ chối/FEFO/xuất.
- Chống tự duyệt YCXK; duyệt/từ chối kiểm tra phạm vi kho của quản lý.
- Còn: UI hiển thị kho, màn hình xác nhận kho cho 12 phiếu NULL, D-04/G-4, D-19/D-22/C-1.








### Batch 3D — Phê duyệt 2 cấp & phạm vi kho YCXK (30/11/2026)

- **Đã làm:** route/quyền `xuat-kho/approve-director`; QL kho lập → BGĐ duyệt; NV lập → QL kho hoặc BGĐ duyệt; chống tự duyệt; danh sách/chi tiết/FEFO/lập phiếu lọc theo kho; thông báo đúng cấp duyệt; seed bổ sung `maKho` cho YCXK.
- **Còn:** 7 YCXK demo trải 2 kho (`maKho = NULL`) cần chọn A/B/C; Q4 cách ly (`soLuongCachLy` trong mọi truy vấn khả dụng); Q5 chuyển 1.100 kg giữ chỗ; luồng BGĐ duyệt **phiếu xuất kho** (cần trạng thái mới + migration).
- Chi tiết: `docs/BATCH_3D_REPORT.md`.

### Batch 3E — Hàng cách ly & giải phóng giữ chỗ (30/11/2026)

- **Đã làm:** toàn bộ tồn khả dụng = `soLuongTon − soLuongCachLy`; ghi nhận HBT tăng cách ly; trả NCC/tiêu hủy giảm cả tồn và cách ly; hạ cấp chất lượng giải phóng cách ly; giải phóng 1.100 kg giữ chỗ (`soLuongDaGiu` → 0); backfill 436 kg cách ly từ HBT đang mở.
- **Số liệu sau batch:** tồn 282.505,5 kg · cách ly 436 kg · khả dụng 282.069,5 kg · giữ chỗ 0.
- **Còn:** Batch 3F — phiếu xuất kho do QL lập → BGĐ duyệt (cần migration mở CHECK trạng thái + tách luồng trừ tồn).
- Chi tiết: `docs/BATCH_3E_REPORT.md`.


### Batch 3F — Phiếu xuất kho do Quản lý lập → Ban giám đốc duyệt (30/11/2026)

- **Đã làm:** `issueDraft()` (lập phiếu “Chờ duyệt”, **chưa trừ tồn**), `approveDraft()` (BGĐ duyệt: kiểm tra lại tồn khả dụng/hạn/QC/kho, trừ tồn đúng 1 lần, ghi sổ cái, chuyển phiếu + YCXK), `rejectDraft()`; trang duyệt cho BGĐ; route/quyền `issue-approve`; migration 09 mở CHECK + `maNhanVienDuyet`/`ngayDuyet`.
- **Đã kiểm thử end-to-end trên bản sao:** lập nháp không đổi tồn; tự duyệt bị chặn; BGĐ duyệt trừ đúng 3 kg và YCXK → “Đã xuất kho”.
- **Còn:** D-19 (màn hình phân công QC–kho), D-22 (chỉ định kho nhận chứng từ), chuẩn UX danh sách (STT/dòng tổng/bộ lọc), bộ tài liệu nghiệm thu.
- Chi tiết: `docs/BATCH_3F_REPORT.md`.




### Batch 4 — Phân công QC theo kho (30/11/2026)

- **Đã làm:** bảng `PhanCongKho` có model + trang phân công (admin toàn bộ, quản lý kho mình); QC vào nhóm vai trò bị giới hạn kho (`PhamViKho` + `warehouseScope`); chọn kho làm việc trong phiên; phân công có thời hạn, kết thúc giữ lịch sử; backfill 6 phân công theo bằng chứng kiểm định.
- **Ảnh hưởng:** QC chỉ thấy dữ liệu kho được phân công; QC chưa phân công → không thấy dữ liệu (fail-closed).
- **Còn:** D-22 (kho nhận chứng từ), control chọn kho cho QC trên giao diện, chuẩn UX danh sách, bộ tài liệu nghiệm thu.

### Batch 5 — Kho nhận chứng từ (30/11/2026)

- **Đã làm:** mỗi chứng từ nhập chỉ thuộc **một kho nhận**; danh sách chứng từ lọc theo kho của người dùng; chặn tiếp nhận khi chưa chỉ định kho hoặc sai kho; form “Chỉ định kho” ngay trên danh sách (Admin mọi kho, Quản lý kho mình); backfill theo bằng chứng (PG 43→1, YCNK 57→5 còn NULL).
- **Còn:** control “kho làm việc” cho QC trên giao diện, chuẩn UX danh sách (STT/dòng tổng/bộ lọc), bộ tài liệu nghiệm thu.
- Chi tiết: `docs/BATCH_5_REPORT.md`.

- Chi tiết: `docs/BATCH_4_REPORT.md`.

### Batch 6 — Chuẩn UX danh sách & chọn kho làm việc (30/11/2026)

- **Đã làm:** dòng “Hiển thị x–y trong tổng số N” tự động cho mọi danh sách dùng `render_pagination()`; **STT liên tục** tự tính theo `?page=`; QC nhiều kho chọn **Kho làm việc** ngay trên thanh tiêu đề (POST có CSRF, backend kiểm tra phân công).
- **Còn:** empty state phân biệt “chưa phân công kho” ở từng view; giữ bộ lọc khi mở chi tiết ở vài module.
- Chi tiết: `docs/BATCH_6_REPORT.md`.

### Batch 7 — Bộ tài liệu bàn giao (30/11/2026)

- Đã tạo: `docs/INSTALLATION_GUIDE.md`, `docs/ADMIN_GUIDE.md`, `docs/USER_GUIDE.md`, `docs/SYSTEM_TEST_REPORT.md`.
- Báo cáo kiểm thử ghi rõ phần **đã chạy** (Pass) và phần **chưa chạy** (HTTP/UI/đồng thời) cùng 11 kịch bản cần chạy trước nghiệm thu và 5 rủi ro còn mở.


### Batch 8 — Đối soát sổ cái (30/11/2026)

- **Đã làm:** migration 12 bổ sung tồn đích cho phiếu điều chuyển “Đã hoàn tất” thiếu dòng tồn (`PDC2611070002`, 300 kg) và hạ tồn nguồn về số dư sổ cái → **0 dòng lệch**, tổng tồn **282.505,5 kg không đổi**. Bỏ 1 mục menu trỏ route không tồn tại.
- Chi tiết: `docs/BATCH_8_REPORT.md`.

### Batch 9 — Cấu hình triển khai & kiểm thử phân quyền (30/11/2026)

- **Đã làm:** `debug` mặc định **false** (bật bằng `FW_DEBUG=1`); kiểm thử render thật 13 đường dẫn × 4 vai trò → **13/13 đúng kỳ vọng** (403 ngoài quyền, 200 trong quyền, không lỗi 500).
- **Còn:** submit form/CSRF trên trình duyệt, kiểm thử đồng thời, responsive.
- Chi tiết: `docs/BATCH_9_REPORT.md`.

### Batch 10 — Đồng bộ UI & quản trị tài khoản (30/11/2026)

- **UI:** chuẩn hóa `.inline-form`, `.text-muted`, `.result-summary`, `.cell-actions` ở `components.css`; sửa khối thông tin phiếu xuất sang `dl.detail-grid`; bảng tài khoản dùng đúng bộ thành phần chung.
- **Sửa lỗi:** `/tiep-nhan` 500 (kiểu dữ liệu `DanhMuc::kho()`); admin bị 403 ở chức năng quản trị do `Permission::can()` chặn mọi action ngoài view; `khoKiemKe()` loại trừ K05 sai (đã sửa theo Q6/Q17).
- **Quản trị tài khoản (R-05 → RESOLVED):** danh sách + lọc + phân trang, cấp tài khoản (`TK######`), đổi tên đăng nhập, đặt lại mật khẩu (password_hash), khóa/mở khóa; chặn khóa chính mình và admin cuối cùng; chỉ ROLE_ADMIN.
- **Kiểm thử:** admin 200 ở 3 trang tài khoản; manager/QC bị 403 đúng; model khóa/mật khẩu Pass trên bản sao.
- Chi tiết: `docs/BATCH_10_REPORT.md`.


### Batch 11 — Lọc tài khoản, quản lý nhân sự & trang phân quyền (30/11/2026)

- **Sửa lỗi lọc:** bộ lọc vai trò lấy từ CSDL (`NhanVien::roleOptions`) thay vì nhãn cấu hình (QC 23 → **3** dòng); thêm lọc theo kho; hiển thị **tên kho** cạnh mã kho.

### Batch 13 — G-01: 5 tài liệu bàn giao bắt buộc (30/11/2026) — **DONE**

- Đã tạo: `docs/SYSTEM_ARCHITECTURE.md`, `docs/DESIGN_SYSTEM.md`, `docs/DATABASE_DOCUMENTATION.md`, `docs/WAREHOUSE_DATA_SCOPE.md`, `docs/APPROVAL_WORKFLOW.md` — tổng hợp từ mã nguồn + CSDL hiện tại, có sơ đồ Mermaid (kiến trúc, luồng request, ERD, phạm vi kho, state YCXK/phiếu xuất, luồng kiểm kê).
- Mỗi tài liệu ghi rõ phần đã triển khai và phần còn hạn chế (không mô tả chức năng chưa có).
- Trạng thái các gap còn lại: **G-02 PENDING**, **G-03 BLOCKED** (thiếu môi trường trình duyệt), **G-04 PENDING** — chi tiết kế hoạch trong `PROMPT_COMPLIANCE_AUDIT.md`.

### Batch 15 — G-02: Nhập kho & QC cho 5 nhóm hàng (30/11/2026) — **DONE**

- **Migration 13** `database/migrations/20261130_13_tieuchi_5nhom.sql`: mở `ck_TieuChiKiemTra_3` cho `'Bao bì'`, `'Bán thành phẩm'`; thêm 8 tiêu chí QC (4 Bao bì: kích thước/in ấn, độ bền, màu sắc, số lượng; 4 BTP: độ ẩm, độ mịn, cảm quan, tạp chất). Đã chạy **bản sao → CSDL chính**, có backup `feed_wms_before_g02_20261130.sql`.
- **Code:** thêm `HangHoa::khoTuongThich()` — BTP lưu tại **kho Nguyên liệu** (và kho Tổng hợp), không tạo kho BTP riêng; bỏ whitelist NL/TP tại `LoHang` (7 truy vấn), `NhapKho` (điều kiện kho), `ChatLuong` (2 điều kiện + kiểm tra kho tương thích).
- **Kiểm chứng:** tiêu chí QC theo nhóm — Bao bì **8** (4 chung + 4 riêng), Bán thành phẩm **8**; ánh xạ kho đúng cho cả 5 nhóm (`BTP → Nguyên liệu, Tổng hợp`); `php -l` Pass.
- **Lưu ý:** báo cáo tồn kho giữ cột `loaiHangHoa` nên vẫn **phân biệt BTP và Nguyên liệu** dù cùng kho.


### Batch 14 — G-04 (KPI + FEFO) & G-03 (kiểm thử) — 30/11/2026

- **G-04 DONE:** `app/Models/ThongKe.php` (`kpi()` 8 chỉ số, `expiryFefo()` + `hanLabels()`), `app/Controllers/ThongKeController.php`, views `thong-ke/index.php` (KPI + CSS `.kpi-grid`) và `thong-ke/expiry-fefo.php` (bảng HSD + 4 trạng thái + bộ lọc), route `thong-ke` & `bao-cao/han-su-dung`, menu Báo cáo.
  - Số liệu thật: toàn hệ thống **46 mã hàng / 85 lô / 282.505,5 kg / cách ly 436 kg / sắp hết hạn 3 / hết hạn 8 / YCNK chờ 2 / YCXK chờ 8**; phạm vi K01 = 171.123 kg; scope không hợp lệ = 0 (fail-closed).
  - FEFO: 101 dòng, phân loại 90 bình thường / 3 sắp hết hạn / 8 hết hạn / 0 không HSD; dòng đầu là lô hết hạn (−42 ngày) ⇒ sắp xếp FEFO đúng.
- **G-03 PARTIAL/BLOCKED:** CSRF 3/3 PASS; tồn âm 0; cách ly ≤ tồn 0; sổ cái lệch 0; **phát hiện 5 YCXK có nhiều phiếu xuất + 1 YCXK “Đã duyệt” đã có phiếu** (dữ liệu mẫu, cần chủ dự án quyết định dọn). UI/POST/đồng thời **BLOCKED** (không có trình duyệt) — chi tiết `docs/QA_G03_BROWSER_TEST_REPORT.md`.
- **G-02 PENDING:** chưa triển khai (cần migration mở CHECK tiêu chí QC + ánh xạ nhóm hàng ↔ loại kho + bổ sung tiêu chí Bao bì/BTP).


- **Quản lý nhân sự (mới):** danh sách + lọc + thêm nhân viên (quản lý kho bắt buộc kho; admin/BGĐ/QC không gán kho; SĐT/email không trùng) **kèm cấp tài khoản ngay**; sửa vai trò/kho/trạng thái với chặn tự đổi vai trò và hạ quyền admin cuối.
- **Trang phân quyền (mới):** ma trận module × hành động × 5 vai trò + ánh xạ vai trò CSDL ↔ khóa nội bộ.
- Chi tiết: `docs/BATCH_11_REPORT.md`.


