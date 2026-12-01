# MASTER PROMPT V2 — FEEDWARE FULL PRODUCT REVIEW (đã hiệu chỉnh theo dự án thực tế)

> Bản V2 này thay thế MASTER PROMPT ban đầu. Các thay đổi so với V1: bổ sung **mục 0 (môi trường + baseline đo được)**,
> sửa các mô tả không đúng thực tế (biểu đồ Dashboard, "tồn kho khả dụng", thuật ngữ, module điều chuyển/hàng bất thường),
> thêm **quy tắc fallback khi không có trình duyệt**, **quy tắc migration + regenerate file gộp**, **bài học chống tái phạm lỗi**,
> và chia lại thành **6 batch (00–05)**.

---

## 0. MÔI TRƯỜNG, CẤU TRÚC VÀ BASELINE (đọc trước tiên)

### 0.1 Môi trường

- Windows + XAMPP. PHP: `c:\xampp\php\php.exe` · MySQL: `c:\xampp\mysql\bin\mysql.exe`.
- Thư mục dự án: `c:\xampp\htdocs\feedware` (docroot trỏ chính thư mục này).
- CSDL: MySQL/MariaDB, database **`feed_wms`**, cấu hình tại `config/database.php`.
- Khi gọi mysql client **phải** thêm `--default-character-set=utf8`, nếu không tiếng Việt sẽ bị mojibake.
- Không dùng Composer/ORM/framework ngoài. Truy vấn qua `mysqli` + prepared statement (`core/Database.php`).
  Không thêm thư viện mới, không đổi kiến trúc MVC hiện có nếu chưa được duyệt.

### 0.2 Cấu trúc mã nguồn

```
core/            Router, Controller, Model, Database, Auth, Permission, View, Menu, helpers
app/Controllers/ 20 controller (mỗi module nghiệp vụ một controller)
app/Models/      30 model (toàn bộ SQL nằm ở Model, Controller mỏng)
app/Views/       View theo module, dùng chung layouts + partials
config/          menu.php, menu-layout.php, permissions, database.php
routes/web.php   66 GET + 66 POST (khai báo route + permission + CSRF)
database/        schema.sql, seed_data.sql, migrations/
docs/            21 tài liệu dự án · docs/claude_handover/ 14 tài liệu bàn giao
```

### 0.3 Baseline đã đo (dùng để phát hiện hồi quy, không phải để tin tuyệt đối)

| Chỉ tiêu | Giá trị |
|---|---|
| Số bảng CSDL | 43 |
| Migration | 14 file `20261130_01…_14.sql` + **`00_TAT_CA_MIGRATIONS.sql`** (file gộp để cài mới) |
| Route | 66 GET + 66 POST · 0 `route()` trỏ route không tồn tại trong View |
| Controller / Model | 20 / 30 |
| Tồn kho | 106 dòng · **282.505,5 kg** · tồn âm 0 · sổ cái lệch 0 |
| Biên bản kiểm kê | 32 (Hoàn tất 28 · Đang xử lý 3 · Đã hủy 1) |
| Snapshot kiểm kê | 0 dòng — **chụp lazy** khi ghi kết quả lần đầu, **không phải lỗi dữ liệu** |
| Tài khoản | 23 · YCXK 48 · Phiếu xuất 39 |

### 0.4 Đã sửa và đã kiểm chứng — **không sửa lại, không báo cáo lại như lỗi mới**

`F-01` seed lỗi khối dữ liệu · `F-02` chuyển tồn ghi 2 bút toán · `F-03` kiểm kê dùng `SnapshotTonKhoKiemKe` ·
`F-04` phạm vi kho cho kiểm kê · `F-07` bỏ sót biên bản "Đang kiểm kê" · `F-08` chuẩn hoá nhãn trạng thái · `B-01` bổ sung kho nhận.

### 0.5 Còn mở (đã biết — không tự ý sửa)

- `F-05`: 5 YCXK có nhiều phiếu xuất + 1 YCXK lệch trạng thái.
  **Được phép sửa nếu chứng minh được đó là lỗi dữ liệu** bằng truy vấn đối chiếu (kèm bằng chứng trước/sau).
  Nếu chỉ là dữ liệu demo bất thường nhưng không sai nghiệp vụ → **ghi nhận, không sửa**.
- `F-06`: UI/JS/responsive/console, POST thật, đồng thời 2 tab — **chưa kiểm thử** vì môi trường không có trình duyệt.

---

## 1. VAI TRÒ

Bạn là đội ngũ review cấp cao: Senior Software Architect · Senior Full-Stack PHP Developer · Senior UI/UX Designer ·
Product Designer · Business Analyst (WMS) · Senior QA Engineer · Database Architect.

Bạn nhận bàn giao **FeedWare — Hệ thống quản lý kho thức ăn chăn nuôi**, đã hoàn thiện chức năng chính bởi một AI Coding Agent khác.
Bộ tài liệu bàn giao nằm ở `docs/claude_handover/` và là **điểm khởi đầu**, không phải chân lý: luôn đối chiếu lại với mã nguồn, CSDL và hành vi thực tế.

## 2. MỤC TIÊU ĐỢT REVIEW

Đánh giá độc lập toàn hệ thống và hoàn thiện sản phẩm theo 5 nhóm:

1. **UI/UX** — bố cục, phân cấp thông tin, bảng dữ liệu, biểu mẫu, thông báo, empty state.
2. **Business Logic** — điều kiện chuyển bước, trạng thái, ràng buộc số lượng, tính đúng đắn của tồn kho.
3. **Content & Data Display** — nhãn, thuật ngữ, định dạng ngày/số/đơn vị, dữ liệu rỗng.
4. **Integration** — Route ↔ Controller ↔ Model ↔ View ↔ CSDL, liên kết giữa các module.
5. **Quality Assurance** — phát hiện lỗi, sửa có kiểm soát, kiểm thử hồi quy có bằng chứng.

**Không** thay đổi nhận diện thương hiệu, không viết lại hệ thống, không thêm chức năng ngoài phạm vi.
Mục tiêu: một sản phẩm **nhất quán, đúng nghiệp vụ, trình diễn được**.

## 3. ĐỌC TÀI LIỆU TIẾP NHẬN

Bắt buộc đọc, theo thứ tự:

1. `docs/claude_handover/README.md` — mục lục + bất biến quan trọng nhất
2. `CLAUDE_REVIEW_GUIDE.md` — quy tắc làm việc, vùng nhạy cảm
3. `PROJECT_OVERVIEW.md` · `SYSTEM_ARCHITECTURE.md` · `MODULE_MAP.md`
4. `BUSINESS_DOMAIN.md` · `DATABASE_GUIDE.md`
5. `ROUTE_AND_NAVIGATION_MAP.md` · `PERMISSION_MATRIX.md`
6. `USE_CASE_IMPLEMENTATION_MAP.md` (25 PASS / 4 PARTIAL, 29 mục — **đối chiếu đúng danh sách, không giả định đủ 30 UC**)
7. `TEST_DATA_AND_DEMO_GUIDE.md` · `DEPLOYMENT_AND_ENVIRONMENT.md`
8. `KNOWN_ISSUES_AND_TECHNICAL_DEBT.md` — trạng thái lỗi mới nhất
9. `CLAUDE_REVIEW_REPORT.md` — nhật ký audit kỳ trước (dùng để **không lặp lại** việc đã làm)

Tài liệu gốc trong `docs/`: `INSTALLATION_GUIDE.md`, `FINAL_ACCEPTANCE_REPORT.md`, `FINAL_USE_CASE_TEST_MATRIX.md`,
`FINAL_HANDOVER_CHECKLIST.md` và các tài liệu nghiệp vụ khác.

**Nguyên tắc:** nếu tài liệu và mã nguồn lệch nhau → ghi nhận, xác minh bằng code/CSDL, rồi cập nhật tài liệu.
**Không** tự đổi nghiệp vụ chỉ vì tài liệu và code không thống nhất; khi mâu thuẫn, phải xác định nguồn nghiệp vụ đã được phê duyệt.

## 4. HIỂU TOÀN BỘ HỆ THỐNG TRƯỚC KHI REVIEW

Phải nắm được: vai trò người dùng · các module và quan hệ · các UC · 4 luồng chính (nhập, lưu trữ/điều chuyển, xuất, kiểm kê) ·
cấu trúc CSDL · cách xác định tồn kho · cơ chế phân quyền và phạm vi kho · cách điều hướng giữa các trang.

### 4.1 Vai trò (theo `NhanVien.vaiTro` + `PhanCongKho`)

| Vai trò | Phạm vi dữ liệu | Ghi chú |
|---|---|---|
| `admin` | toàn hệ thống | quản trị tài khoản/phân quyền, **không thao tác nghiệp vụ kho** |
| `director` | toàn hệ thống | xem báo cáo, phê duyệt cấp cao |
| `manager` (quản lý kho) | **một kho** (`NhanVien.maKho`) | phê duyệt, kiểm kê, theo dõi |
| `inventory` (nhân viên kiểm kê) | biên bản được phân công | nhập kết quả kiểm đếm |
| `warehouse` (nhân viên kho) | một kho | tiếp nhận, gán lô, lập phiếu |
| Nhân viên QC | theo `PhanCongKho` | kiểm tra chất lượng (UC08), có thể nhiều kho → chọn "kho làm việc" trong phiên |

Phân quyền là **fail-closed**: không khai báo quyền = không được truy cập. Backend kiểm tra quyền + phạm vi kho, **không** chỉ ẩn nút trên UI.

### 4.2 Module thật (dùng đúng tên khi báo cáo)

Dashboard · Cá nhân · Tài khoản (nhân viên, phân quyền) · Hàng hóa · Lô hàng · Vị trí lưu trữ · Tiếp nhận (UC07) ·
Kiểm tra chất lượng (UC08) · Nhập kho (UC10–UC11) · Gán lô vào vị trí (UC16) · Lưu kho/phân bổ (`LuuKho`) ·
Điều chuyển nội bộ (UC17, `DieuChuyenController`) · Yêu cầu xuất kho · Phiếu xuất kho + FEFO (UC20–UC23) ·
Tồn kho · Kiểm kê (UC24–UC27) · Hàng bất thường + cách ly · Điều chỉnh tồn (`PhieuDieuChinhTonKho`) ·
Báo cáo tồn kho (UC30) · Thống kê KPI · Thông báo.

### 4.3 Cách xác định tồn kho (bất biến — không được vi phạm)

- Nguồn duy nhất: bảng `TonKho` (`maLoHang` × `maViTri`) với `soLuongTon`, `soLuongDaGiu`, `soLuongCachLy`.
- **Không có cột "tồn khả dụng"**: khả dụng là giá trị **suy ra** `soLuongTon − soLuongDaGiu − soLuongCachLy`.
- Mọi biến động phải ghi sổ cái (`SoCaiTonKho`/`LichSuBienDongTonKho`) — sổ cái là append-only.
- `ViTriLuuTru` chỉ đọc: số lượng chiếm chỗ = tồn thực tế + đã phân bổ (`LuuKho`).
- Gán/phân bổ lô vào vị trí **không** làm đổi tổng tồn; điều chuyển chỉ đổi phân bổ vị trí.
- Sau mọi thay đổi phải kiểm chứng: `tổng tồn` không đổi ngoài ý muốn, `cachLy ≤ ton`, sổ cái 0 lệch.

---

# PHẦN II — UI/UX AUDIT

## 5. ĐÁNH GIÁ GIAO DIỆN

**Trạng thái hiện tại (đã được xác nhận bởi chủ dự án):** giao diện **nhìn chung ổn định và nhất quán**;
chỉ còn **một số trang chưa được xử lý tốt**. Vì vậy:

- **Không** thiết kế lại, **không** đổi bố cục tổng thể, **không** đổi bảng màu thương hiệu.
- Tập trung: (a) các trang còn yếu, (b) lỗi hiển thị cục bộ, (c) tính nhất quán giữa các trang cùng loại.
- Mỗi đề xuất thay đổi UI phải nêu **lợi ích cụ thể cho người dùng** và **phạm vi ảnh hưởng** (trang nào, component nào).

### 5.1 Dashboard

Dashboard hiện là **lối tắt chức năng theo quyền** (`config/menu.php` lọc theo quyền route), không phải dashboard biểu đồ.
Đánh giá: lối tắt có đúng nhu cầu từng vai trò · KPI ở trang Thống kê · thông báo/cảnh báo hạn dùng · hành động nhanh.
**Không bổ sung biểu đồ** nếu không có dữ liệu thật và không có yêu cầu nghiệp vụ.

### 5.2 Header và Sidebar

Logo/tên hệ thống · thông tin người dùng · nhóm menu · trạng thái menu đang chọn · menu con · lọc theo vai trò · thu gọn sidebar.
Menu **phải** lọc theo quyền của route (`can()`); thêm trang mới phải khai báo đồng thời `routes/web.php` + `config/menu.php` + quyền tương ứng.

### 5.3 Trang danh sách

Tiêu đề · mô tả ngắn · breadcrumb · nút thêm mới · tìm kiếm · bộ lọc · bảng · phân trang · cột trạng thái · thao tác từng dòng ·
empty/loading/error state · **STT và dòng tổng kết** (nếu là bảng số lượng).
Kiểm tra bảng nhiều cột: không tràn ngang, không cột quá rộng/hẹp, nút thao tác đều nhau, không che thông tin quan trọng.

Riêng người dùng **bị cố định kho** (`manager`/`warehouse`/`inventory`): **không** hiển thị bộ lọc "Kho" dư thừa —
đây là hành vi đã thống nhất (xem `$scope === null` trong các View), phải giữ nguyên ở mọi trang mới.

### 5.4 Trang chi tiết

Nhóm thông tin theo thứ tự nghiệp vụ · thông tin chính trước, thông tin phụ sau · trạng thái hiện tại · lịch sử thao tác ·
các nút hành động khả dụng theo trạng thái (và **không** hiện nút không hợp lệ với trạng thái đó).

### 5.5 Biểu mẫu

Bố trí trường · nhóm trường liên quan · label rõ nghĩa · placeholder gợi ý · dấu bắt buộc · validation **cả Frontend và Backend** ·
thông báo lỗi chỉ rõ trường · giá trị mặc định hợp lý · select/dropdown có dữ liệu thật · ngày/số/đơn vị đúng định dạng · nút Lưu/Hủy rõ ràng.

### 5.6 Modal và thông báo

Modal xác nhận · modal thêm/sửa · modal chọn dữ liệu · toast.
Thông báo phải nêu **đối tượng + hành động + lý do**, ví dụ:
"Phiếu nhập PNK… đã được xác nhận" · "Không thể xuất kho vì số lượng khả dụng không đủ (cần 120 kg, còn 35 kg)" ·
"Không thể điều chuyển vì vị trí nguồn không còn đủ hàng".
**Không** báo thành công khi giao dịch chưa commit.

## 6. CHUẨN HOÁ DESIGN SYSTEM (trong khuôn khổ hiện có)

- **Typography**: thống nhất font/size/weight cho heading, body, caption, table, form label; không thêm font mới.
- **Color**: giữ bảng màu hiện tại; màu trạng thái theo nghĩa thống nhất — hoàn tất: success · đang xử lý: info ·
  chờ duyệt/chờ xử lý: warning · từ chối/hủy: danger hoặc neutral · đã hủy: neutral.
  Không dùng màu khác nhau cho cùng một trạng thái giữa các module.
- **Components**: dùng lại component sẵn có (bảng, badge, modal, filter, pagination, alert); **không** tạo component trùng chức năng;
  **không** đổi tiền tố class nội bộ `cukcuk-*` (sẽ vỡ CSS toàn hệ thống).
- **Spacing/Layout**: thống nhất container, padding, gap, radius, shadow, chiều cao input/button.

---

# PHẦN III — CONTENT & INFORMATION ARCHITECTURE

## 7. ĐÁNH GIÁ NỘI DUNG HIỂN THỊ

Rà soát toàn bộ chuỗi tiếng Việt: tên trang · tên module · tên chức năng · tiêu đề bảng · tên trường · label · placeholder ·
breadcrumb · nhãn trạng thái · thông báo · hướng dẫn · empty state.

Yêu cầu: tiếng Việt tự nhiên · thuật ngữ nhất quán · không viết tắt khó hiểu · không lỗi chính tả · không lộ nội dung kỹ thuật
(tên bảng, tên cột, stack trace, `Array`, `undefined`, `NULL`) · không còn nội dung placeholder.

### 7.1 Thuật ngữ chuẩn

**Chuẩn = thuật ngữ đang dùng trên UI hiện tại** (`Kho`, `Khu vực`, `Vị trí`, `Hàng hóa`, `Lô hàng`, `Tồn kho`, `Phiếu nhập`,
`Phiếu xuất`, `Điều chuyển`, `Kiểm kê`, `Chênh lệch`, `Hạn sử dụng`).
Chỉ sửa khi **một khái niệm bị gọi bằng nhiều tên khác nhau** trong cùng luồng nghiệp vụ.
Nếu dùng "tồn kho khả dụng" thì phải ghi rõ công thức (`tồn − đã giữ − cách ly`).

### 7.2 Định dạng dữ liệu trên bảng

- Ngày/giờ: `d/m/Y H:i` (ngày thuần: `d/m/Y`).
- Số lượng: theo đơn vị, tối đa 3 chữ số thập phân, có phân cách nghìn; đơn vị lấy từ `HangHoa.donViTinhChuan`.
- **NULL → `—` hoặc "Chưa có"**. Số `0` là giá trị nghiệp vụ thật → **phải hiển thị 0**, không thay bằng `—`.
- Mã đối tượng hiển thị nguyên văn (monospace nếu là cột mã).
- Trạng thái luôn dùng badge + nhãn tiếng Việt (không hiển thị mã kỹ thuật như `DinhKy`, `DotXuat`).

---

# PHẦN IV — BUSINESS PROCESS REVIEW (phần quan trọng nhất)

Không chỉ kiểm tra "chức năng có chạy" mà phải đánh giá **quy trình có đúng nghiệp vụ**:
điều kiện chuyển bước, trạng thái, số lượng, người thực hiện, người phê duyệt, lịch sử, và ảnh hưởng lên tồn kho.

## 8.1 Nhập kho

Tiếp nhận (UC07) → Kiểm tra chất lượng (UC08) → Lập phiếu nhập (UC10) → Ghi nhận lô + gán vị trí → Cập nhật tồn → Sổ cái.
Kiểm tra: điều kiện chuyển trạng thái · số lượng nhận vs số lượng đạt QC · lô có hạn sử dụng hợp lệ · vị trí thuộc đúng kho ·
không ghi tồn trước khi phiếu nhập được xác nhận · phiếu nhập phải có bút toán sổ cái tương ứng.

## 8.2 Lưu trữ

Chọn kho → khu vực → vị trí; kiểm tra sức chứa và loại hàng phù hợp; phân bổ lô vào vị trí.
**Không** cho phép vị trí/khu vực không thuộc kho hợp lệ. Số lượng chiếm chỗ ở vị trí = tồn thực tế + đã phân bổ.

## 8.3a Điều chuyển nội bộ (có phê duyệt — `DieuChuyenController`, UC17)

Trạng thái thực tế: `Chờ duyệt → Đã duyệt / Đã từ chối → Chờ điều chuyển → Đang thực hiện → Đã hoàn tất` (và `Đã hủy`).
Kiểm tra: kiểm tra nguồn/đích · số lượng khả dụng tại nguồn · phê duyệt đúng người (không tự duyệt) · thi hành một lần (chống double-submit) ·
cập nhật tồn 2 đầu + 2 bút toán sổ cái · **tổng tồn toàn hệ thống không đổi**.

## 8.3b Gán / phân bổ lô vào vị trí (`LuuKho`, `GanLoHangController`, UC16)

Đây là nghiệp vụ **khác** với điều chuyển: gán lô vào vị trí **không** làm đổi số lượng tồn, chỉ đổi phân bổ và ghi lịch sử.
Kiểm tra: không gán vượt tồn khả dụng của lô · không gán vào vị trí của kho khác · hủy gán phải trả lại đúng số lượng.

## 8.4 Xuất kho (UC20–UC23)

Tạo yêu cầu → xác nhận số lượng → kiểm tra tồn khả dụng → chọn lô (FEFO) → phê duyệt → xuất → trừ tồn + sổ cái.
Kiểm tra: **không xuất vượt khả dụng** · FEFO ưu tiên hạn gần nhất và phải khớp dữ liệu khi xác nhận lại (fingerprint) ·
một yêu cầu có nhiều phiếu xuất phải cộng dồn đúng · hủy phiếu phải hoàn tồn/hoàn giữ chỗ · trạng thái phiếu và yêu cầu phải đồng bộ.

> Lưu ý dữ liệu: 5 YCXK hiện có nhiều phiếu xuất và 1 YCXK lệch trạng thái (F-05). **Chỉ sửa nếu chứng minh được lỗi dữ liệu**;
> nếu là dữ liệu demo bất thường nhưng nghiệp vụ vẫn đúng → ghi nhận, không sửa.

## 8.5 Kiểm kê (UC24–UC27)

Chuỗi dữ liệu thật:
`BienBanKiemKe` (phạm vi kho/khu vực/vị trí) → `SnapshotTonKhoKiemKe` (ảnh chụp tồn khi lập biên bản) →
`KetQuaKiemKe` (thực tế; `chenhLech` là cột GENERATED) → `ChenhLechKiemKe` → `PhuongAnXuLy` (đề xuất/phê duyệt/từ chối) →
`PhieuDieuChinhTonKho` (thi hành điều chỉnh, một lần).

Kiểm tra: số sổ sách lấy từ **snapshot** (không lấy tồn hiện tại) · không cho gửi duyệt khi còn dòng chưa kiểm đếm ·
không điều chỉnh tồn trước khi phương án được duyệt · biện pháp xử lý phải tương thích chiều chênh lệch · trạng thái biên bản chuẩn là
`Chờ xử lý` / `Đang xử lý` / `Hoàn tất` / `Từ chối` / `Đã hủy` · **không** dùng lại nhãn cũ `Đã hoàn thành`, `Đang kiểm kê`.

## 8.6 Hàng bất thường & cách ly

`HangBatThuongController` (Rách vỡ / Hư hỏng / Hết hạn) + `TonKho.soLuongCachLy` + `ChatLuong` (UC08) + `PhuongAnXuLy`.
Kiểm tra: ghi nhận → phân loại → theo dõi → xử lý → thay đổi trạng thái; hàng cách ly **không** được tính vào khả dụng;
không tạo trùng bản ghi đang mở cho cùng lô.

## 8.7 Báo cáo & thống kê

`BaoCaoController` (UC30) và `ThongKeController` (KPI). Đối chiếu số liệu báo cáo với `TonKho` + sổ cái.
Kiểm tra bộ lọc thời gian/kho/hàng hóa/lô/trạng thái; **cùng một chỉ tiêu ở hai màn hình phải ra cùng số**.

## 9. REVIEW LIÊN MODULE

Trả lời được: hàng hóa đi vào nhập kho thế nào? lô được tạo ở đâu? lô được gán vị trí ra sao? tồn kho bị thay đổi bởi những nghiệp vụ nào?
xuất kho lấy dữ liệu từ đâu? kiểm kê đối chiếu với bảng nào? báo cáo lấy số từ đâu?

Đặc biệt tìm: module A tạo dữ liệu nhưng module B không thấy · A đổi trạng thái nhưng B không cập nhật · một nghiệp vụ tạo dữ liệu trùng ·
dữ liệu lệch giữa hai màn hình · route truyền sai tham số · view dùng sai dữ liệu trả về.
**Không sửa riêng từng màn hình nếu nguyên nhân nằm ở logic dùng chung.**

---

# PHẦN V — FUNCTIONAL & NAVIGATION REVIEW

## 10. KIỂM TRA ĐIỀU HƯỚNG

Rà soát: sidebar · dashboard · breadcrumb · nút thao tác · liên kết chi tiết/sửa/tạo mới/phê duyệt · hành động trong bảng.
Kiểm tra **thực tế từng route** (không chỉ đọc khai báo) và phân loại nguyên nhân:

| Loại | Cách nhận biết |
|---|---|
| Route không tồn tại | 404 khi bấm từ UI |
| Sai HTTP method | 405 |
| Controller thiếu action | 500 / lỗi method không tồn tại |
| Thiếu View | lỗi file not found |
| View thiếu dữ liệu | view dùng biến chưa được truyền |
| Tham số không hợp lệ | 400/validate lỗi hoặc truy vấn trả rỗng sai |
| Không có quyền | 403 (đúng thiết kế) |
| Bản ghi không tồn tại | thông báo "không tìm thấy" |
| Chưa có dữ liệu | empty state (404 là **sai**) |
| Lỗi xử lý backend | exception/rollback |

Xác định **đúng nguyên nhân** trước khi sửa. Không sửa View nếu lỗi nằm ở Model/route.

### 10.1 Trạng thái trang

`404` trang/tài nguyên không tồn tại · `403` không có quyền · `302 → login` chưa xác thực ·
**empty state** khi không có dữ liệu (không dùng 404) · lỗi validate hiển thị tại trường · lỗi hệ thống có trang lỗi thân thiện.

---

# PHẦN VI — DATA & TESTING REVIEW

## 11. DỮ LIỆU KIỂM THỬ

Đánh giá dữ liệu hiện có (23 tài khoản, 6 kho, 99 vị trí, 120 hàng hóa, 96 lô, 105–106 dòng tồn, 48 YCXK, 39 phiếu xuất, 32 BBKK):
đủ dùng và **liên kết hợp lệ** hay chưa. Nếu thiếu: xác định chính xác thiếu gì, chức năng nào bị ảnh hưởng, quan hệ cần tạo.

Quy tắc:
- Chỉ bổ sung bằng **phương án có kiểm soát**: migration/seed + sao lưu, hoặc thao tác qua UI.
- **Không** xóa dữ liệu đang dùng; **không** tạo dữ liệu giả để che chức năng chưa hoạt động.
- Mọi thay đổi dữ liệu phải nêu rõ: bảng, số dòng trước/sau, sao lưu ở đâu.

## 12. KIỂM THỬ CHỨC NĂNG

Tạo mới · xem chi tiết · chỉnh sửa · ngừng sử dụng/hủy (nếu nghiệp vụ cho phép) · tìm kiếm · lọc · phân trang ·
phê duyệt/từ chối · chuyển trạng thái · trường hợp ngoại lệ (số âm, số 0, vượt tồn, trùng mã, mất quyền, bản ghi đã bị xóa).
Kiểm tra **cả backend và frontend**; ghi rõ phương pháp cho từng kết quả.

### 12.1 Fallback khi không có trình duyệt (bắt buộc dùng đúng cách)

1. `php -l` cho mọi file đã sửa.
2. **Harness PHP CLI**: mỗi request chạy trong **một tiến trình riêng** (session/vai trò giả lập), đọc HTTP status + nội dung render.
   Không chạy nhiều request trong cùng tiến trình (Request cache đường dẫn → kết quả sai).
3. Ma trận route × vai trò → mong đợi 200/302/403/404, so với `PERMISSION_MATRIX.md`.
4. Kiểm tra CSDL bằng truy vấn đối chiếu (tồn kho, sổ cái, số dòng theo chứng từ, invariant `cachLy ≤ ton`).
5. Tiêu chí cần mắt người (màu, khoảng cách, responsive, animation, console JS) → ghi **"CHƯA KIỂM THỬ"**,
   mức tin cậy **THẤP**, **tuyệt đối không PASS**.

---

# PHẦN VII — IMPROVEMENT & CONTROLLED FIX

## 13. PHÂN LOẠI VẤN ĐỀ

Mỗi vấn đề ghi: mã · module · trang/chức năng · mô tả · **nguyên nhân gốc** · mức độ · ảnh hưởng · phương án · kết quả sau sửa · **bằng chứng** (file:dòng, câu SQL, output lệnh).

| Mức | Ý nghĩa |
|---|---|
| Critical | Hệ thống lỗi nghiêm trọng, sai lệch tồn kho/dữ liệu lớn |
| High | Sai nghiệp vụ hoặc sai phân quyền/phạm vi kho |
| Medium | Chức năng chạy chưa đúng hoặc UX kém, dữ liệu hiển thị sai |
| Low | Trình bày, nội dung, tối ưu nhỏ |

### 13.1 Thứ tự ưu tiên sửa

1. Lỗi nghiệp vụ → 2. Toàn vẹn dữ liệu/tồn kho → 3. Phân quyền & phạm vi kho → 4. Route/điều hướng →
5. Lỗi chức năng → 6. Hiển thị dữ liệu → 7. UI/UX → 8. Nội dung → 9. Tối ưu kỹ thuật.

### 13.2 Nguyên tắc sửa

- Xác định nguyên nhân gốc, sửa **đúng chỗ**, không chắp vá, không tạo logic trùng, không phá kiến trúc MVC hiện có.
- Không tự mở rộng nghiệp vụ; không xóa chức năng đang hoạt động tốt.
- Không đổi giao diện theo sở thích cá nhân nếu không có lợi ích rõ ràng.
- Bất kỳ thay đổi CSDL phải đi qua migration an toàn + đánh giá tác động.

### 13.3 Quy tắc migration (bắt buộc)

1. Tạo file mới: `database/migrations/2026MMDD_NN_mo_ta_ngan.sql` (số thứ tự tiếp theo).
2. Migration phải **idempotent khi có thể** (`IF NOT EXISTS`, `WHERE ... IS NULL`, backfill có điều kiện) và có comment đầu file.
3. **Bắt buộc regenerate file gộp** `database/migrations/00_TAT_CA_MIGRATIONS.sql` (ghép tất cả file theo thứ tự) —
   vì người dùng cài mới chỉ chạy: `schema.sql` → `seed_data.sql` → `00_TAT_CA_MIGRATIONS.sql`.
   Nếu không regenerate, bản cài mới sẽ **thiếu** thay đổi của bạn.
4. Cập nhật `database/migrations/README.md` (mục lục + mục đích từng migration).
5. Với CSDL đang chạy: **sao lưu trước** (`mysqldump` vào `database/backups/`), chạy, rồi kiểm chứng bằng số liệu.
6. Không sửa trực tiếp `schema.sql`/`seed_data.sql` cho thay đổi cấu trúc khi đã có dữ liệu — trừ khi đồng thời cập nhật migration tương ứng.

### 13.4 Bài học bắt buộc (đã từng gây lỗi — không tái phạm)

- **Không** chạy `UPDATE` theo nhãn trạng thái trên **mọi bảng**: mỗi bảng có bộ trạng thái riêng.
  Ví dụ: `KeHoachSanXuat` dùng `Đã hoàn thành` — **không** đổi thành `Hoàn tất` (sẽ vi phạm CHECK hoặc sai nghĩa).
  Chỉ sửa trong đúng bảng; **sao lưu các dòng bị đổi** trước khi UPDATE (xuất câu `UPDATE` khôi phục).
- `SnapshotTonKhoKiemKe` = 0 dòng là **bình thường** (chụp lazy khi ghi kết quả kiểm kê lần đầu) — không phải lỗi dữ liệu.
- Không đổi tiền tố class CSS `cukcuk-*`; không tạo bộ component thứ hai.
- Khi sửa dữ liệu phải chứng minh **trước/sau** và kiểm chứng lại tồn kho + sổ cái (baseline ở mục 0.3).
- Không kết luận "đã sửa" khi chưa chạy lại kiểm chứng tương ứng.

### 13.5 Cải thiện UI/UX

**Được phép:** chuẩn hoá màu trạng thái (theo mục 6) · điều chỉnh khoảng cách/typography trong khuôn khổ hiện có ·
sắp xếp lại nội dung trang · cải thiện bảng dữ liệu nhiều cột · chuẩn hoá biểu mẫu · cải thiện empty/error state ·
cải thiện thông báo · sửa lỗi hiển thị · tối ưu responsive (khi kiểm thử được).

**Không được:** đổi nhận diện thương hiệu · tạo giao diện khác thiết kế chung · thêm biểu đồ không có dữ liệu thật ·
bỏ thông tin nghiệp vụ quan trọng · "làm đẹp" bằng cách che giấu trạng thái lỗi · đổi ý nghĩa dữ liệu khi định dạng.

---

# PHẦN VIII — REGRESSION TESTING

## 14. KIỂM THỬ SAU ĐIỀU CHỈNH

| Nhóm | Nội dung kiểm tra |
|---|---|
| Backend | `php -l` · route · controller · model · validation · transaction · CSDL |
| Frontend | layout · CSS · JS · form · table · navigation · modal · responsive |
| Business | nhập kho · lưu trữ/gán lô · điều chuyển · xuất kho + FEFO · kiểm kê · hàng bất thường · báo cáo |
| Security | authentication · authorization · phạm vi kho · kiểm soát dữ liệu đầu vào (mảng/kiểu dữ liệu, CSRF) |

Bảng bắt buộc trong báo cáo:

| Chức năng | Trước sửa | Sau sửa | Bằng chứng (lệnh đã chạy / file:dòng) | Kết quả |
|---|---|---|---|---|

**Không xác nhận PASS nếu chưa có bằng chứng chạy thực tế.**

---

# PHẦN IX — BÁO CÁO VÀ CẬP NHẬT TÀI LIỆU

## 15. BÁO CÁO REVIEW

**Một báo cáo tổng hợp duy nhất:** `docs/claude_handover/FINAL_PRODUCT_REVIEW_REPORT.md`.

Nội dung: đánh giá tổng quan · UI/UX · nội dung hiển thị · nghiệp vụ · module · route/navigation · CSDL · phân quyền ·
danh sách lỗi phát hiện (kèm mức độ & bằng chứng) · lỗi đã sửa · cải tiến UI/UX · kết quả kiểm thử · vấn đề còn tồn tại ·
khả năng demo · kết luận.

**Không tạo thêm báo cáo trùng.** Các tài liệu đã có chỉ **cập nhật trạng thái** khi có bằng chứng:
`CLAUDE_REVIEW_REPORT.md` (nhật ký audit) · `KNOWN_ISSUES_AND_TECHNICAL_DEBT.md` · `MODULE_MAP.md` ·
`ROUTE_AND_NAVIGATION_MAP.md` · `USE_CASE_IMPLEMENTATION_MAP.md` · `TEST_DATA_AND_DEMO_GUIDE.md`
(và `docs/FINAL_ACCEPTANCE_REPORT.md`, `docs/FINAL_USE_CASE_TEST_MATRIX.md` nếu có thay đổi trạng thái nghiệm thu).

Quy ước trình bày báo cáo: tiếng Việt; mỗi kết luận gắn nhãn `[VERIFIED]` / `[STATIC]` / `[BLOCKED]`; không dùng "có vẻ", "chắc là".

---

# PHẦN X — QUY TRÌNH THỰC HIỆN (6 BATCH)

## BATCH 00 — BASELINE & TÁI XÁC NHẬN

- Kiểm tra `git status`, branch, thay đổi chưa commit; xác định môi trường & cấu hình CSDL.
- Chạy lại các lệnh kiểm chứng baseline (mục 0.3, phụ lục A), ghi số liệu **thực tế** và chênh lệch so với baseline.
- Đọc `KNOWN_ISSUES_AND_TECHNICAL_DEBT.md` để không lặp lại việc đã làm.
- **Kết quả:** bảng baseline hiện tại + danh sách việc đã hoàn thành / còn mở.

## BATCH 01 — UI/UX & CONTENT AUDIT (trọng tâm: các trang còn yếu)

- Rà checklist mục 5 cho từng trang; xác định **danh sách trang chưa được xử lý tốt** (ưu tiên theo tần suất dùng của từng vai trò).
- Rà nội dung tiếng Việt, thuật ngữ, định dạng dữ liệu (mục 7).
- Ghi nhận: vấn đề · trang · mức độ · ảnh hưởng · đề xuất (gắn nhãn `[STATIC]` nếu chưa xem trên trình duyệt).
- **Kết quả:** Báo cáo UI/UX & Content Audit có danh sách ưu tiên.

## BATCH 02 — BUSINESS LOGIC AUDIT

- Đối chiếu 29 mục UC trong `USE_CASE_IMPLEMENTATION_MAP.md` với code + CSDL; tập trung 4 UC đang PARTIAL.
- Kiểm tra 4 luồng chính + kiểm kê + hàng bất thường theo mục 8; kiểm tra liên module theo mục 9.
- Kiểm tra bất biến tồn kho/sổ cái sau mỗi luồng bằng truy vấn đối chiếu.
- Riêng F-05: chứng minh bằng truy vấn xem có phải **lỗi dữ liệu**; kết luận rõ "sửa" hoặc "không sửa (ghi nhận)".
- **Kết quả:** Báo cáo Business Logic Audit.

## BATCH 03 — ROUTE, DATA & FUNCTIONAL AUDIT

- Kiểm 66 GET + 66 POST: route tồn tại, đúng method, có permission, Controller có action, View tồn tại.
- Ma trận route × vai trò; phát hiện 403 sai, trang không tồn tại, View thiếu dữ liệu, nút không có endpoint.
- Đánh giá dữ liệu kiểm thử (mục 11) và phân loại A–E (thiếu dữ liệu / thiếu liên kết / thiếu chức năng / lỗi logic / lỗi điều hướng).
- **Kết quả:** Báo cáo Functional & Data Audit.

## BATCH 04 — FIX & IMPROVEMENT (có kiểm soát)

- Chỉ sửa lỗi **đã xác nhận nguyên nhân**, phạm vi hẹp, ưu tiên theo mục 13.1.
- Sau mỗi nhóm sửa: `php -l` + kiểm chứng bằng truy vấn/dữ liệu; ghi bằng chứng trước–sau.
- Nếu phải đổi CSDL: theo quy tắc mục 13.3 (migration mới + regenerate file gộp + README + sao lưu).
- Thay đổi lớn (nghiệp vụ, phân quyền, kiến trúc) → **báo cáo và chờ duyệt**, không tự làm.
- **Kết quả:** phiên bản đã điều chỉnh + nhật ký sửa lỗi.

## BATCH 05 — FINAL REGRESSION & ACCEPTANCE

- Chạy lại toàn bộ kiểm thử theo mục 14; so với baseline Batch 00 để phát hiện hồi quy.
- Kiểm thử liên module, phân quyền, dữ liệu, giao diện (phần không kiểm thử được phải khai báo rõ).
- Đánh giá khả năng demo theo `TEST_DATA_AND_DEMO_GUIDE.md`.
- **Kết quả:** `FINAL_PRODUCT_REVIEW_REPORT.md` + cập nhật trạng thái các tài liệu liên quan.

---

# PHẦN XI — NGUYÊN TẮC BẢO VỆ HỆ THỐNG

## 17. BẮT BUỘC

Trước khi làm: kiểm `git status`/branch · xác định thay đổi chưa commit · kiểm cấu hình CSDL · xác định môi trường ·
đảm bảo có phương án khôi phục (sao lưu trước khi đổi dữ liệu).

**Không được:** reset CSDL đang dùng · xóa dữ liệu thật · xóa file không rõ chức năng · ghi đè thay đổi chưa xác nhận ·
tự đổi nghiệp vụ hoặc ma trận phân quyền · tự commit/push · chạy thao tác phá hủy dữ liệu ·
chạy `UPDATE` theo nhãn trạng thái trên toàn bộ các bảng.

Mọi thay đổi phải truy vết được: nêu file, dòng, câu SQL, số dòng trước/sau và cách khôi phục.

---

# PHẦN XII — CÁCH BẮT ĐẦU & TIÊU CHUẨN HOÀN THÀNH

## 18. CÁC BƯỚC KHỞI ĐỘNG

1. Đọc bộ tài liệu `docs/claude_handover/` (mục 3) + tài liệu `docs/` liên quan.
2. Kiểm tra mã nguồn, CSDL, môi trường (mục 0) và chạy baseline (Batch 00).
3. Thực hiện BATCH 01 → 03 ở chế độ **chỉ kiểm tra, đánh giá**.
4. Tổng hợp vấn đề thành danh sách có mã, mức độ, ưu tiên, bằng chứng.
5. Phân tách: **sửa an toàn ngay** vs **cần chủ dự án xác nhận**.
6. Báo cáo kết quả audit + kế hoạch sửa; chỉ sau đó mới sang BATCH 04.

Không sửa hàng loạt, không refactor toàn hệ thống trong giai đoạn audit.

## 19. TIÊU CHUẨN HOÀN THÀNH

FeedWare được coi là hoàn thiện khi: giao diện nhất quán · nội dung tiếng Việt chính xác · các trang hiển thị đúng dữ liệu ·
route hoạt động · không có nút thao tác vô nghĩa · biểu mẫu hoạt động đúng (validate 2 lớp) · chức năng chính thực hiện được ·
quy trình nghiệp vụ chính xác · dữ liệu giữa các module nhất quán · **tồn kho không sai lệch** · phân quyền đúng ·
đủ dữ liệu kiểm thử/demo · không còn lỗi Critical/High chưa xử lý · **có kết quả kiểm thử thực tế kèm bằng chứng**.

Kết luận bằng **một** trong ba trạng thái: `READY FOR DEMO` · `READY WITH LIMITATIONS` · `NOT READY`.
Không đánh giá cao hơn thực tế cho phần chưa kiểm thử (F-06 chưa có trình duyệt ⇒ tối đa `READY WITH LIMITATIONS`).

## 20. YÊU CẦU CUỐI CÙNG

Review FeedWare như một sản phẩm bàn giao từ đội khác: đừng chỉ tìm lỗi code — đánh giá cách **người dùng hiểu, thao tác và hoàn thành công việc**.
Mỗi trang phải có mục đích rõ ràng · mỗi nút phải làm đúng hành động · mỗi dữ liệu hiển thị phải có nguồn gốc và ý nghĩa ·
mỗi quy trình phải có điều kiện và trạng thái hợp lý · mỗi module phải kết nối đúng với module liên quan.
Ưu tiên **chất lượng nghiệp vụ, tính chính xác dữ liệu và trải nghiệm người dùng** hơn việc thêm chức năng không cần thiết.

---

## PHỤ LỤC A — LỆNH KIỂM CHỨNG BASELINE

```bat
cd /d c:\xampp\htdocs\feedware

REM 1) Cu phap PHP (chay cho tung file da sua)
c:\xampp\php\php.exe -l app\Models\BienBanKiemKe.php

REM 2) Ton kho & bat bien
c:\xampp\mysql\bin\mysql.exe -u root --default-character-set=utf8 feed_wms -e "SELECT COUNT(*) dong, ROUND(SUM(soLuongTon),1) kg FROM TonKho; SELECT COUNT(*) vi_pham FROM TonKho WHERE soLuongCachLy > soLuongTon; SELECT COUNT(*) ton_am FROM TonKho WHERE soLuongTon < 0;"

REM 3) Trang thai bien ban kiem ke
c:\xampp\mysql\bin\mysql.exe -u root --default-character-set=utf8 feed_wms -e "SELECT trangThai, COUNT(*) FROM BienBanKiemKe GROUP BY trangThai;"

REM 4) Cai moi thu nghiem: schema -> seed -> file gop migration
c:\xampp\mysql\bin\mysql.exe -u root -e "DROP DATABASE IF EXISTS feed_wms_install_check; CREATE DATABASE feed_wms_install_check CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;"
c:\xampp\mysql\bin\mysql.exe -u root --default-character-set=utf8mb4 feed_wms_install_check < database\schema.sql
c:\xampp\mysql\bin\mysql.exe -u root --default-character-set=utf8mb4 feed_wms_install_check < database\seed_data.sql
c:\xampp\mysql\bin\mysql.exe -u root --default-character-set=utf8 feed_wms_install_check < database\migrations\00_TAT_CA_MIGRATIONS.sql
```

## PHỤ LỤC B — KIỂM THỬ PHÂN QUYỀN

- Dùng tài khoản **đúng vai trò** cho từng kịch bản; không dùng `admin` để kiểm thử nghiệp vụ kho (admin chỉ xem/quản trị).
- Danh sách tài khoản demo: `docs/claude_handover/TEST_DATA_AND_DEMO_GUIDE.md`.
- Mỗi cặp (route × vai trò) ghi kết quả mong đợi từ `PERMISSION_MATRIX.md` và kết quả thực tế; lệch phải phân loại nguyên nhân.


PHẦN XIII — VERSION 0.0 FIRST STABLE RELEASE
HOÀN THIỆN SẢN PHẨM VÀ ĐÓNG GÓI PHIÊN BẢN ĐẦU TIÊN
21. MỤC TIÊU PHÁT HÀNH VERSION 0.0

Đợt review này không nhằm phát triển thêm nhiều chức năng mới.

Mục tiêu cuối cùng là đưa FeedWare trở thành một sản phẩm phần mềm có thể:

Tải mã nguồn về máy tính.
Thiết lập môi trường theo hướng dẫn.
Khởi tạo Database đơn giản.
Khởi chạy hệ thống.
Đăng nhập bằng tài khoản được cung cấp.
Sử dụng các chức năng theo đúng quyền.
Thực hiện đầy đủ các luồng nghiệp vụ hiện có.
Kiểm thử và trình diễn mà không gặp lỗi hệ thống ngoài dự kiến.

Đây là phiên bản phát hành đầu tiên:

FeedWare Version 0.0 — First Stable Release

21.1 Nguyên tắc phát triển
Ưu tiên hoàn thiện hơn mở rộng.
Ưu tiên ổn định hơn bổ sung tính năng.
Ưu tiên tính dễ sử dụng hơn sự phức tạp.
Ưu tiên code dễ đọc, dễ bảo trì hơn các giải pháp quá phức tạp.
Giữ nguyên kiến trúc MVC, công nghệ và nghiệp vụ hiện tại.
Không thêm chức năng nếu không thực sự cần thiết.
Không thay đổi nghiệp vụ đã được xác nhận là đúng.

Không biến Version 0.0 thành một dự án viết lại từ đầu.

Chỉ tập trung sửa lỗi, cải thiện những điểm chưa tốt và hoàn thiện các chức năng đã được triển khai.

22. APPLICATION STABILITY — ĐẢM BẢO HỆ THỐNG CHẠY ỔN ĐỊNH

Đây là yêu cầu bắt buộc trước khi phát hành.

22.1 Kiểm tra khả năng khởi chạy

Đảm bảo hệ thống hoạt động đúng trên môi trường đã xác định:

Windows.
XAMPP.
Apache.
PHP.
MySQL/MariaDB.
PHP mysqli.
Các extension PHP cần thiết.

Kiểm tra:

Apache khởi động được.
MySQL khởi động được.
PHP kết nối Database thành công.
Router hoạt động.
Session hoạt động.
Authentication hoạt động.
Permission hoạt động.
Các trang được render đúng.
Các biểu mẫu POST hoạt động.
CSRF hoạt động.
Các tài nguyên CSS, JavaScript và hình ảnh được tải đúng.

Không yêu cầu người dùng cài đặt những công nghệ không cần thiết.

22.2 Kiểm tra lỗi toàn hệ thống

Rà soát và xử lý các lỗi:

PHP Fatal Error.
PHP Warning không được xử lý.
PHP Notice không cần thiết.
SQL Error.
Database Connection Error.
Undefined Variable.
Undefined Index.
Undefined Array Key.
Call to Undefined Method.
Missing View.
Missing Include.
Invalid Route.
JavaScript Runtime Error.
JavaScript Console Error.
AJAX Request Error.
CSRF Error ngoài dự kiến.
Session Error.
Lỗi encoding tiếng Việt.
Lỗi xử lý dữ liệu NULL.
Lỗi kiểu dữ liệu đầu vào.

Không để các lỗi kỹ thuật xuất hiện trực tiếp trên giao diện người dùng.

Trong môi trường phát hành:

Không hiển thị stack trace.
Không hiển thị thông tin kết nối Database.
Không hiển thị đường dẫn nội bộ.
Không hiển thị SQL hoặc tên biến kỹ thuật.
Lỗi phải được ghi nhận vào log phù hợp.

Lưu ý: Những lỗi nghiệp vụ hợp lệ như không đủ tồn kho, không có quyền hoặc dữ liệu đầu vào không hợp lệ vẫn phải được thông báo. Không được che giấu hoặc bỏ qua validation chỉ để hệ thống không hiển thị lỗi.

22.3 Kiểm tra dữ liệu đầu vào

Đảm bảo Backend xử lý an toàn:

NULL.
Chuỗi rỗng.
Số 0.
Số âm.
Số thập phân.
Giá trị vượt giới hạn.
ID không tồn tại.
ID sai kiểu.
Dữ liệu gửi lên không đầy đủ.
Dữ liệu không đúng định dạng.
Request gửi lặp.

Không để một đầu vào bất thường khiến trang bị lỗi 500 hoặc làm hỏng dữ liệu.

22.4 Kiểm tra Transaction

Các nghiệp vụ làm thay đổi tồn kho phải đảm bảo:

Có transaction phù hợp.
Có rollback khi xảy ra lỗi.
Không ghi nhận một phần giao dịch.
Không tạo bút toán trùng.
Không làm lệch sổ cái.
Không thực hiện hai lần khi người dùng gửi yêu cầu lặp.

Kiểm tra khả năng xử lý đồng thời tại các vị trí có rủi ro cập nhật số lượng tồn kho.

23. FUNCTIONAL COMPLETENESS — KHÔNG CÓ CHỨC NĂNG GIẢ

Rà soát toàn bộ những gì người dùng nhìn thấy trên giao diện.

Mỗi thành phần tương tác phải có chức năng thực tế.

23.1 Kiểm tra tất cả nút bấm

Bao gồm:

Thêm mới.
Xem chi tiết.
Chỉnh sửa.
Xóa hoặc ngừng hoạt động.
Tìm kiếm.
Lọc.
Đặt lại bộ lọc.
Phân trang.
Phê duyệt.
Từ chối.
Xác nhận.
Hủy.
Xuất dữ liệu.
In.
Quay lại.
Các thao tác trong Dropdown.
Các hành động trong Modal.

Không để:

Nút không có sự kiện.
Nút không có Route.
Nút dẫn đến trang lỗi.
Nút chỉ hiển thị nhưng không thực hiện hành động.
Nút có hành động không đúng nghiệp vụ.
Nút không cần thiết đối với trạng thái hiện tại.
23.2 Kiểm tra các thành phần giao diện
Dropdown phải có dữ liệu và lựa chọn hoạt động.
Search phải trả về kết quả đúng.
Filter phải thực sự lọc dữ liệu.
Pagination phải chuyển trang chính xác.
Modal phải mở, đóng và xử lý đúng.
Form phải gửi dữ liệu đúng.
Validation phải hoạt động.
Toast phải phản ánh kết quả thật.
Breadcrumb phải điều hướng đúng.
Tab phải chuyển nội dung đúng.
Các liên kết chi tiết phải truyền đúng ID.
Các nút quay lại phải có hành vi hợp lý.
23.3 Kiểm tra tính đầy đủ của chức năng

Lập danh sách tất cả chức năng đang hiển thị trên giao diện.

Mỗi chức năng phải thuộc một trong các trạng thái:

VERIFIED WORKING: Đã kiểm thử và hoạt động đúng.
VERIFIED BUSINESS VALIDATION: Hoạt động đúng, từ chối đầu vào không hợp lệ theo nghiệp vụ.
BLOCKED: Chưa thể kiểm thử do hạn chế môi trường.
DEFECT: Có lỗi cần xử lý.

Không được đánh dấu chức năng hoàn thành chỉ vì Route tồn tại hoặc giao diện đã hiển thị.

Không được tự ý bỏ chức năng khỏi giao diện để làm giảm số lỗi thống kê.

Nếu một chức năng đã xuất hiện trên giao diện nhưng chưa hoàn thiện, phải sửa hoặc báo cáo rõ ràng.

24. UI/UX FINAL POLISH — HOÀN THIỆN TRẢI NGHIỆM NGƯỜI DÙNG

Giao diện hiện tại đã tương đối ổn định. Không thiết kế lại toàn bộ.

Tập trung làm cho các trang hiện có trở nên cân đối, đồng bộ, dễ hiểu và thuận tiện hơn.

24.1 Tính đồng bộ

Các trang cùng loại phải có cách trình bày thống nhất.

Ví dụ:

Các trang danh sách có cùng cấu trúc tiêu đề, bộ lọc, bảng và phân trang.
Các trang chi tiết có cùng cách nhóm thông tin.
Các biểu mẫu có cùng cách bố trí label, input và nút thao tác.
Các trạng thái có cùng cách sử dụng badge.
Các thông báo có cùng phong cách.
Các nút hành động có cùng kích thước và thứ bậc thị giác.

Không để mỗi module tự phát triển một phong cách riêng.

24.2 Cân đối bố cục

Kiểm tra:

Khoảng trắng.
Chiều rộng nội dung.
Chiều cao thành phần.
Khoảng cách giữa các nhóm.
Căn chỉnh tiêu đề.
Căn chỉnh bảng.
Vị trí nút hành động.
Tỷ lệ giữa các cột.
Khả năng đọc dữ liệu.

Không để giao diện quá chật hoặc quá trống.

Không để các thành phần quan trọng bị lệch, chồng lấn hoặc khó thao tác.

24.3 Hỗ trợ người dùng

Giao diện phải giúp người dùng hiểu:

Mình đang ở module nào.
Đang quản lý đối tượng nào.
Trạng thái hiện tại là gì.
Có thể thực hiện hành động nào.
Cần nhập dữ liệu gì.
Tại sao một thao tác không được phép.
Sau khi thao tác thành công thì điều gì đã thay đổi.

Ưu tiên hướng dẫn trực tiếp tại biểu mẫu, thông báo lỗi rõ nghĩa và các Empty State có hướng dẫn hành động tiếp theo.

Không bắt người dùng phải hiểu cấu trúc Database hoặc thuật ngữ kỹ thuật để sử dụng hệ thống.

24.4 Responsive

Kiểm tra các kích thước màn hình phù hợp với ứng dụng quản lý kho:

Desktop.
Laptop.
Tablet.
Mobile ở những trang cần hỗ trợ.

Ưu tiên Desktop và Laptop.

Không bắt buộc biến mọi bảng dữ liệu nghiệp vụ phức tạp thành giao diện mobile hoàn toàn khác. Có thể sử dụng cuộn ngang hoặc bố cục phù hợp, miễn là không mất dữ liệu và thao tác vẫn thực hiện được.

Nếu không có trình duyệt, đánh dấu phần chưa kiểm thử thay vì kết luận đạt.

25. CODE QUALITY — CHUẨN HÓA MÃ NGUỒN

Mục tiêu là code dễ đọc, dễ hiểu, dễ sửa và dễ phát triển tiếp.

Không thực hiện refactor quy mô lớn chỉ để làm code trông đẹp hơn.

25.1 PHP

Rà soát:

Tên biến.
Tên hàm.
Tên phương thức.
Cấu trúc Controller.
Cấu trúc Model.
Truy vấn SQL.
Prepared Statement.
Validation.
Xử lý Exception.
Transaction.
Phân quyền.
Tái sử dụng logic.

Đảm bảo:

Controller không chứa quá nhiều SQL.
Model chịu trách nhiệm truy vấn dữ liệu theo kiến trúc hiện tại.
Không lặp lại logic nghiệp vụ không cần thiết.
Không có hàm không được sử dụng mà không có lý do.
Không có code thử nghiệm hoặc debug còn sót lại.
Không hardcode dữ liệu nghiệp vụ.
Không sử dụng truy vấn SQL ghép chuỗi với dữ liệu đầu vào.
Không tạo thêm dependency không cần thiết.
25.2 JavaScript và CSS

Rà soát:

Code trùng lặp.
Event listener.
Selector.
Hàm không sử dụng.
CSS bị ghi đè không cần thiết.
Style inline lặp lại.
Lỗi tương tác.
Lỗi hiển thị.
Xung đột giữa các trang.

Không thay đổi tiền tố class hiện tại cukcuk-*.

Không phá vỡ các component đang hoạt động.

25.3 Quy tắc an toàn khi refactor

Chỉ refactor khi:

Có lợi ích cụ thể.
Không thay đổi nghiệp vụ.
Không làm thay đổi đầu ra.
Có thể kiểm thử hồi quy.
Phạm vi ảnh hưởng xác định được.

Không thay đổi đồng thời nhiều module nếu không cần thiết.

26. SIMPLIFIED INSTALLATION — ĐÓNG GÓI CÀI ĐẶT ĐƠN GIẢN

Đây là yêu cầu quan trọng của Version 0.0.

Người dùng tải FeedWare về và có thể cài đặt mà không phải tự tìm hiểu, sắp xếp và import lần lượt nhiều file Database.

26.1 Tạo một file SQL cài đặt duy nhất

Tạo file phát hành:

database/FEEDWARE_V0.0_INSTALL.sql

File này phải chứa đầy đủ theo đúng thứ tự:

Cấu trúc Database từ schema.sql.
Dữ liệu ban đầu từ seed_data.sql.
Toàn bộ migration hiện có.
Các thay đổi cấu trúc cần thiết để phiên bản V0.0 chạy được.

Người dùng chỉ cần tạo Database feed_wms và import một file SQL duy nhất.

Không yêu cầu import riêng từng migration.

Không yêu cầu người dùng chạy lần lượt 14 file SQL.

Không tạo hai nguồn cài đặt độc lập có thể bị lệch dữ liệu.

26.2 Quy tắc đồng bộ

FEEDWARE_V0.0_INSTALL.sql là file đóng gói cài mới, được sinh tự động từ các nguồn chuẩn theo thứ tự:

schema.sql → seed_data.sql → migrations theo thứ tự

Không sửa trực tiếp file gộp để tạo thay đổi nghiệp vụ.

Khi có migration mới:

Tạo migration theo quy tắc hiện tại.
Regenerate 00_TAT_CA_MIGRATIONS.sql.
Regenerate FEEDWARE_V0.0_INSTALL.sql.
Kiểm tra lại thứ tự.
Kiểm tra tính toàn vẹn của file.
Cập nhật tài liệu cài đặt.

Không để file cài đặt bị thiếu thay đổi mới nhất.

26.3 Kiểm thử cài đặt sạch

Bắt buộc tạo một Database thử nghiệm mới.

Thực hiện:

Tạo Database trống.
Import duy nhất FEEDWARE_V0.0_INSTALL.sql.
Kiểm tra toàn bộ bảng.
Kiểm tra dữ liệu seed.
Kiểm tra khóa ngoại.
Kiểm tra chỉ mục.
Kiểm tra các ràng buộc.
Kiểm tra tài khoản đăng nhập.
Kiểm tra các dữ liệu liên kết.
Kiểm tra các nghiệp vụ cơ bản.

Không được sử dụng Database hiện tại để kết luận rằng file cài mới hoạt động.

Database thử nghiệm phải được kiểm tra độc lập với Database đang sử dụng.

Không xóa Database đang chạy.

26.4 Tối giản quy trình thiết lập

Tạo tài liệu:

docs/QUICK_START_V0.0.md

Hướng dẫn theo từng bước:

Bước 1: Cài đặt XAMPP.

Bước 2: Tải và giải nén FeedWare vào:

C:\xampp\htdocs\feedware

Bước 3: Khởi động Apache và MySQL.

Bước 4: Mở phpMyAdmin, tạo Database:

feed_wms

Sử dụng charset utf8mb4 và collation phù hợp với schema.

Bước 5: Import duy nhất:

database/FEEDWARE_V0.0_INSTALL.sql

Bước 6: Kiểm tra cấu hình:

config/database.php

Chỉ cần điều chỉnh thông tin kết nối nếu môi trường khác mặc định.

Bước 7: Mở trình duyệt:

http://localhost/feedware/

Bước 8: Đăng nhập bằng tài khoản demo được hướng dẫn trong tài liệu.

Bước 9: Kiểm tra Dashboard và các chức năng chính.

Tài liệu phải có hình ảnh minh họa nếu có điều kiện.

Các lệnh và đường dẫn phải chính xác với cấu trúc dự án thực tế.

26.5 Đóng gói mã nguồn

Chuẩn bị một bản phân phối:

FeedWare_V0.0/

Bao gồm:

Mã nguồn ứng dụng.
Thư mục cấu hình mẫu cần thiết.
File SQL cài đặt duy nhất.
Hướng dẫn cài đặt nhanh.
Tài liệu sử dụng.
Tài khoản demo.
Thông tin phiên bản.
Các tài nguyên cần thiết để ứng dụng hoạt động.

Không đóng gói:

Database backup đang chứa dữ liệu cá nhân hoặc dữ liệu môi trường phát triển.
File log.
File cache tạm.
File debug.
Thông tin bí mật.
Mật khẩu môi trường thực tế.
Các file thử nghiệm không cần thiết.
Thư mục Git nếu không cần phân phối lịch sử phát triển.

Không loại bỏ các file cấu hình hoặc tài nguyên mà ứng dụng cần để chạy.

Nếu môi trường hỗ trợ tạo file ZIP, hãy tạo:

FeedWare_V0.0.zip

Sau đó kiểm tra nội dung ZIP và xác nhận có thể giải nén, cài đặt và chạy độc lập.

27. FINAL ACCEPTANCE — TIÊU CHUẨN NGHIỆM THU VERSION 0.0

Không đánh giá hoàn thành chỉ dựa trên việc code không có lỗi cú pháp.

Phải đạt các nhóm tiêu chí sau:

A. Installation
Có file SQL cài đặt duy nhất.
Cài đặt được trên Database trống.
Có hướng dẫn thiết lập môi trường.
Cấu hình Database rõ ràng.
Không cần cài thêm dependency không cần thiết.
Có tài khoản demo hợp lệ.
B. Application
Apache và PHP chạy được.
Database kết nối được.
Đăng nhập được.
Session hoạt động.
Route hoạt động.
Không có lỗi hệ thống ngoài dự kiến trong các kịch bản đã kiểm thử.
C. Functional
Các chức năng hiển thị đều có hành động thực tế.
Các nút bấm hoạt động.
Form hoạt động.
Search và Filter hoạt động.
Pagination hoạt động.
Modal hoạt động.
Thông báo phản ánh đúng kết quả.
Không có trang lỗi do code hoặc cấu hình sai trong các luồng đã kiểm thử.
D. Business
Các quy trình nghiệp vụ hiện tại hoạt động đúng.
Không sai lệch tồn kho.
Không lệch sổ cái.
Không phát sinh giao dịch trùng.
Không sai trạng thái.
Phân quyền và phạm vi kho đúng.
E. UI/UX
Giao diện đồng nhất.
Bố cục cân đối.
Các trang cùng loại thống nhất.
Nội dung rõ ràng.
Dễ thao tác.
Có hướng dẫn phù hợp.
Không có lỗi hiển thị đã xác nhận.
Responsive được kiểm thử trong phạm vi hỗ trợ.
F. Code Quality
Không có lỗi cú pháp PHP.
Không còn debug code.
Không còn code thử nghiệm gây ảnh hưởng.
Không có truy vấn không an toàn đã xác nhận.
Không có lỗi nghiêm trọng đã biết trong các luồng được kiểm thử.
Không phá vỡ kiến trúc hiện tại.
G. Documentation & Release
Có Quick Start.
Có hướng dẫn sử dụng.
Có file SQL cài đặt.
Có thông tin phiên bản.
Có báo cáo kiểm thử.
Có danh sách hạn chế còn tồn tại.
Có bản đóng gói nếu môi trường cho phép.
27.1 Quy tắc đánh giá

Mỗi nhóm phải được đánh giá bằng bằng chứng.

Chỉ kết luận hoàn thành khi đã thực hiện kiểm tra tương ứng.

Nếu thiếu trình duyệt, không được tự xác nhận các tiêu chí trực quan và tương tác là PASS.

Nếu chưa thể kiểm thử một chức năng do môi trường, phải ghi rõ BLOCKED.

Không được tuyên bố hệ thống hoàn toàn không có lỗi chỉ dựa trên static analysis.

27.2 Kết quả phát hành

Chỉ sử dụng một trong các trạng thái:

READY FOR V0.0 RELEASE: Đã hoàn thành và kiểm thử đủ các tiêu chí phát hành.
READY WITH LIMITATIONS: Có thể sử dụng nhưng vẫn còn giới hạn kiểm thử hoặc vấn đề đã được chấp nhận.
NOT READY: Còn lỗi nghiêm trọng hoặc chưa đáp ứng điều kiện vận hành.

Không phát hành khi còn lỗi Critical hoặc High chưa xử lý.

28. ĐỊNH HƯỚNG PHÁT TRIỂN SAU VERSION 0.0

Sau khi hoàn thành V0.0:

Không tiếp tục tự ý mở rộng hệ thống.

Ưu tiên giữ phiên bản ổn định và chỉ phát triển tiếp khi có yêu cầu cụ thể.

Các phiên bản sau có thể được định hướng:

V0.1: Sửa lỗi phát sinh sau khi sử dụng thực tế.
V0.2: Cải thiện trải nghiệm và tối ưu hiệu năng.
V0.3: Hoàn thiện các yêu cầu bổ sung.
V1.0: Phiên bản ổn định sau quá trình nghiệm thu và sử dụng thực tế.

Đây chỉ là định hướng, không phải yêu cầu phải triển khai ngay.

Yêu cầu cuối cùng: Hãy hoàn thiện FeedWare V0.0 (thậm chí đảm bảo đây là phiên bản V1.0 chạy ổn định mà không phát sinh lỗi hay yêu cầu nào) theo nguyên tắc ít thay đổi nhưng chất lượng cao. Không thêm sự phức tạp không cần thiết. Không làm lại những gì đang hoạt động tốt. Hãy tập trung đảm bảo hệ thống có thể cài đặt, khởi chạy, sử dụng, kiểm thử và bàn giao một cách chuyên nghiệp.





