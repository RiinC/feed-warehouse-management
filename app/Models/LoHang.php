<?php
namespace App\Models;

use Core\Model;

class LoHang extends Model
{
    /** Kho nhận gắn với phiếu tiếp nhận của lô. */
    public static function maKhoTiepNhan(string $maLoHang): ?string
    {
        $row = static::one('SELECT kv.maKho FROM LoHang lh
            INNER JOIN PhieuTiepNhan ptn ON ptn.maPhieuTiepNhan = lh.maPhieuTiepNhan
            INNER JOIN ViTriLuuTru vt ON vt.maViTri = ptn.maViTriTam
            INNER JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc
            WHERE lh.maLoHang = ? LIMIT 1', [$maLoHang]);
        return isset($row['maKho']) ? (string)$row['maKho'] : null;
    }

    // =================================================
    // UC07 - TRA CỨU LÔ HÀNG CẦN KIỂM TRA
    // =================================================

    private static function cauTruyVanUC07(): string
    {
        return "
            SELECT
                lh.maLoHang,
                hh.tenHangHoa AS tenLoHang,
                hh.loaiHangHoa,
                lh.soLuongBanDau AS soLuongTiepNhan,
                hh.donViTinhChuan AS donViTinh,
                COALESCE(ptn.ngayTiepNhan, lh.ngayTao) AS thoiGianTiepNhan,
                lh.trangThaiVongDoi AS trangThaiLo,
                lh.trangThaiQC AS trangThaiQC,
                CASE
                    WHEN COALESCE(bb.soBienBan, 0) > 0
                        THEN 'Đã kiểm tra, chờ xác nhận'
                    ELSE lh.trangThaiQC
                END AS trangThaiChatLuong,
                COALESCE(bb.soBienBan, 0) AS soBienBanChoDuyet,
                CASE WHEN COALESCE(bb.soBienBan, 0) > 0 THEN 1 ELSE 0 END AS coBienBanChoDuyet,
                CASE WHEN COALESCE(bb.soBienBan, 0) = 0 THEN 1 ELSE 0 END AS coTheKiemTraMoi,
                ptn.ghiChu
            FROM LoHang lh
            INNER JOIN HangHoa hh ON lh.maHangHoa = hh.maHangHoa
            LEFT JOIN PhieuTiepNhan ptn ON lh.maPhieuTiepNhan = ptn.maPhieuTiepNhan
            LEFT JOIN (
                SELECT maLoHang, COUNT(*) AS soBienBan
                FROM BienBanKiemDinhChatLuong
                WHERE trangThai = 'Chờ duyệt'
                GROUP BY maLoHang
            ) bb ON bb.maLoHang = lh.maLoHang
            WHERE lh.trangThaiQC = 'Chờ kiểm tra'
                AND hh.loaiHangHoa IN ('Nguyên liệu', 'Thành phẩm', 'Bao bì', 'Bán thành phẩm', 'Phụ gia')
        ";
    }

    private static function boLocUC07(string $maLoHang, string $tuNgay, string $denNgay): array
    {
        $sql = static::cauTruyVanUC07();
        $params = [];
        if ($maLoHang !== '') {
            $sql .= ' AND lh.maLoHang = ?';
            $params[] = $maLoHang;
        }
        if ($tuNgay !== '') {
            $sql .= ' AND COALESCE(ptn.ngayTiepNhan, lh.ngayTao) >= ?';
            $params[] = $tuNgay . ' 00:00:00';
        }
        if ($denNgay !== '') {
            $sql .= ' AND COALESCE(ptn.ngayTiepNhan, lh.ngayTao) < DATE_ADD(?, INTERVAL 1 DAY)';
            $params[] = $denNgay;
        }
        return [$sql, $params];
    }

    public static function traCuuLoHangCanKiemTra(string $maLoHang = '', string $tuNgay = '',
        string $denNgay = '', int $trang = 1, ?int $soLuongMoiTrang = null): array
    {
        [$sql, $params] = static::boLocUC07($maLoHang, $tuNgay, $denNgay);
        $sql .= ' ORDER BY thoiGianTiepNhan DESC, lh.maLoHang DESC';
        if ($soLuongMoiTrang !== null) {
            $trang = max(1, $trang);
            $soLuongMoiTrang = max(1, min(100, $soLuongMoiTrang));
            $offset = ($trang - 1) * $soLuongMoiTrang;
            $sql .= " LIMIT $soLuongMoiTrang OFFSET $offset";
        }
        return static::all($sql, $params);
    }

    public static function demLoHangCanKiemTra(string $maLoHang = '', string $tuNgay = '', string $denNgay = ''): int
    {
        [$sql, $params] = static::boLocUC07($maLoHang, $tuNgay, $denNgay);
        $rows = static::all("SELECT COUNT(*) AS tongSo FROM ($sql) AS danhSach", $params);
        return (int)($rows[0]['tongSo'] ?? 0);
    }

    public static function chiTietLoHangCanKiemTra(string $maLoHang): ?array
    {
        return static::one(static::cauTruyVanUC07() . ' AND lh.maLoHang = ? LIMIT 1', [$maLoHang]);
    }

    // =================================================
    // UC08 - GHI NHẬN KẾT QUẢ KIỂM TRA CHẤT LƯỢNG
    // =================================================

    private static function cauTruyVanUC08(): string
    {
        // Giữ cả lô có biên bản chờ duyệt để xem/sửa/xóa theo quyền.
        return static::cauTruyVanUC07();
    }

    public static function layLoHangUC08(string $maLoHang): ?array
    {
        return static::one(static::cauTruyVanUC08() . ' AND lh.maLoHang = ? LIMIT 1', [$maLoHang]);
    }

    public static function conChoKiemTraUC08(string $maLoHang): bool
    {
        // Giữ ngữ nghĩa cũ: lô còn thuộc phạm vi xử lý UC08.
        return static::layLoHangUC08($maLoHang) !== null;
    }

    // Chỉ dùng khi cần kiểm tra khả năng tạo biên bản mới.
    public static function coTheKiemTraMoiUC08(string $maLoHang): bool
    {
        $loHang = static::layLoHangUC08($maLoHang);
        return $loHang !== null && (int)$loHang['coTheKiemTraMoi'] === 1;
    }

    public static function layTieuChiKiemTraUC08(string $maLoHang): array
    {
        return static::all("
            SELECT tc.maTieuChi, tc.tenTieuChi, tc.loaiHangHoa, tc.donViDo,
                tc.giaTriToiThieu, tc.giaTriToiDa, tc.phuongPhapKiemTra
            FROM TieuChiKiemTra tc
            INNER JOIN HangHoa hh ON (tc.loaiHangHoa = hh.loaiHangHoa OR tc.loaiHangHoa = 'Chung')
            INNER JOIN LoHang lh ON lh.maHangHoa = hh.maHangHoa
            WHERE lh.maLoHang = ? AND lh.trangThaiQC = 'Chờ kiểm tra'
                AND hh.loaiHangHoa IN ('Nguyên liệu', 'Thành phẩm', 'Bao bì', 'Bán thành phẩm', 'Phụ gia')
            ORDER BY tc.maTieuChi ASC
        ", [$maLoHang]);
    }

    public static function coBienBanChoDuyetUC08(string $maLoHang): bool
    {
        $bienBan = static::one("SELECT maBienBan FROM BienBanKiemDinhChatLuong
            WHERE maLoHang = ? AND trangThai = 'Chờ duyệt' LIMIT 1", [$maLoHang]);
        return $bienBan !== null;
    }

    // =================================================
    // UC09 - XÁC NHẬN KẾT QUẢ KIỂM TRA CHẤT LƯỢNG
    // =================================================

    private static function dieuKienPhanQuyenUC09(): string
    {
        return "EXISTS (
            SELECT 1 FROM NhanVien nvql
            WHERE nvql.maNhanVien = ? AND nvql.trangThai = 'Đang làm việc'
                AND nvql.vaiTro IN ('Quản trị viên', 'Quản lý kho')
        )";
    }

    private static function cauTruyVanUC09(): string
    {
        $dieuKienPhanQuyen = static::dieuKienPhanQuyenUC09();
        return "
            SELECT lh.maLoHang, lh.maHangHoa, lh.maPhieuTiepNhan,
                hh.tenHangHoa AS tenLoHang, hh.loaiHangHoa,
                lh.soLuongBanDau AS soLuongTiepNhan, hh.donViTinhChuan AS donViTinh,
                COALESCE(ptn.ngayTiepNhan, lh.ngayTao) AS thoiGianTiepNhan,
                lh.trangThaiVongDoi AS trangThaiLo, lh.trangThaiQC AS trangThaiQC,
                'Đã kiểm tra, chờ xác nhận' AS trangThaiChatLuong,
                ptn.ghiChu,
                (SELECT COUNT(*) FROM BienBanKiemDinhChatLuong bb
                    WHERE bb.maLoHang = lh.maLoHang AND bb.trangThai = 'Chờ duyệt') AS soBienBanChoDuyet
                ,(SELECT COUNT(*) FROM KetQuaKiemTra kq
                    JOIN BienBanKiemDinhChatLuong bb ON bb.maBienBan = kq.maBienBan
                    WHERE bb.maLoHang = lh.maLoHang AND bb.trangThai = 'Chờ duyệt') AS soTieuChiDaKiemTra
                ,(SELECT COUNT(*) FROM TieuChiKiemTra tc
                    WHERE tc.loaiHangHoa = hh.loaiHangHoa OR tc.loaiHangHoa = 'Chung') AS soTieuChiCanKiemTra
            FROM LoHang lh
            INNER JOIN HangHoa hh ON lh.maHangHoa = hh.maHangHoa
            LEFT JOIN PhieuTiepNhan ptn ON lh.maPhieuTiepNhan = ptn.maPhieuTiepNhan
            WHERE lh.trangThaiQC = 'Chờ kiểm tra'
                AND hh.loaiHangHoa IN ('Nguyên liệu', 'Thành phẩm', 'Bao bì', 'Bán thành phẩm', 'Phụ gia')
                AND EXISTS (SELECT 1 FROM BienBanKiemDinhChatLuong bb
                    WHERE bb.maLoHang = lh.maLoHang AND bb.trangThai = 'Chờ duyệt')
                AND $dieuKienPhanQuyen
        ";
    }

    private static function boLocUC09(string $maNhanVienDuyet, string $maLoHang, string $tuNgay, string $denNgay): array
    {
        $sql = static::cauTruyVanUC09();
        $params = [$maNhanVienDuyet];
        if ($maLoHang !== '') {
            $sql .= ' AND lh.maLoHang = ?';
            $params[] = $maLoHang;
        }
        if ($tuNgay !== '') {
            $sql .= ' AND COALESCE(ptn.ngayTiepNhan, lh.ngayTao) >= ?';
            $params[] = $tuNgay . ' 00:00:00';
        }
        if ($denNgay !== '') {
            $sql .= ' AND COALESCE(ptn.ngayTiepNhan, lh.ngayTao) < DATE_ADD(?, INTERVAL 1 DAY)';
            $params[] = $denNgay;
        }
        return [$sql, $params];
    }

    public static function traCuuLoHangChoXacNhanUC09(string $maNhanVienDuyet, string $maLoHang = '',
        string $tuNgay = '', string $denNgay = '', int $trang = 1, ?int $soLuongMoiTrang = null): array
    {
        if ($maNhanVienDuyet === '') return [];
        [$sql, $params] = static::boLocUC09($maNhanVienDuyet, $maLoHang, $tuNgay, $denNgay);
        $sql .= ' ORDER BY thoiGianTiepNhan DESC, lh.maLoHang DESC';
        if ($soLuongMoiTrang !== null) {
            $trang = max(1, $trang);
            $soLuongMoiTrang = max(1, min(100, $soLuongMoiTrang));
            $offset = ($trang - 1) * $soLuongMoiTrang;
            $sql .= " LIMIT $soLuongMoiTrang OFFSET $offset";
        }
        return static::all($sql, $params);
    }

    public static function demLoHangChoXacNhanUC09(string $maNhanVienDuyet, string $maLoHang = '',
        string $tuNgay = '', string $denNgay = ''): int
    {
        if ($maNhanVienDuyet === '') return 0;
        [$sql, $params] = static::boLocUC09($maNhanVienDuyet, $maLoHang, $tuNgay, $denNgay);
        $rows = static::all("SELECT COUNT(*) AS tongSo FROM ($sql) AS danhSach", $params);
        return (int)($rows[0]['tongSo'] ?? 0);
    }

    /** Lô đã có kết luận QC được duyệt trong kho của quản lý, để theo dõi sau khi rời hàng chờ xác nhận. */
    public static function traCuuLoHangDaXuLyUC09(string $maNhanVienDuyet, string $maLoHang = '',
        string $tuNgay = '', string $denNgay = ''): array
    {
        if ($maNhanVienDuyet === '') return [];
        $sql = "SELECT lh.maLoHang, hh.tenHangHoa, lh.trangThaiQC,
                    COALESCE(ptn.ngayTiepNhan, lh.ngayTao) AS thoiGianTiepNhan,
                    bb.ngayXacNhan,
                    CASE
                        WHEN lh.trangThaiQC NOT IN ('Đã đạt chuẩn', 'Đạt') THEN 'QC không đạt'
                        WHEN EXISTS (SELECT 1 FROM ChiTietPhieuNhapKho ct JOIN PhieuNhapKho pn ON pn.maPhieuNhapKho = ct.maPhieuNhapKho
                            WHERE ct.maLoHang = lh.maLoHang AND pn.trangThai = 'Đã nhập kho') THEN 'Đã nhập kho'
                        WHEN COALESCE(lk.daPhanBo, 0) >= lh.soLuongBanDau * IF(hh.donViTinhChuan = 'kg', 1, hh.heSoQuyDoi) - 0.0005
                            THEN 'Chờ nhân viên xác nhận nhập kho'
                        WHEN COALESCE(lk.daPhanBo, 0) > 0 THEN 'Đã phân bổ một phần'
                        ELSE 'Chờ phân bổ vị trí'
                    END AS tinhTrangXuLy
                FROM LoHang lh
                JOIN HangHoa hh ON hh.maHangHoa = lh.maHangHoa
                JOIN PhieuTiepNhan ptn ON ptn.maPhieuTiepNhan = lh.maPhieuTiepNhan
                JOIN ViTriLuuTru vt ON vt.maViTri = ptn.maViTriTam
                JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc
                JOIN NhanVien nv ON nv.maNhanVien = ? AND nv.trangThai = 'Đang làm việc'
                LEFT JOIN (SELECT maLoHang, MAX(ngayXacNhan) AS ngayXacNhan FROM BienBanKiemDinhChatLuong
                    WHERE trangThai = 'Đã duyệt' GROUP BY maLoHang) bb ON bb.maLoHang = lh.maLoHang
                LEFT JOIN (SELECT maLoHang, SUM(soLuongPhanBo) AS daPhanBo FROM LuuKho WHERE maPhieuNhapKho IS NULL GROUP BY maLoHang) lk
                    ON lk.maLoHang = lh.maLoHang
                WHERE bb.ngayXacNhan IS NOT NULL
                    AND nv.vaiTro IN ('Quản trị viên', 'Quản lý kho')";
        $params = [$maNhanVienDuyet];
        if ($maLoHang !== '') { $sql .= ' AND lh.maLoHang = ?'; $params[] = $maLoHang; }
        if ($tuNgay !== '') { $sql .= ' AND COALESCE(ptn.ngayTiepNhan, lh.ngayTao) >= ?'; $params[] = $tuNgay . ' 00:00:00'; }
        if ($denNgay !== '') { $sql .= ' AND COALESCE(ptn.ngayTiepNhan, lh.ngayTao) < DATE_ADD(?, INTERVAL 1 DAY)'; $params[] = $denNgay; }
        return static::all($sql . ' ORDER BY bb.ngayXacNhan DESC, lh.maLoHang DESC LIMIT 100', $params);
    }

    public static function chiTietLoHangUC09(string $maLoHang, string $maNhanVienDuyet): ?array
    {
        if ($maLoHang === '' || $maNhanVienDuyet === '') return null;
        return static::one(static::cauTruyVanUC09() . ' AND lh.maLoHang = ? LIMIT 1', [$maNhanVienDuyet, $maLoHang]);
    }

    public static function conChoXacNhanUC09(string $maLoHang, string $maNhanVienDuyet): bool
    {
        return static::chiTietLoHangUC09($maLoHang, $maNhanVienDuyet) !== null;
    }

    public static function layDanhSachBienBanUC09(string $maLoHang, string $maNhanVienDuyet): array
    {
        if ($maLoHang === '' || $maNhanVienDuyet === '') return [];
        $dieuKienPhanQuyen = static::dieuKienPhanQuyenUC09();
        return static::all("
            SELECT bb.maBienBan, bb.maLoHang, bb.maNhanVienQC, nv.hoTen AS tenNhanVienQC,
                bb.ngayKiemDinh, bb.ketLuan, bb.lyDoKhongDat, bb.maNhanVienDuyet,
                bb.ngayXacNhan, bb.trangThai, bb.ghiChu,
                (SELECT COUNT(*) FROM KetQuaKiemTra kq WHERE kq.maBienBan = bb.maBienBan) AS soTieuChiDaKiemTra
            FROM BienBanKiemDinhChatLuong bb
            INNER JOIN NhanVien nv ON bb.maNhanVienQC = nv.maNhanVien
            INNER JOIN LoHang lh ON bb.maLoHang = lh.maLoHang
            INNER JOIN HangHoa hh ON lh.maHangHoa = hh.maHangHoa
            WHERE bb.maLoHang = ? AND bb.trangThai = 'Chờ duyệt'
                AND lh.trangThaiQC = 'Chờ kiểm tra'
                AND hh.loaiHangHoa IN ('Nguyên liệu', 'Thành phẩm', 'Bao bì', 'Bán thành phẩm', 'Phụ gia')
                AND $dieuKienPhanQuyen
            ORDER BY bb.ngayKiemDinh DESC, bb.maBienBan DESC
        ", [$maLoHang, $maNhanVienDuyet]);
    }

    public static function layBienBanUC09(string $maLoHang, string $maBienBan, string $maNhanVienDuyet): ?array
    {
        if ($maLoHang === '' || $maBienBan === '' || $maNhanVienDuyet === '') return null;
        $dieuKienPhanQuyen = static::dieuKienPhanQuyenUC09();
        return static::one("
            SELECT bb.maBienBan, bb.maLoHang, bb.maNhanVienQC, nv.hoTen AS tenNhanVienQC,
                bb.ngayKiemDinh, bb.ketLuan, bb.lyDoKhongDat, bb.maNhanVienDuyet,
                bb.ngayXacNhan, bb.trangThai, bb.ghiChu
            FROM BienBanKiemDinhChatLuong bb
            INNER JOIN NhanVien nv ON bb.maNhanVienQC = nv.maNhanVien
            INNER JOIN LoHang lh ON bb.maLoHang = lh.maLoHang
            INNER JOIN HangHoa hh ON lh.maHangHoa = hh.maHangHoa
            WHERE bb.maLoHang = ? AND bb.maBienBan = ? AND bb.trangThai = 'Chờ duyệt'
                AND lh.trangThaiQC = 'Chờ kiểm tra'
                AND hh.loaiHangHoa IN ('Nguyên liệu', 'Thành phẩm', 'Bao bì', 'Bán thành phẩm', 'Phụ gia')
                AND $dieuKienPhanQuyen
            LIMIT 1
        ", [$maLoHang, $maBienBan, $maNhanVienDuyet]);
    }

    public static function layKetQuaKiemTraUC09(string $maLoHang, string $maBienBan, string $maNhanVienDuyet): array
    {
        if ($maLoHang === '' || $maBienBan === '' || $maNhanVienDuyet === '') return [];
        $dieuKienPhanQuyen = static::dieuKienPhanQuyenUC09();
        return static::all("
            SELECT kq.maKetQuaKiemTra, kq.maBienBan, kq.maTieuChi,
                tc.tenTieuChi, tc.loaiHangHoa, tc.donViDo, tc.giaTriToiThieu,
                tc.giaTriToiDa, tc.phuongPhapKiemTra,
                kq.giaTriDoDuoc, kq.giaTriDinhTinh, kq.danhGia, kq.ghiChu
            FROM KetQuaKiemTra kq
            INNER JOIN TieuChiKiemTra tc ON kq.maTieuChi = tc.maTieuChi
            INNER JOIN BienBanKiemDinhChatLuong bb ON kq.maBienBan = bb.maBienBan
            INNER JOIN LoHang lh ON bb.maLoHang = lh.maLoHang
            INNER JOIN HangHoa hh ON lh.maHangHoa = hh.maHangHoa
            WHERE bb.maLoHang = ? AND bb.maBienBan = ? AND bb.trangThai = 'Chờ duyệt'
                AND lh.trangThaiQC = 'Chờ kiểm tra'
                AND hh.loaiHangHoa IN ('Nguyên liệu', 'Thành phẩm', 'Bao bì', 'Bán thành phẩm', 'Phụ gia')
                AND $dieuKienPhanQuyen
            ORDER BY tc.maTieuChi ASC, kq.maKetQuaKiemTra ASC
        ", [$maLoHang, $maBienBan, $maNhanVienDuyet]);
    }

    // =================================================
    // UC10 - LAP PHIEU NHAP KHO
    // =================================================

    // Kho dich lay tu phan cong nhan vien, khong lay tu du lieu POST.
    public static function layKhoPhuTrachUC10(string $maNhanVien): ?array
    {
        if ($maNhanVien === '') return null;
        return static::one("SELECT k.maKho, k.tenKho, k.loaiKho, k.trangThai
            FROM NhanVien nv INNER JOIN Kho k ON k.maKho = nv.maKho
            WHERE nv.maNhanVien = ? AND nv.vaiTro = 'Nhân viên kho'
                AND nv.trangThai = 'Đang làm việc'
                AND k.trangThai = 'Đang hoạt động'", [$maNhanVien]);
    }

    private static function cauTruyVanUC10(): string
    {
        return "SELECT lh.maLoHang, lh.maHangHoa, lh.maPhieuTiepNhan,
                hh.tenHangHoa AS tenLoHang, hh.loaiHangHoa,
                lh.soLuongBanDau AS soLuongTiepNhan,
                hh.donViTinhChuan AS donViTinh, hh.heSoQuyDoi,
                ptn.ngayTiepNhan AS thoiGianTiepNhan,
                lh.trangThaiVongDoi, lh.trangThaiQC,
                lh.soLuongBanDau * IF(hh.donViTinhChuan = 'kg', 1, hh.heSoQuyDoi) AS tongKg,
                (SELECT IFNULL(SUM(lk.soLuongPhanBo), 0) FROM LuuKho lk WHERE lk.maLoHang = lh.maLoHang AND lk.maPhieuNhapKho IS NULL) AS daPhanBoKg,
                IF((SELECT IFNULL(SUM(lk.soLuongPhanBo), 0) FROM LuuKho lk WHERE lk.maLoHang = lh.maLoHang AND lk.maPhieuNhapKho IS NULL) > 0, 'Đã phân bổ, chờ nhập kho', 'Chờ phân bổ vị trí') AS trangThaiLo,
                lh.trangThaiQC AS trangThaiChatLuong,
                ptn.maPhieuGiao, ptn.maXuong, ptn.ghiChu,
                k.maKho, k.tenKho, k.loaiKho
            FROM LoHang lh
            INNER JOIN HangHoa hh ON hh.maHangHoa = lh.maHangHoa
            INNER JOIN PhieuTiepNhan ptn ON ptn.maPhieuTiepNhan = lh.maPhieuTiepNhan
            INNER JOIN ViTriLuuTru vtn ON vtn.maViTri = ptn.maViTriTam
            INNER JOIN KhuVuc kvtn ON kvtn.maKhuVuc = vtn.maKhuVuc
            INNER JOIN NhanVien nv ON nv.maNhanVien = ?
            INNER JOIN Kho k ON k.maKho = kvtn.maKho
            WHERE nv.vaiTro = 'Nhân viên kho' AND nv.trangThai = 'Đang làm việc'
                AND k.trangThai = 'Đang hoạt động'
                AND hh.loaiHangHoa IN ('Nguyên liệu', 'Thành phẩm', 'Bao bì', 'Bán thành phẩm', 'Phụ gia')
                AND lh.trangThaiQC = 'Đã đạt chuẩn'
                AND lh.trangThaiVongDoi = 'Đã tạo'
                AND ptn.trangThai NOT IN ('Đã hủy', 'Đã từ chối tiếp nhận')
                AND EXISTS (SELECT 1 FROM BienBanKiemDinhChatLuong bb
                    WHERE bb.maLoHang = lh.maLoHang AND bb.trangThai = 'Đã duyệt'
                        AND bb.ketLuan = 'Đạt' AND bb.maNhanVienDuyet IS NOT NULL
                        AND bb.ngayXacNhan IS NOT NULL)
                AND NOT EXISTS (SELECT 1 FROM ChiTietPhieuNhapKho ct
                    INNER JOIN PhieuNhapKho pn ON pn.maPhieuNhapKho = ct.maPhieuNhapKho
                    WHERE ct.maLoHang = lh.maLoHang AND pn.trangThai <> 'Đã hủy')
                AND EXISTS (SELECT 1 FROM LuuKho lk WHERE lk.maLoHang = lh.maLoHang AND lk.maPhieuNhapKho IS NULL)
                AND ABS((SELECT IFNULL(SUM(lk.soLuongPhanBo), 0) FROM LuuKho lk
                    WHERE lk.maLoHang = lh.maLoHang AND lk.maPhieuNhapKho IS NULL)
                    - lh.soLuongBanDau * IF(hh.donViTinhChuan = 'kg', 1, hh.heSoQuyDoi)) <= 0.0005";
    }

    private static function boLocUC10(string $maNhanVien, string $maLoHang,
        string $tuNgay, string $denNgay): array
    {
        $sql = static::cauTruyVanUC10();
        $params = [$maNhanVien];
        if ($maLoHang !== '') {
            $sql .= ' AND lh.maLoHang = ?';
            $params[] = $maLoHang;
        }
        if ($tuNgay !== '') {
            $sql .= ' AND ptn.ngayTiepNhan >= ?';
            $params[] = $tuNgay . ' 00:00:00';
        }
        if ($denNgay !== '') {
            $sql .= ' AND ptn.ngayTiepNhan < DATE_ADD(?, INTERVAL 1 DAY)';
            $params[] = $denNgay;
        }
        return [$sql, $params];
    }

    public static function traCuuLoHangChoNhapKhoUC10(string $maNhanVien,
        string $maLoHang = '', string $tuNgay = '', string $denNgay = '',
        int $trang = 1, ?int $soLuongMoiTrang = null): array
    {
        if ($maNhanVien === '') return [];
        [$sql, $params] = static::boLocUC10($maNhanVien, $maLoHang, $tuNgay, $denNgay);
        $sql .= ' ORDER BY thoiGianTiepNhan DESC, lh.maLoHang DESC';
        if ($soLuongMoiTrang !== null) {
            $trang = max(1, $trang);
            $soLuongMoiTrang = max(1, min(100, $soLuongMoiTrang));
            $offset = ($trang - 1) * $soLuongMoiTrang;
            $sql .= " LIMIT $soLuongMoiTrang OFFSET $offset";
        }
        return static::all($sql, $params);
    }

    public static function demLoHangChoNhapKhoUC10(string $maNhanVien,
        string $maLoHang = '', string $tuNgay = '', string $denNgay = ''): int
    {
        if ($maNhanVien === '') return 0;
        [$sql, $params] = static::boLocUC10($maNhanVien, $maLoHang, $tuNgay, $denNgay);
        $row = static::one("SELECT COUNT(*) AS tongSo FROM ($sql) AS danhSach", $params);
        return (int)($row['tongSo'] ?? 0);
    }

    public static function chiTietLoHangUC10(string $maLoHang, string $maNhanVien): ?array
    {
        if ($maLoHang === '' || $maNhanVien === '') return null;
        return static::one(static::cauTruyVanUC10() . ' AND lh.maLoHang = ? LIMIT 1',
            [$maNhanVien, $maLoHang]);
    }

    public static function conChoNhapKhoUC10(string $maLoHang, string $maNhanVien): bool
    {
        return static::chiTietLoHangUC10($maLoHang, $maNhanVien) !== null;
    }

    // Tra cuu chung tu goc va cac ung vien yeu cau nhap; khong tu chon neu trung.
    public static function layChungTuLienQuanUC10(string $maLoHang, string $maNhanVien): ?array
    {
        $loHang = static::chiTietLoHangUC10($maLoHang, $maNhanVien);
        if ($loHang === null) return null;
        $bienBan = static::all("SELECT maBienBan, maNhanVienDuyet, ngayXacNhan, ketLuan
            FROM BienBanKiemDinhChatLuong
            WHERE maLoHang = ? AND trangThai = 'Đã duyệt' AND ketLuan = 'Đạt'
                AND maNhanVienDuyet IS NOT NULL AND ngayXacNhan IS NOT NULL
            ORDER BY ngayXacNhan DESC, maBienBan DESC", [$maLoHang]);
        $yeuCau = static::all("SELECT yc.maYeuCauNhap, yc.nguonNhap, yc.ngayYeuCau,
                yc.trangThai, ct.soLuongYeuCau, ct.donViTinh
            FROM PhieuYeuCauNhapKho yc
            INNER JOIN ChiTietYeuCauNhapKho ct ON ct.maYeuCauNhap = yc.maYeuCauNhap
            INNER JOIN PhieuTiepNhan ptn ON ptn.maPhieuTiepNhan = ?
            WHERE ct.maHangHoa = ? AND yc.trangThai IN ('Chờ xử lý', 'Đang nhập kho')
                AND ((yc.nguonNhap = 'Nhà cung cấp' AND ptn.maPhieuGiao IS NOT NULL
                    AND yc.maPhieuGiao = ptn.maPhieuGiao)
                OR (yc.nguonNhap = 'Xưởng sản xuất' AND ptn.maXuong IS NOT NULL
                    AND yc.maXuong = ptn.maXuong))
            ORDER BY yc.ngayYeuCau DESC, yc.maYeuCauNhap DESC",
            [$loHang['maPhieuTiepNhan'], $loHang['maHangHoa']]);
        return [
            'maPhieuTiepNhan' => $loHang['maPhieuTiepNhan'],
            'maPhieuGiao' => $loHang['maPhieuGiao'],
            'maXuong' => $loHang['maXuong'],
            'danhSachBienBanDat' => $bienBan,
            'danhSachYeuCauNhap' => $yeuCau
        ];
    }


    // ============================================================================================================

/**
 * Bảng LoHang (+ TonKho, ViTriLuuTru, PhieuTiepNhan...) cho UC05 — Tra cứu thông tin lô hàng.
 *
 * Trạng thái hiển thị theo tài liệu UC: Còn hạn | Hết hạn | Đã xuất hết | Ngừng sử dụng, suy ra từ
 * trangThaiVongDoi và ngayHetHan (xem TRANG_THAI_SQL).
 */

    public const TRANG_THAI = ['Còn hạn', 'Hết hạn', 'Đã xuất hết', 'Ngừng sử dụng'];

    private const TRANG_THAI_SQL = "CASE
        WHEN l.trangThaiVongDoi IN ('Đã thanh lý', 'Đã tiêu hủy') THEN 'Ngừng sử dụng'
        WHEN l.trangThaiVongDoi = 'Đã xuất hết' THEN 'Đã xuất hết'
        WHEN l.ngayHetHan < CURDATE() THEN 'Hết hạn'
        ELSE 'Còn hạn' END";

    /**
     * Điều kiện "lô thuộc kho ?" (cần alias l = LoHang, ptn = PhieuTiepNhan): lô có tồn tại một vị trí của kho,
     * hoặc đang ở vị trí tiếp nhận tạm của kho (chưa nhập kho). Cần 2 tham số mã kho.
     */
    private const SCOPE_COND = "(EXISTS (SELECT 1 FROM TonKho t6 JOIN ViTriLuuTru v6 ON v6.maViTri = t6.maViTri
                                  JOIN KhuVuc k6 ON k6.maKhuVuc = v6.maKhuVuc WHERE t6.maLoHang = l.maLoHang AND k6.maKho = ?)
             OR EXISTS (SELECT 1 FROM ViTriLuuTru v7 JOIN KhuVuc k7 ON k7.maKhuVuc = v7.maKhuVuc
                        WHERE v7.maViTri = ptn.maViTriTam AND k7.maKho = ?))";

    /**
     * Câu SELECT trong (mỗi lô một dòng) + tham số theo bộ lọc:
     *  q, locKho / khu / viTri (lô đang có tồn tại kho / khu vực / vị trí đó),
     *  kho (phạm vi dữ liệu, null = mọi kho), nhom (nhóm hàng theo nghiệp vụ kho, null = mọi nhóm).
     */
    private static function inner(array $f): array
    {
        $w = ['1 = 1'];
        $p = [];
        $tonCond = '1 = 1';   // chỉ cộng tồn tại các vị trí thuộc kho (nếu bị giới hạn)
        $pJoin = [];
        if (($f['kho'] ?? null) !== null) {
            $tonCond = 'tk.maViTri IN (SELECT v5.maViTri FROM ViTriLuuTru v5 JOIN KhuVuc k5 ON k5.maKhuVuc = v5.maKhuVuc WHERE k5.maKho = ?)';
            $pJoin[] = $f['kho'];
            $w[] = self::SCOPE_COND;
            array_push($p, $f['kho'], $f['kho']);
        }
        if (($f['q'] ?? '') !== '') {
            $like = '%' . HangHoa::escapeLike($f['q']) . '%';
            $w[] = '(l.maLoHang LIKE ? OR l.maHangHoa LIKE ? OR h.tenHangHoa LIKE ?)';
            array_push($p, $like, $like, $like);
        }
        if (isset($f['nhom']) && is_array($f['nhom'])) {
            if (!$f['nhom']) {
                $w[] = '1 = 0';
            } else {
                $w[] = 'h.loaiHangHoa IN (' . implode(', ', array_fill(0, count($f['nhom']), '?')) . ')';
                array_push($p, ...array_values($f['nhom']));
            }
        }
        $pos = [];
        foreach (['locKho' => 'k2.maKho', 'khu' => 'v2.maKhuVuc', 'viTri' => 't2.maViTri'] as $key => $col) {
            if (($f[$key] ?? '') !== '') {
                $pos[] = "$col = ?";
                $p[] = $f[$key];
            }
        }
        if ($pos) {
            $w[] = 'EXISTS (SELECT 1 FROM TonKho t2 JOIN ViTriLuuTru v2 ON v2.maViTri = t2.maViTri JOIN KhuVuc k2 ON k2.maKhuVuc = v2.maKhuVuc
                            WHERE t2.maLoHang = l.maLoHang AND t2.soLuongTon > 0 AND ' . implode(' AND ', $pos) . ')';
        }
        $sql = "SELECT l.maLoHang, l.maHangHoa, h.tenHangHoa, l.ngayHetHan, l.trangThaiQC, l.trangThaiVongDoi,
                       COALESCE((SELECT MIN(b.thoiGianPhatSinh) FROM LichSuBienDongTonKho b
                                 WHERE b.maLoHang = l.maLoHang AND b.loaiGiaoDich = 'Nhập kho'), ptn.ngayTiepNhan, l.ngayTao) AS ngayNhap,
                       COALESCE(SUM(tk.soLuongTon), 0) AS soLuongTon,
                       GROUP_CONCAT(DISTINCT CASE WHEN tk.soLuongTon > 0 THEN k.tenKho END ORDER BY k.maKho SEPARATOR '|') AS tenKho,
                       GROUP_CONCAT(DISTINCT CASE WHEN tk.soLuongTon > 0 THEN kv.tenKhuVuc END ORDER BY kv.maKhuVuc SEPARATOR '|') AS tenKhuVuc,
                       GROUP_CONCAT(CASE WHEN tk.soLuongTon > 0 THEN CONCAT(vt.tenViTri, '~', tk.soLuongTon) END ORDER BY tk.maViTri SEPARATOR '|') AS tenViTri,
                       " . self::TRANG_THAI_SQL . " AS trangThaiHienThi
                FROM LoHang l
                JOIN HangHoa h ON h.maHangHoa = l.maHangHoa
                LEFT JOIN PhieuTiepNhan ptn ON ptn.maPhieuTiepNhan = l.maPhieuTiepNhan
                LEFT JOIN TonKho tk ON tk.maLoHang = l.maLoHang AND $tonCond
                LEFT JOIN ViTriLuuTru vt ON vt.maViTri = tk.maViTri
                LEFT JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc
                LEFT JOIN Kho k ON k.maKho = kv.maKho
                WHERE " . implode(' AND ', $w) . "
                GROUP BY l.maLoHang, l.maHangHoa, h.tenHangHoa, l.ngayHetHan, l.trangThaiQC, l.trangThaiVongDoi, l.ngayTao, ptn.ngayTiepNhan";
        return [$sql, array_merge($pJoin, $p)];
    }

    private static function outerWhere(array $f, array $p): array
    {
        $w = '1 = 1';
        if (($f['trangThai'] ?? '') !== '') {
            $w .= ' AND x.trangThaiHienThi = ?';
            $p[] = $f['trangThai'];
        }
        return [$w, $p];
    }

    public static function count(array $f): int
    {
        [$inner, $p] = self::inner($f);
        [$w, $p] = self::outerWhere($f, $p);
        $r = static::one("SELECT COUNT(*) AS c FROM ($inner) x WHERE $w", $p);
        return (int)($r['c'] ?? 0);
    }

    public static function search(array $f, int $limit, int $offset): array
    {
        [$inner, $p] = self::inner($f);
        [$w, $p] = self::outerWhere($f, $p);
        $p[] = $limit;
        $p[] = $offset;
        return static::all("SELECT x.* FROM ($inner) x WHERE $w ORDER BY x.ngayNhap DESC, x.maLoHang DESC LIMIT ? OFFSET ?", $p);
    }

    /**
     * Kho / khu vực / vị trí lưu trữ đang/đã có tồn kho, dùng cho 3 ô chọn riêng trong form lọc.
     * $maKho: chỉ kho này; null = mọi kho.
     * @return array ['kho' => [maKho => tên], 'khu' => [maKhuVuc => tên], 'khuGroup' => [maKhuVuc => maKho],
     *                'viTri' => [maViTri => tên], 'viTriGroup' => [maViTri => maKhuVuc]]
     */
    public static function viTriOptions(?string $maKho = null): array
    {
        $scope = $maKho !== null ? ' AND k.maKho = ?' : '';
        $rows = static::all(
            "SELECT k.maKho, k.tenKho, kv.maKhuVuc, kv.tenKhuVuc, vt.maViTri, vt.tenViTri
             FROM ViTriLuuTru vt
             JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc
             JOIN Kho k ON k.maKho = kv.maKho
             WHERE EXISTS (SELECT 1 FROM TonKho t WHERE t.maViTri = vt.maViTri)$scope
             ORDER BY k.maKho, kv.maKhuVuc, vt.maViTri",
            $maKho !== null ? [$maKho] : []
        );
        $out = ['kho' => [], 'khu' => [], 'khuGroup' => [], 'viTri' => [], 'viTriGroup' => []];
        foreach ($rows as $r) {
            $out['kho'][$r['maKho']] = $r['tenKho'];
            $out['khu'][$r['maKhuVuc']] = $r['tenKhuVuc'];
            $out['khuGroup'][$r['maKhuVuc']] = $r['maKho'];
            $out['viTri'][$r['maViTri']] = $r['tenViTri'] . ' (' . $r['maViTri'] . ')';
            $out['viTriGroup'][$r['maViTri']] = $r['maKhuVuc'];
        }
        return $out;
    }

    /**
     * Chi tiết một lô hàng; null nếu không có (hoặc không thuộc kho $maKho). Gồm 'viTriChiTiet' = tồn tại từng vị trí
     * (chỉ các vị trí thuộc kho $maKho nếu bị giới hạn). $maKho null = mọi kho.
     */
    public static function detail(string $ma, ?string $maKho = null): ?array
    {
        $scope = $maKho !== null ? ' AND ' . self::SCOPE_COND : '';
        $row = static::one(
            "SELECT l.*, h.tenHangHoa, h.loaiHangHoa, h.donViTinhChuan, ptn.ngayTiepNhan, ptn.maPhieuGiao, ptn.maXuong,
                    ncc.tenNCC, xs.tenXuong,
                    COALESCE((SELECT MIN(b.thoiGianPhatSinh) FROM LichSuBienDongTonKho b
                              WHERE b.maLoHang = l.maLoHang AND b.loaiGiaoDich = 'Nhập kho'), ptn.ngayTiepNhan, l.ngayTao) AS ngayNhap,
                    " . self::TRANG_THAI_SQL . " AS trangThaiHienThi
             FROM LoHang l
             JOIN HangHoa h ON h.maHangHoa = l.maHangHoa
             LEFT JOIN PhieuTiepNhan ptn ON ptn.maPhieuTiepNhan = l.maPhieuTiepNhan
             LEFT JOIN PhieuGiaoNCC pg ON pg.maPhieuGiao = ptn.maPhieuGiao
             LEFT JOIN NhaCungCap ncc ON ncc.maNCC = pg.maNCC
             LEFT JOIN XuongSanXuat xs ON xs.maXuong = ptn.maXuong
             WHERE l.maLoHang = ?$scope",
            $maKho !== null ? [$ma, $maKho, $maKho] : [$ma]
        );
        if (!$row) {
            return null;
        }
        $posScope = $maKho !== null ? ' AND k.maKho = ?' : '';
        $row['viTriChiTiet'] = static::all(
            "SELECT tk.maViTri, vt.tenViTri, kv.tenKhuVuc, k.tenKho, tk.soLuongTon, tk.soLuongDaGiu, tk.soLuongCachLy
             FROM TonKho tk
             JOIN ViTriLuuTru vt ON vt.maViTri = tk.maViTri
             JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc
             JOIN Kho k ON k.maKho = kv.maKho
             WHERE tk.maLoHang = ?$posScope
             ORDER BY k.maKho, kv.maKhuVuc, vt.maViTri",
            $maKho !== null ? [$ma, $maKho] : [$ma]
        );
        return $row;
    }

    //============================================================================================================
/**
 * Bảng LoHang. Phục vụ UC16: xác định lô đã nhập kho và lượng thực tế còn phải phân bổ vị trí.
 * - Đã nhập kho: có dòng ChiTietPhieuNhapKho thuộc phiếu Đang xếp kệ / Đã nhập kho.
 * - Đã phân bổ: dòng chi tiết của phiếu Đã nhập kho + các lần gán trong LuuKho.
 */

    public static function find(string $maLoHang): ?array
    {
        return static::one("SELECT l.*, hh.tenHangHoa, hh.donViTinhChuan, hh.loaiHangHoa, phk.maKho, kh.tenKho
            FROM LoHang l JOIN HangHoa hh ON hh.maHangHoa = l.maHangHoa
            LEFT JOIN (SELECT c.maLoHang, MIN(p.maKho) AS maKho FROM ChiTietPhieuNhapKho c JOIN PhieuNhapKho p ON p.maPhieuNhapKho = c.maPhieuNhapKho WHERE p.trangThai IN ('Đang xếp kệ', 'Đã nhập kho') GROUP BY c.maLoHang) phk ON phk.maLoHang = l.maLoHang
            LEFT JOIN Kho kh ON kh.maKho = phk.maKho
            WHERE l.maLoHang = ?", [$maLoHang]);
    }

    public static function lockForUpdate(string $maLoHang): array
    {
        $r = static::one("SELECT * FROM LoHang WHERE maLoHang = ? FOR UPDATE", [$maLoHang]);
        if (!$r) {
            throw new \RuntimeException('Lô hàng không tồn tại.');
        }
        return $r;
    }

    /** @return array{nhap:float,daCt:float,daPhanBo:float,da:float,conLai:float} */
    public static function allocationState(string $maLoHang): array
    {
        $nhap = (float)(static::one("SELECT IFNULL(SUM(c.soLuongChuanKg), 0) AS s
            FROM ChiTietPhieuNhapKho c JOIN PhieuNhapKho p ON p.maPhieuNhapKho = c.maPhieuNhapKho
            WHERE c.maLoHang = ? AND p.trangThai IN ('Đang xếp kệ', 'Đã nhập kho')", [$maLoHang])['s'] ?? 0);
        $daCt = (float)(static::one("SELECT IFNULL(SUM(c.soLuongChuanKg), 0) AS s
            FROM ChiTietPhieuNhapKho c JOIN PhieuNhapKho p ON p.maPhieuNhapKho = c.maPhieuNhapKho
            WHERE c.maLoHang = ? AND p.trangThai = 'Đã nhập kho'", [$maLoHang])['s'] ?? 0);
        $daPb = (float)(static::one("SELECT IFNULL(SUM(soLuongPhanBo), 0) AS s FROM LuuKho WHERE maLoHang = ?", [$maLoHang])['s'] ?? 0);
        $da = $daCt + $daPb;
        return ['nhap' => $nhap, 'daCt' => $daCt, 'daPhanBo' => $daPb, 'da' => $da, 'conLai' => max(0, $nhap - $da)];
    }

    /** Mã phiếu nhập gắn với lô (ưu tiên phiếu đang xếp kệ). */
    public static function firstPhieuCode(string $maLoHang): ?string
    {
        $r = static::one("SELECT c.maPhieuNhapKho
            FROM ChiTietPhieuNhapKho c JOIN PhieuNhapKho p ON p.maPhieuNhapKho = c.maPhieuNhapKho
            WHERE c.maLoHang = ? AND p.trangThai IN ('Đang xếp kệ', 'Đã nhập kho')
            ORDER BY CASE WHEN p.trangThai = 'Đang xếp kệ' THEN 0 ELSE 1 END, p.maPhieuNhapKho DESC
            LIMIT 1", [$maLoHang]);
        return $r ? (string)$r['maPhieuNhapKho'] : null;
    }

    private static function candidateFrom(): string
    {
        return "FROM LoHang l
            JOIN HangHoa hh ON hh.maHangHoa = l.maHangHoa
            JOIN (SELECT c.maLoHang, SUM(c.soLuongChuanKg) AS nhapKg
                  FROM ChiTietPhieuNhapKho c JOIN PhieuNhapKho p ON p.maPhieuNhapKho = c.maPhieuNhapKho
                  WHERE p.trangThai IN ('Đang xếp kệ', 'Đã nhập kho')
                  GROUP BY c.maLoHang) nhap ON nhap.maLoHang = l.maLoHang
            LEFT JOIN (SELECT c.maLoHang, SUM(c.soLuongChuanKg) AS daCt
                  FROM ChiTietPhieuNhapKho c JOIN PhieuNhapKho p ON p.maPhieuNhapKho = c.maPhieuNhapKho
                  WHERE p.trangThai = 'Đã nhập kho'
                  GROUP BY c.maLoHang) ctdn ON ctdn.maLoHang = l.maLoHang
            LEFT JOIN (SELECT maLoHang, SUM(soLuongPhanBo) AS daPb FROM LuuKho GROUP BY maLoHang) lk
                  ON lk.maLoHang = l.maLoHang
            LEFT JOIN (SELECT c.maLoHang, MIN(p.maKho) AS maKho
                  FROM ChiTietPhieuNhapKho c JOIN PhieuNhapKho p ON p.maPhieuNhapKho = c.maPhieuNhapKho
                  WHERE p.trangThai IN ('Đang xếp kệ', 'Đã nhập kho')
                  GROUP BY c.maLoHang) phk ON phk.maLoHang = l.maLoHang
            LEFT JOIN Kho kh ON kh.maKho = phk.maKho";
    }

    /** @return array{0:string,1:array} */
    private static function candidateWhere(?string $scope, string $q): array
    {
        $where = "l.trangThaiQC IN ('Đã đạt chuẩn', 'Đạt')
            AND l.ngayHetHan >= CURDATE()
            AND l.trangThaiVongDoi IN ('Đã tạo', 'Mới tạo', 'Đang lưu kho', 'Sắp hết hạn')
            AND (nhap.nhapKg - IFNULL(ctdn.daCt, 0) - IFNULL(lk.daPb, 0)) > 0.000001";
        $params = [];
        if ($scope !== null && $scope !== '') {
            $where .= " AND EXISTS (SELECT 1 FROM ChiTietPhieuNhapKho ck
                JOIN PhieuNhapKho pk ON pk.maPhieuNhapKho = ck.maPhieuNhapKho
                WHERE ck.maLoHang = l.maLoHang AND pk.maKho = ?
                  AND pk.trangThai IN ('Đang xếp kệ', 'Đã nhập kho'))";
            $params[] = $scope;
        }
        if ($q !== '') {
            $where .= " AND (l.maLoHang LIKE ? OR hh.tenHangHoa LIKE ?)";
            $like = '%' . $q . '%';
            $params[] = $like;
            $params[] = $like;
        }
        return [$where, $params];
    }

    /** Lô đã đạt QC, chưa có phiếu nhập kho (không hủy) => phải phân bổ vị trí TRƯỚC khi nhập kho chính thức. */
    public static function isAwaitingAllocation(array $lot): bool
    {
        if ((string)$lot['trangThaiVongDoi'] !== 'Đã tạo') {
            return false;
        }
        return !static::one("SELECT 1 AS x FROM ChiTietPhieuNhapKho ct JOIN PhieuNhapKho pn ON pn.maPhieuNhapKho = ct.maPhieuNhapKho
            WHERE ct.maLoHang = ? AND pn.trangThai <> 'Đã hủy' LIMIT 1", [(string)$lot['maLoHang']]);
    }

    /** Tổng số lượng của lô quy đổi kg (số lượng tiếp nhận × hệ số quy đổi). */
    public static function totalKg(array $lot, array $hh): float
    {
        $heSo = (string)$hh['donViTinhChuan'] === 'kg' ? 1.0 : (float)$hh['heSoQuyDoi'];
        return round((float)$lot['soLuongBanDau'] * $heSo, 6);
    }

    /** Số kg đã phân bổ CHỜ NHẬP của lô (LuuKho chưa gắn phiếu nhập). */
    public static function pendingKg(string $maLoHang): float
    {
        return (float)(static::one('SELECT IFNULL(SUM(soLuongPhanBo), 0) AS s FROM LuuKho WHERE maLoHang = ? AND maPhieuNhapKho IS NULL', [$maLoHang])['s'] ?? 0);
    }

    /** Các dòng phân bổ chờ nhập của lô (kèm tên vị trí/khu vực). */
    public static function pendingAllocations(string $maLoHang): array
    {
        return static::all('SELECT lk.maLuuKho, lk.maViTri, lk.soLuongPhanBo, lk.thoiDiemPhanBo, v.tenViTri, k.tenKhuVuc
            FROM LuuKho lk JOIN ViTriLuuTru v ON v.maViTri = lk.maViTri JOIN KhuVuc k ON k.maKhuVuc = v.maKhuVuc
            WHERE lk.maLoHang = ? AND lk.maPhieuNhapKho IS NULL ORDER BY lk.maLuuKho', [$maLoHang]);
    }

    /** Lô chờ phân bổ của một kho (QC đạt, chưa nhập kho, còn phần chưa phân bổ). $scope null = mọi kho. */
    public static function pendingLots(?string $scope, string $q = ''): array
    {
        $sql = "SELECT lh.maLoHang, lh.maHangHoa, lh.ngaySanXuat, lh.ngayHetHan, lh.soLuongBanDau, lh.trangThaiQC, lh.trangThaiVongDoi,
                hh.tenHangHoa, hh.donViTinhChuan, hh.heSoQuyDoi, hh.loaiHangHoa, k.maKho, k.tenKho,
                ptn.maViTriTam, vt.tenViTri AS tenViTriNguon, kv.tenKhuVuc AS tenKhuVucNguon,
                lh.soLuongBanDau * IF(hh.donViTinhChuan = 'kg', 1, hh.heSoQuyDoi) AS daNhap,
                0 AS daCt, IFNULL(lk.daPb, 0) AS daPhanBo,
                lh.soLuongBanDau * IF(hh.donViTinhChuan = 'kg', 1, hh.heSoQuyDoi) - IFNULL(lk.daPb, 0) AS conLai
            FROM LoHang lh
            JOIN HangHoa hh ON hh.maHangHoa = lh.maHangHoa
            JOIN PhieuTiepNhan ptn ON ptn.maPhieuTiepNhan = lh.maPhieuTiepNhan
            JOIN ViTriLuuTru vt ON vt.maViTri = ptn.maViTriTam
            JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc
            JOIN Kho k ON k.maKho = kv.maKho AND k.trangThai = 'Đang hoạt động'
            LEFT JOIN (SELECT maLoHang, SUM(soLuongPhanBo) AS daPb FROM LuuKho WHERE maPhieuNhapKho IS NULL GROUP BY maLoHang) lk ON lk.maLoHang = lh.maLoHang
            WHERE lh.trangThaiQC IN ('Đã đạt chuẩn', 'Đạt') AND lh.trangThaiVongDoi = 'Đã tạo' AND lh.ngayHetHan >= CURDATE()
              AND ptn.trangThai NOT IN ('Đã hủy', 'Đã từ chối tiếp nhận')
              AND NOT EXISTS (SELECT 1 FROM ChiTietPhieuNhapKho ct JOIN PhieuNhapKho pn ON pn.maPhieuNhapKho = ct.maPhieuNhapKho
                              WHERE ct.maLoHang = lh.maLoHang AND pn.trangThai <> 'Đã hủy')
              AND lh.soLuongBanDau * IF(hh.donViTinhChuan = 'kg', 1, hh.heSoQuyDoi) - IFNULL(lk.daPb, 0) > 0.000001";
        $p = [];
        if ($scope !== null && $scope !== '') {
            $sql .= ' AND k.maKho = ?';
            $p[] = $scope;
        }
        if ($q !== '') {
            $sql .= ' AND (lh.maLoHang LIKE ? OR hh.tenHangHoa LIKE ?)';
            $p[] = '%' . $q . '%';
            $p[] = '%' . $q . '%';
        }
        return static::all($sql . ' ORDER BY lh.ngayHetHan, lh.maLoHang LIMIT 300', $p);
    }

    /** @return array<int,array> Lô chờ phân bổ (chưa nhập kho) + lô đã nhập kho nhưng chưa phân bổ đủ vị trí (dữ liệu cũ). */
    public static function candidates(array $f, int $page, int $perPage, ?string $scope): array
    {
        $pending = self::pendingLots($scope, (string)($f['q'] ?? ''));
        foreach ($pending as &$pr) {
            $pr['viTriHienTai'] = 'Chờ nhập kho · đã phân bổ ' . rtrim(rtrim(number_format((float)$pr['daPhanBo'], 2, '.', ''), '0'), '.') . ' kg';
            $pr['choNhap'] = 1;
        }
        unset($pr);
        [$legacyRows] = self::legacyCandidates($f, 1, 300, $scope);
        $all = array_merge($pending, $legacyRows);
        return [array_slice($all, max(0, ($page - 1) * $perPage), $perPage), count($all)];
    }

    /** @return array<int,array> Lô đã nhập kho nhưng chưa phân bổ đủ vị trí (luồng cũ: tồn đang ở khu tiếp nhận tạm). */
    private static function legacyCandidates(array $f, int $page, int $perPage, ?string $scope): array
    {
        [$where, $params] = self::candidateWhere($scope, (string)($f['q'] ?? ''));
        $total = (int)(static::one("SELECT COUNT(*) AS c " . self::candidateFrom() . " WHERE $where", $params)['c'] ?? 0);
        $sql = "SELECT l.maLoHang, l.maHangHoa, l.ngaySanXuat, l.ngayHetHan, l.soLuongBanDau,
                       l.trangThaiQC, l.trangThaiVongDoi, hh.tenHangHoa, hh.donViTinhChuan, phk.maKho, kh.tenKho,
                       nhap.nhapKg AS daNhap, IFNULL(ctdn.daCt, 0) AS daCt, IFNULL(lk.daPb, 0) AS daPhanBo,
                       (nhap.nhapKg - IFNULL(ctdn.daCt, 0) - IFNULL(lk.daPb, 0)) AS conLai

                   " . self::candidateFrom() . " WHERE $where
            ORDER BY l.ngayHetHan, l.maLoHang
            LIMIT ? OFFSET ?";
        $p2 = $params;
        $p2[] = $perPage;
        $p2[] = max(0, ($page - 1) * $perPage);
$rows = static::all($sql, $p2);
        foreach ($rows as &$r) {
            $r['viTriHienTai'] = self::positionSummary((string)$r['maLoHang']);
        }
        unset($r);
        return [$rows, $total];
    }

    /** Toàn bộ lựa chọn cho form gán lô (tối đa 300). */
    public static function candidateOptions(?string $scope): array
    {
        return array_merge(self::pendingLots($scope, ''), self::legacyOptions($scope));
    }

    private static function legacyOptions(?string $scope): array
    {
        [$where, $params] = self::candidateWhere($scope, '');
        $sql = "SELECT l.maLoHang, l.maHangHoa, l.ngayHetHan, hh.tenHangHoa, hh.donViTinhChuan, phk.maKho, kh.tenKho,
                       nhap.nhapKg AS daNhap, IFNULL(ctdn.daCt, 0) + IFNULL(lk.daPb, 0) AS daPhanBo,
                       (nhap.nhapKg - IFNULL(ctdn.daCt, 0) - IFNULL(lk.daPb, 0)) AS conLai
                   " . self::candidateFrom() . " WHERE $where
            ORDER BY l.ngayHetHan, l.maLoHang LIMIT 300";
        return static::all($sql, $params);
    }

    private static function positionSummary(string $maLoHang): string
    {
        $r = static::one("SELECT GROUP_CONCAT(CONCAT(x.maViTri, ' (', FORMAT(x.qty, 2), ')') SEPARATOR ', ') AS s
            FROM (
                SELECT maViTri, SUM(soLuongTon) AS qty FROM TonKho WHERE maLoHang = ? AND soLuongTon > 0 GROUP BY maViTri
                UNION ALL
                SELECT maViTri, SUM(soLuongPhanBo) AS qty FROM LuuKho WHERE maLoHang = ? GROUP BY maViTri
            ) x", [$maLoHang, $maLoHang]);
        return (string)($r['s'] ?? '' );
    }

}

