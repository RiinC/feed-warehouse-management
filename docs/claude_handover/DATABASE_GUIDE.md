# DATABASE GUIDE
Danh sách bảng/trường/quan hệ: `docs/DATABASE_DOCUMENTATION.md`; migration: `database/migrations/README.md`.
**Cần nhớ**:
- `TonKho(maLoHang, maViTri)` là **nguồn tồn duy nhất**; `soLuongTon` = tổng bút toán `LichSuBienDongTonKho` cùng cặp khóa (0 lệch).
- Khả dụng = `soLuongTon − soLuongCachLy`; `soLuongDaGiu` đã bỏ dùng (luôn 0).
- Sổ cái append-only: 2 trigger chặn UPDATE/DELETE → điều chỉnh phải bằng bút toán mới.
- `LuuKho` chỉ là sổ phân bổ vị trí, **không** cộng vào tồn/sức chứa.
- Không có bảng tồn tổng; tổng theo kho/vị trí tính bằng join `ViTriLuuTru → KhuVuc → Kho`.