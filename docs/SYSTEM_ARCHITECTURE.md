# KIẾN TRÚC HỆ THỐNG — FEEDWARE

Cập nhật: 30/11/2026 · PHP thuần MVC · MariaDB 10.4 · nhánh `merge-code`

## 1. Tổng quan

```mermaid
flowchart TD
    B[Trình duyệt] --> PI[public/index.php]
    PI --> BS[core/bootstrap.php]
    BS --> RT[routes/web.php]
    BS --> R[core/Router]
    R --> A[core/Auth] --> P[core/Permission]
    R --> C[App\Controllers]
    C --> M[App\Models] --> DB[(MariaDB)]
    C --> V[App\Views + layouts] --> B
```

## 2. Cấu trúc thư mục thực tế

| Thư mục | Nội dung |
|---|---|
| `public/` | Document root: `index.php`, `assets/{css,js,images}` |
| `app/Controllers` | 18 controller, mỗi module một controller; không viết SQL |
| `app/Models` | 27 model: SQL prepared, transaction, kiểm tra trạng thái, phạm vi kho |
| `app/Views` | Views theo module + `layouts/` + `components/` + partials |
| `app/Helpers` | bảng dữ liệu, phân trang (kèm dòng tổng kết), form lọc, badge, breadcrumb, modal xác nhận |
| `core/` | `Router`, `Request`, `Auth`, `Permission`, `Model`, `Database`, `Controller`, `Menu`, `helpers.php` |
| `config/` | `app.php`, `database.php`, `permissions.php`, `constants.php`, `menu.php`, `menu-layout.php` |
| `routes/web.php` | Bảng định tuyến duy nhất: path + controller/action + module/quyền |
| `database/` | `schema.sql`, `seed_data.sql`, `cap-nhat-db-cu.sql`, `migrations/`, `backups/` |

## 3. Luồng xử lý request

```mermaid
sequenceDiagram
    participant U as Trình duyệt
    participant R as Router
    participant P as Permission
    participant C as Controller
    participant M as Model
    U->>R: GET/POST /path
    R->>R: khớp route (method + path)
    alt Route có module
        R->>R: Auth::check()
        R->>P: can(module, action)
        opt POST
            R->>R: csrf_verify()
        end
        R->>C: gọi action
        C->>M: nghiệp vụ (prepared statement)
        M-->>C: dữ liệu đã áp phạm vi kho
        C-->>U: render View / redirect (PRG)
    else Không đăng nhập / không đủ quyền
        R-->>U: chuyển login / 403 kèm lý do
    end
```

Kiểm soát tập trung: đăng nhập + quyền + CSRF tại `Router::dispatch()`; escape output bằng `e()`; phạm vi kho tại `PhamViKho` / `Controller::warehouseScope()`.

## 4. Hiện trạng đã kiểm chứng

- **58 route GET + 57 route POST**; tất cả trỏ tới class/method tồn tại và có action trong ma trận quyền.
- **42 bảng** CSDL (40 trong `schema.sql` + `PhamViKiemKe`, `SnapshotTonKhoKiemKe` do migration tạo).
- Sổ cái `LichSuBienDongTonKho` vs `TonKho`: **0 dòng lệch** (đã đối soát, migration 12).

## 5. Toàn vẹn tồn kho

```mermaid
erDiagram
    Kho ||--o{ KhuVuc : co
    KhuVuc ||--o{ ViTriLuuTru : co
    ViTriLuuTru ||--o{ TonKho : luu
    HangHoa ||--o{ LoHang : co_lo
    LoHang ||--o{ TonKho : ton_tai
    TonKho ||--o{ LichSuBienDongTonKho : phat_sinh
```

- `TonKho.soLuongTon` = tồn vật lý; `soLuongCachLy` = hàng bất thường; **khả dụng = ton − cachLy**.
- `soLuongDaGiu` đã bỏ dùng (quyết định C-6), hiện luôn 0.
- `LichSuBienDongTonKho` append-only, 2 trigger chặn UPDATE/DELETE.
- Mọi thao tác ảnh hưởng tồn: transaction + `SELECT … FOR UPDATE` + cập nhật có điều kiện + rollback khi lỗi.

## 6. Bảo mật

Prepared statement 100%; CSRF mọi POST; escape output; kiểm tra quyền **và** phạm vi bản ghi (chống IDOR); quản trị viên chỉ xem dữ liệu nghiệp vụ + action hệ thống được cấp riêng; `debug` mặc định false (`FW_DEBUG=1` khi phát triển).

## 7. Giới hạn đã biết (không mô tả quá phạm vi)

- Chưa kiểm thử UI trên trình duyệt thật — xem `QA_G03_BROWSER_TEST_REPORT.md`.
- Không hỗ trợ điều chuyển liên kho (quyết định Q8).
- Báo cáo hạn dùng/FEFO + KPI dashboard: trạng thái thực hiện ghi tại `PROMPT_COMPLIANCE_AUDIT.md`.
