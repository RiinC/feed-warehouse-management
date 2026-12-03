# SYSTEM ARCHITECTURE
Chi tiết + sơ đồ Mermaid: `docs/SYSTEM_ARCHITECTURE.md`.
**Tóm tắt**: `public/index.php` → `core/bootstrap.php` → `routes/web.php` → `Router::dispatch()` (khớp route → `Auth` → `Permission` → `csrf_verify` cho POST) → Controller → Model (SQL prepared) → View.
- Core: `core/` (Router, Request, Auth, Permission, Model, Database, Controller, Menu).
- Controller không chứa SQL; Model chịu toàn bộ truy vấn + transaction + phạm vi kho.
- View chỉ hiển thị, escape `e()`, dùng helper trong `app/Helpers`.
- Phạm vi kho: `PhamViKho`/`warehouseScope()`; QC dùng `PhanCongKho` + kho chọn trong phiên.