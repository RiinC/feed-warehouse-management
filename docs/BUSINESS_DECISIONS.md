# NHẬT KÝ QUYẾT ĐỊNH NGHIỆP VỤ — FEEDWARE

| | |
|---|---|
| Phiên bản | 1.0 |
| Ngày | 30/11/2026 |
| Trạng thái | **Chỉ ghi nhận quyết định.** Chưa sửa code, chưa thay đổi CSDL, chưa đổi `config/permissions.php`. |
| Nguồn | PROMPT 1 (khảo sát) + PROMPT 2 (review sâu) + xác nhận của chủ dự án ngày 30/11/2026 |
| Tài liệu liên quan | `docs/BAO-CAO-KHAO-SAT.md`, `docs/DEEP_BUSINESS_UX_REVIEW.md`, `docs/USE_CASE_REVIEW_MATRIX.md`, `docs/DATA_SCOPE_AND_PERMISSION_REVIEW.md`, `docs/WORKFLOW_REVIEW.md`, `docs/UX_IMPROVEMENT_SPEC.md`, `docs/IMPACT_ANALYSIS_DECISIONS.md` |

> **Thứ tự ưu tiên khi tài liệu/code mâu thuẫn:** quyết định trong tài liệu này → tài liệu yêu cầu hệ thống → đặc tả Use Case → FEATURE BACKLOG → schema/seed → ma trận quyền đã xác nhận → quy ước MVC → code hiện có → giao diện hiện tại.

## 1. Quyết định nền (Q1–Q17, đã chốt tại PROMPT 1)

| Mã | Nội dung chốt (tóm tắt) | Hệ quả bắt buộc |
|---|---|---|
| D-01 | Quản trị viên **chỉ giám sát, phân quyền, quản trị**; không thực hiện giao dịch nghiệp vụ (xem D-18 để biết quyền xem). | Tách quyền hệ thống và quyền nghiệp vụ; bỏ cơ chế "admin luôn đúng" cho nghiệp vụ. |
| D-02 | QC **không thuộc cố định** một kho; được phân công/điều đến kho khi làm việc (chi tiết D-19). | Không dùng `NhanVien.maKho` cho QC; cần cơ chế phân công + kho làm việc theo phiên. |
| D-03 | Nhân viên kho và Quản lý kho **trực thuộc một kho duy nhất**; mở rộng nhiều kho chỉ khi admin phân quyền (hiện chưa). | Giữ `NhanVien.maKho` 1–1; thiết kế chừa khả năng mở rộng, không hard-code "1 kho" trong SQL nghiệp vụ. |
| D-04 | YCXK **thuộc một kho xác định** theo loại hàng; NV lập → Quản lý kho đó **hoặc** BGĐ duyệt; Quản lý lập → BGĐ duyệt. | Cần kho trên YCXK (D-20), phân cấp duyệt, chống tự duyệt. |
| D-05 | Admin **không** tạo/duyệt biên bản kho; quản lý **không** tự tạo rồi tự duyệt. | Áp dụng "người lập ≠ người duyệt" cho mọi vai trò, kiểm tra 3 lớp (UI/backend/CSDL). |
| D-06 | K05 (Trung tâm phân phối) **có điều chuyển đi/đến và được kiểm kê**; BTP tách khỏi hàng khác, **có thể lưu tạm tại kho nguyên liệu**. | Bỏ hard-code loại trừ K05 khỏi kiểm kê; cho phép BTP tại kho nguyên liệu (lưu tạm). |
| D-07 | Quản lý **5 nhóm hàng xuyên suốt**: Nguyên liệu, Phụ gia, Bao bì, Bán thành phẩm, Thành phẩm. | Không hard-code NL/TP; bổ sung tiêu chí QC và luồng nhập/xuất cho đủ 5 nhóm. |
| D-08 | **Chưa triển khai điều chuyển liên kho**; dùng quy tắc "xuất kho này → nhập kho kia" bằng hai chứng từ. | Giữ điều chuyển nội bộ trong cùng kho; liên kho là quy trình 2 phiếu (cần chốt thời điểm ghi giảm/tăng). |
| D-09 | Cơ chế **giữ chỗ** (`soLuongDaGiu`, `DeXuatLoHang`, trạng thái `Đang giữ chỗ`) **KHÔNG triển khai** (C-6). | Không triển khai hai cơ chế giữ chỗ song song; cần quyết định trước khi dùng. |
| D-10 | **Không cần bảng lịch sử phê duyệt riêng**; hiển thị thông tin duyệt trên phiếu. | Giữ các cột người duyệt/ngày duyệt/lý do từ chối trên phiếu. |
| D-11 | Lịch sử báo cáo **không lưu vào CSDL**. | Giữ `LuuTruBaoCao` (JSON ngoài webroot) + tài liệu vận hành/backup. |
| D-12 | Thêm **cột ngày ngừng sử dụng và lý do** cho hàng hóa thay vì ghi vào mô tả. | Cần migration `HangHoa` (2 cột) ở bước được duyệt. |
| D-13 | Quản lý **tài khoản/nhân sự/phân công kho** rất cần thiết. | Triển khai module `tai-khoan` đầy đủ (CRUD, khóa/mở, đặt lại mật khẩu, gán vai trò/kho). |
| D-14 | **Số liệu Tổng quan** và **báo cáo FEFO** nên làm. | Bổ sung Model thống kê dashboard + báo cáo hạn dùng theo mức. |
| D-15 | Dữ liệu hiện tại là **demo nhưng quan trọng**; sửa phải nhất quán và đồng bộ code. | Mọi thao tác dữ liệu phải có kịch bản, đối chiếu trước/sau, không xóa/ghi đè hàng loạt. |
| D-16 | Loại kiểm kê lưu **mã không dấu** (`DinhKy`), hiển thị **nhãn có dấu** (`Định kỳ`). | Chuẩn hóa dữ liệu/code theo mã; nhãn chỉ ở tầng hiển thị. |
| D-17 | **Không mở rộng kho mới**; giữ 6 kho; BTP lưu tạm ở kho nguyên liệu. | Không tạo kho BTP; cần mapping nhóm hàng ↔ loại kho cho BTP tại K01. |

## 2. Quyết định bổ sung (xác nhận 30/11/2026)

### D-18 — Quản trị viên được XEM dữ liệu nghiệp vụ để giám sát, không được ghi

| Nội dung | Chi tiết |
|---|---|
| **Chốt** | Admin được quyền **xem** dữ liệu nghiệp vụ toàn hệ thống để giám sát; **không** mặc định có quyền tạo, sửa, ngừng sử dụng, duyệt, thực hiện, điều chỉnh tồn, ghi nhận kết quả. Quyền giám sát và quyền nghiệp vụ tách biệt. Theo **Q-C7**: admin được xem **toàn bộ phiếu và báo cáo**, không thao tác nghiệp vụ. |
| **Hệ quả** | Bỏ cơ chế `Permission::can()` trả `true` cho mọi action của admin. Ma trận mục tiêu: admin có `view` (và action quản trị hệ thống như `tai-khoan`, `thong-bao`), không có action ghi nghiệp vụ. |
| **Ảnh hưởng CSDL** | Không |
| **Ảnh hưởng code (tương lai)** | `core/Permission.php`; `config/permissions.php`; các Controller hard-code admin/role literal: `KetQuaKiemKe.php:38-43`, `ChatLuong.php:351-352`, `BienBanKiemKe.php:624,682,718,750`, `NhapKhoController.php:22,60,180`, `BaoCaoController.php:42,247,392,420`; ẩn/hiện nút; test ma trận vai trò × route. |
| **Rủi ro** | Admin hiện **đang** ghi được nghiệp vụ ở nhiều module → khi siết quyền phải bổ sung `view` cho admin tại mọi module nghiệp vụ, nếu không sẽ mất lối giám sát. |
| **Trạng thái** | Chưa triển khai (chờ bước review code) |

### D-19 — QC làm việc theo kho được phân công (có thể nhiều kho, chọn trong phiên)

| Nội dung | Chi tiết |
|---|---|
| **Chốt** | QC được phân công theo kho. QC phụ trách nhiều kho được **chọn kho làm việc trong session**; backend **bắt buộc kiểm tra lại** quyền theo phân công thực tế ở mỗi request (không tin session/URL). Theo **C-2**: bảng phân công riêng; **Admin và Quản lý kho đều được phân công** trong phạm vi quyền hạn (admin toàn hệ thống, quản lý kho mình). |
| **Hệ quả** | Cần dữ liệu phân công QC–kho (nhiều dòng/người), kho làm việc theo phiên, và phạm vi dữ liệu cho UC07/UC08/UC09 (danh sách lô, ghi nhận, xác nhận) + UC25 nếu QC tham gia kiểm kê. |
| **Ảnh hưởng CSDL** | **Có (đề xuất):** bảng phân công (ví dụ `PhanCongKho(maNhanVien, maKho, tuNgay, denNgay, trangThai)` unique `(maNhanVien, maKho)`). Giữ `NhanVien.maKho = NULL` cho QC (đúng `ck_NhanVien_5`). |
| **Ảnh hưởng code (tương lai)** | `PhamViKho` (thêm `khoLamViec()` cho QC); `ChatLuongController`/`ChatLuong`; `LoHang::demLoHangCanKiemTra/traCuuLoHangCanKiemTra` (thêm tham số kho); `KiemKeController`; menu/scope các trang liên quan. |
| **Rủi ro** | Chỉ lọc ở UI mà không kiểm tra lại ở backend → IDOR. Không được chọn kho ngoài phân công. |
| **Trạng thái** | Chưa triển khai |

### D-20 — YCXK có `maKho` trực tiếp trên phiếu

| Nội dung | Chi tiết |
|---|---|
| **Chốt** | YCXK có **cột kho trực tiếp trên phiếu**. Mọi dòng hàng phải thuộc kho được chỉ định; **không suy ra kho từ các dòng hàng**. Theo **C-5**: phiếu không xác định được kho giữ trạng thái “chờ xác nhận”, không tự gán và không cho tiếp tục xuất kho. |
| **Hệ quả** | Khi lập: chọn/khóa kho theo phân công; chỉ cho chọn hàng có tồn khả dụng **trong kho đó**; duyệt theo kho + người lập (D-04); FEFO và phiếu xuất chỉ lấy tồn trong kho của yêu cầu; thông báo đúng quản lý kho; danh sách/chi tiết YCXK lọc theo phạm vi kho. |
| **Ảnh hưởng CSDL** | **Có (đề xuất):** thêm `PhieuYeuCauXuatKho.maKho VARCHAR(7) NOT NULL` + FK `Kho`; index `(maKho, trangThai, ngayYeuCau)`. Cần backfill dữ liệu cũ; phiếu nhiều kho phải tách phiếu. |
| **Ảnh hưởng code (tương lai)** | `PhieuYeuCauXuatKho` (search/create/update/approve), `PhieuXuatKho::buildProposal`, `XuatKhoController` (mọi action), view `xuat-kho/**`, `PhieuYeuCauXuatKho::productOptions` (lọc theo kho). |
| **Rủi ro dữ liệu** | 48 YCXK hiện có không có kho → backfill từ `PhieuXuatKho.maKho` hoặc vị trí phân bổ; phiếu không xác định được kho xử lý riêng, không tự gán. |
| **Trạng thái** | Chưa triển khai |

### D-21 — Chứng từ nguồn nhập nội bộ cho BTP/Thành phẩm

| Nội dung | Chi tiết |
|---|---|
| **Chốt** | Dùng `PhieuYeuCauNhapKho` với `nguonNhap = 'Xưởng sản xuất'` làm **chứng từ nghiệp vụ nhập kho chính**; liên kết `KeHoachSanXuat` + `XuongSanXuat` để truy xuất nguồn gốc **nếu cấu trúc hiện tại hỗ trợ**. Theo **C-4/Q-PM4**: bổ sung `PhieuYeuCauNhapKho.maKeHoach`; dòng BTP trong `ChiTietKeHoachSanXuat` dùng giá trị `BanThanhPham`. |
| **Hiện trạng cấu trúc** | `PhieuYeuCauNhapKho` có `maXuong` (FK) nhưng **không có `maKeHoach`**; `KeHoachSanXuat` có `maXuong`; `ChiTietKeHoachSanXuat.loaiDong` chỉ có `'Nguyên liệu cần cấp'` / `'Thành phẩm dự kiến'` (không có dòng BTP). |
| **Hệ quả** | Truy xuất được **xưởng**; muốn truy xuất **đúng kế hoạch** phải bổ sung liên kết; BTP chuyển công đoạn chưa biểu diễn được bằng `loaiDong`. |
| **Ảnh hưởng CSDL** | **Có (đề xuất, chờ duyệt):** thêm `PhieuYeuCauNhapKho.maKeHoach` nullable + FK nếu cần truy xuất kế hoạch; cân nhắc mở rộng `ChiTietKeHoachSanXuat.loaiDong` nếu nghiệp vụ cần dòng BTP. |
| **Ảnh hưởng code (tương lai)** | `TiepNhan` (hiển thị/ghi nhận nguồn), `NhapKho` (điều kiện nhóm hàng), view tiếp nhận/nhập kho. |
| **Trạng thái** | Chưa triển khai — điểm cần xác nhận: có thêm `maKeHoach` hay chỉ dùng `maXuong` |

### D-22 — Mỗi chứng từ nhận hàng chỉ định một kho nhận

| Nội dung | Chi tiết |
|---|---|
| **Chốt** | **Không cho hai kho cùng nhận một chứng từ.** Mỗi chứng từ phải được chỉ định kho nhận cụ thể. Cần nhập nhiều kho → tách chứng từ hoặc quy trình phân bổ riêng được xác nhận. Theo **C-3**: quan hệ **một phiếu – một kho nhận**; thêm `maKhoNhan` trên `PhieuGiaoNCC` và `PhieuYeuCauNhapKho`. |
| **Hệ quả** | Danh sách chứng từ chờ tiếp nhận lọc theo kho người dùng; mở chứng từ phải kiểm tra `khoNhan`; vị trí tạm chỉ thuộc kho đó; chặn kho khác nhận cùng chứng từ ở backend; cần chức năng **chỉ định kho nhận** cho chứng từ (hiện chưa có). |
| **Ảnh hưởng CSDL** | **Có (đề xuất):** thêm `PhieuGiaoNCC.maKhoNhan` và `PhieuYeuCauNhapKho.maKhoNhan` (nullable → backfill → NOT NULL khi đủ dữ liệu) + FK `Kho`. |
| **Ảnh hưởng code (tương lai)** | `TiepNhan::pending/chungTu/receive`, `TiepNhanController` (index/prepare/store), `TiepNhan::viTriTam`, view `tiep-nhan/*`; thông báo cho kho đích. |
| **Rủi ro dữ liệu** | Chứng từ cũ chưa có kho nhận → backfill từ phiếu tiếp nhận/vị trí tạm đã dùng; chứng từ chưa từng nhận phải được chỉ định trước khi dùng. |
| **Trạng thái** | Chưa triển khai |

### D-23 — Giữ riêng và loại khỏi tồn khả dụng khi ghi nhận hàng bất thường

| Nội dung | Chi tiết |
|---|---|
| **Chốt** | Khi ghi nhận hàng bất thường, số lượng bị ảnh hưởng **phải được giữ riêng và loại khỏi tồn khả dụng**; không được xuất kho hoặc phân bổ theo FEFO. Số lượng **vẫn thuộc tổng tồn vật lý**; chỉ giải phóng/xử lý sau khi có quyết định phù hợp. |
| **Hệ quả** | Tồn khả dụng = `soLuongTon − soLuongCachLy` (**C-6: không trừ `soLuongDaGiu`**); mọi truy vấn FEFO/xuất/điều chuyển/gán vị trí/kiểm kê/báo cáo phải trừ phần cách ly; khi thi hành phương án xử lý (trả NCC/tiêu hủy/điều chỉnh) phải giải phóng hoặc giảm tương ứng trong cùng transaction. |
| **Ảnh hưởng CSDL** | **Chốt phương án A (C-1):** thêm `TonKho.soLuongCachLy DOUBLE NOT NULL DEFAULT 0` + CHECK `soLuongTon >= soLuongCachLy`; **không dùng** `soLuongDaGiu` cho cách ly. |
| **Ảnh hưởng code (tương lai)** | `HangBatThuong` (giữ/giải phóng), `PhieuDieuChinhTonKho::post` (giải phóng khi thi hành), `PhieuXuatKho` (FEFO/issue), `PhieuDieuChuyen`, `LuuKho::assign`, `TonKho::sourceOptions/sourceLots/positionsForLot`, `BaoCao`, `TonKho::totals`, view tồn kho/hàng bất thường. |
| **Rủi ro** | Chỉ trừ ở một vài màn hình → vẫn xuất được hàng cách ly. Phải sửa **tất cả** truy vấn tồn khả dụng và có kiểm thử chéo. |
| **Trạng thái** | Chưa triển khai |

## 3. Nguyên tắc áp dụng quyết định

1. **Không suy diễn thêm nghiệp vụ** ngoài các quyết định trên; điểm chưa rõ phải ghi nhận và hỏi chủ dự án.
2. **Thay đổi CSDL phải qua bước review riêng** (migration + rollback + đối chiếu dữ liệu demo theo D-15), chưa thực hiện trong đợt tài liệu này.
3. **Không tin dữ liệu từ trình duyệt** (kho, vai trò, người duyệt, số lượng, session kho làm việc) — backend kiểm tra lại theo dữ liệu phân công.
4. **Một nguồn quyền duy nhất**: không hard-code vai trò trong Controller/Model; không dùng wildcard cho nghiệp vụ.
5. **Một cổng phạm vi kho duy nhất**: mọi truy vấn/ghi theo kho phải đi qua lớp phạm vi đã xác thực.
6. **Không tự phê duyệt** cho mọi vai trò; kiểm tra 3 lớp: giao diện – backend – CSDL.
7. **Không cập nhật tồn kho sai thời điểm**: duyệt ≠ thực hiện; gán vị trí ≠ tăng tồn; kiểm kê ≠ tự điều chỉnh.

## 4. Điểm còn cần xác nhận trước khi triển khai

| Mã | Nội dung cần chốt | Ảnh hưởng |
|---|---|---|
| C-1 | Phương án lưu **giữ riêng hàng bất thường**: thêm `TonKho.soLuongCachLy` hay dùng `soLuongDaGiu`? | D-23, schema, toàn bộ truy vấn tồn khả dụng |
| C-2 | Cấu trúc **phân công QC–kho**: tên bảng/cột, có thời hạn hay không, ai được phân công (admin/quản lý)? | D-19, schema, kiểm thử |
| C-3 | **Kho nhận chứng từ**: thêm cột vào `PhieuGiaoNCC`/`PhieuYeuCauNhapKho` hay bảng chỉ định riêng? Ai được chỉ định? | D-22, schema, UC06 |
| C-4 | Truy xuất **kế hoạch sản xuất**: thêm `PhieuYeuCauNhapKho.maKeHoach` hay chỉ dùng `maXuong`? Có cần dòng BTP trong `ChiTietKeHoachSanXuat`? | D-21, D-07 |
| C-5 | Xử lý **YCXK cũ không xác định kho**: backfill theo nguồn nào, phiếu không xác định xử lý ra sao? | D-20, dữ liệu demo D-15 |
| C-6 | Cơ chế **giữ chỗ xuất kho** (D-09) có dùng chính thức không, và dùng chung hay tách khỏi phần cách ly? | D-09, D-23, FEFO |
| C-7 | **Quyền xem của admin** (D-18): có xem được báo cáo/phiếu chi tiết chứa dữ liệu tài chính/đối tác không? | D-18, ma trận quyền |

## 5. Chốt triển khai C-1 → C-7 (30/11/2026)

> Mục này **thay thế** các phương án để ngỏ ở mục 4. Nguồn: xác nhận của chủ dự án.

| Mã | Quyết định chốt | Hệ quả triển khai |
|---|---|---|
| **C-1** | Thêm cột **`TonKho.soLuongCachLy`** riêng; không dùng chung `soLuongDaGiu` | DDL + CHECK; tồn khả dụng = `soLuongTon − soLuongCachLy`; sửa mọi truy vấn tồn kho |
| **C-2** | **Bảng phân công QC–kho riêng**; **Admin và Quản lý kho** đều được phân công theo phạm vi (admin toàn hệ thống, QL kho mình) | Bảng `PhanCongKho`; `PhamViKho` mở rộng; UC07–UC09/UC25/UC29 |
| **C-3** | Mỗi phiếu **một kho nhận**; quan hệ 1–1 | `maKhoNhan` trên `PhieuGiaoNCC` + `PhieuYeuCauNhapKho`; chặn hai kho cùng nhận |
| **C-4** | Bổ sung **`PhieuYeuCauNhapKho.maKeHoach`**; dòng BTP trong `ChiTietKeHoachSanXuat` dùng giá trị **`BanThanhPham`** | DDL + CHECK; truy xuất kế hoạch/xưởng |
| **C-5** | Backfill YCXK **theo bằng chứng dữ liệu**; phiếu không xác định kho → **chờ xác nhận**, không tự gán, không cho xuất | DDL `maKho`; danh sách chờ xác nhận; chặn duyệt/FEFO/xuất |
| **C-6** | **Không triển khai giữ chỗ**; không bổ sung logic giữ chỗ/trừ khả dụng theo `soLuongDaGiu` | Đối soát + chuyển đổi 1.100 kg/46 dòng (Q-C6), sau đó loại bỏ cơ chế |
| **C-7** | Admin **xem toàn bộ phiếu và báo cáo**, **không thao tác nghiệp vụ** | Bỏ wildcard; `view` tường minh; bỏ admin bypass trong Model |

### 5.1. Chốt bổ sung cho kiểm toán/kỹ thuật

| Mã | Quyết định | Ghi chú |
|---|---|---|
| **Q-C6** | Đối soát, chuyển đổi dữ liệu `soLuongDaGiu` (1.100 kg) và 46 dòng `DeXuatLoHang`, **sau đó loại bỏ cơ chế giữ chỗ** | Kế hoạch chi tiết: `docs/INTEGRATION_IMPLEMENTATION_PLAN.md §3`; dòng không xác định **giữ nguyên + chặn** và chờ chủ dự án quyết tiếp (G-1) |
| **Q-C7** | Admin được xem toàn bộ phiếu/báo cáo; không thao tác | Danh mục `view` từng module khai báo khi triển khai (G-6) |
| **Q-PM1** | Đồng ý chạy `cap-nhat-db-cu.sql` trên **bản sao CSDL demo đã backup** | Chưa chạy trong đợt tài liệu; thực hiện ở Đợt 4 |
| **Q-PM2** | Gỡ gitlink `feedware-github` khỏi Git index, **bảo toàn lịch sử** | `git rm --cached`; chưa thực hiện; không reset/push |
| **Q-PM3** | Tích hợp `PhamViKiemKe` và `SnapshotTonKhoKiemKe` vào code theo thiết kế | Sinh snapshot khi lập biên bản; dùng snapshot khi ghi kết quả; đánh dấu vị trí đã kiểm |
| **Q-PM4** | Giá trị mới `ChiTietKeHoachSanXuat.loaiDong = BanThanhPham` | Mở rộng CHECK; nhãn hiển thị “Bán thành phẩm” |

### 5.2. Nguyên tắc dữ liệu sau khi chốt

1. Tồn vật lý = `TonKho.soLuongTon` (không đổi vì cách ly).
2. Tồn khả dụng = `soLuongTon − soLuongCachLy`; **không** trừ `soLuongDaGiu`.
3. Mọi module (FEFO, xuất, điều chuyển, gán vị trí, kiểm kê, báo cáo, dashboard) dùng **cùng công thức** và cùng nguồn dữ liệu.
4. Không tạo giữ chỗ mới; dữ liệu giữ chỗ cũ chỉ để đối soát/chuyển đổi.
5. Mọi thay đổi dữ liệu phải có kịch bản, sao lưu và đối chiếu trước/sau (D-15).

### 5.3. Chốt các điểm chặn G-1 → G-7 (30/11/2026)

| Mã | Quyết định chốt | Hệ quả triển khai |
|---|---|---|
| **G-1** | Dòng giữ chỗ **không xác định**: **giữ nguyên**, đánh dấu “cần đối soát”, **chặn chuyển đổi**; không tự chuyển sang `soLuongCachLy` | Báo cáo đối soát riêng; phần chưa xác định không được giải phóng/xuất; chờ chủ dự án quyết tiếp |
| **G-2** | Chỉ chạy `cap-nhat-db-cu.sql` trên **CSDL chính** sau khi kiểm thử thành công trên bản sao, có backup và **chủ dự án xác nhận thời điểm** | Quy trình: backup → bản sao → test T1–T20 → báo cáo → xác nhận → chạy chính |
| **G-3** | `git rm --cached feedware-github` **sau khi kiểm tra Git**, **trước khi bàn giao**, bảo toàn lịch sử | Không reset/xóa branch; ghi nhật ký; không thực hiện ở Batch code |
| **G-4** | BGĐ dùng **route/action + permission duyệt YCXK riêng**, không dùng chung quyền duyệt của quản lý kho | Thêm action `xuat-kho/approve-director` (hoặc tương đương) + route + menu/thông báo riêng |
| **G-5** | **Báo cáo là menu riêng**, phân nhóm theo chức năng (không phải tab) | Khôi phục/khai báo route báo cáo riêng; cập nhật menu; không xóa view báo cáo |
| **G-6** | Admin được `view` **toàn bộ phiếu và báo cáo**, không mặc định tạo/sửa/duyệt/thực hiện | Giữ nguyên như Q-C7; ma trận chi tiết tại `PERMISSION_MATRIX.md` |
| **G-7** | CSDL dùng **`BanThanhPham`**, nhãn hiển thị **“Bán thành phẩm”**; **chỉ bổ sung dòng BTP vào kế hoạch sản xuất khi D-21 xác nhận cần thiết** | Chưa mở rộng CHECK `loaiDong` cho đến khi D-21 xác nhận; nếu có, dùng đúng giá trị/nhãn này |




