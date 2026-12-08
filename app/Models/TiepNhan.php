<?php
namespace App\Models;

use Core\Model;

/**
 * UC06 — Tiếp nhận hàng vào kho. Làm việc với PhieuGiaoNCC / ChiTietPhieuGiaoNCC (nguồn nhà cung cấp),
 * PhieuYeuCauNhapKho / ChiTietYeuCauNhapKho (nguồn xưởng sản xuất), PhieuTiepNhan và LoHang.
 *
 * Sau khi tiếp nhận: tạo PhieuTiepNhan 'Chờ kiểm định', mỗi dòng hàng tạo một LoHang
 * (trangThaiQC 'Chờ kiểm tra', soLuongBanDau quy đổi ra kg), cập nhật số lượng đã nhận và tình trạng chứng từ.
 * Chưa ghi TonKho: tồn kho chỉ phát sinh ở bước nhập kho (UC10).
 */
class TiepNhan extends Model
{
    public const NCC = 'ncc';
    public const XUONG = 'xuong';

    /** Số lượng sai lệch nhỏ hơn mức này coi là bằng nhau (số thực). */
    private const EPS = 0.0005;

    /** Chỉ nhân viên Trung tâm phân phối được phát hành yêu cầu nhập từ xưởng. */
    public static function distributionRequestOptions(string $maNhanVien): array
    {
        $nv = static::one("SELECT nv.maKho FROM NhanVien nv JOIN Kho k ON k.maKho = nv.maKho
            WHERE nv.maNhanVien = ? AND nv.vaiTro = 'Nhân viên kho' AND nv.trangThai = 'Đang làm việc'
              AND k.tenKho = 'Trung tâm phân phối' AND k.trangThai = 'Đang hoạt động'", [$maNhanVien]);
        if (!$nv) throw new \RuntimeException('Chỉ nhân viên kho thuộc Trung tâm phân phối mới được tạo yêu cầu nhập.');
        return [
            'xuong' => static::all("SELECT maXuong, tenXuong FROM XuongSanXuat ORDER BY tenXuong"),
            'hang' => static::all("SELECT maHangHoa, tenHangHoa, donViTinhChuan FROM HangHoa WHERE trangThai = 'Đang kinh doanh' ORDER BY tenHangHoa"),
            'maKho' => (string)$nv['maKho'],
        ];
    }

    /** Tạo yêu cầu nhập từ xưởng do Trung tâm phân phối lập. */
    public static function createDistributionRequest(string $maNhanVien, string $maXuong, array $lines, string $lyDo): string
    {
        return static::transaction(function () use ($maNhanVien, $maXuong, $lines, $lyDo) {
            $options = self::distributionRequestOptions($maNhanVien);
            if (!static::one('SELECT maXuong FROM XuongSanXuat WHERE maXuong = ?', [$maXuong])) {
                throw new \RuntimeException('Xưởng sản xuất không hợp lệ.');
            }
            if (!$lines || count($lines) > 30 || mb_strlen($lyDo) > 200) throw new \RuntimeException('Thông tin yêu cầu không hợp lệ.');
            $normalized = [];
            foreach ($lines as $line) {
                if (!is_array($line)) continue;
                $maHang = trim((string)($line['maHangHoa'] ?? ''));
                $qtyRaw = str_replace(',', '.', trim((string)($line['soLuong'] ?? '')));
                $hh = static::one("SELECT maHangHoa, donViTinhChuan FROM HangHoa WHERE maHangHoa = ? AND trangThai = 'Đang kinh doanh'", [$maHang]);
                if (!$hh || !is_numeric($qtyRaw) || !is_finite((float)$qtyRaw) || (float)$qtyRaw <= 0) {
                    throw new \RuntimeException('Mỗi dòng cần chọn hàng hóa đang sử dụng và số lượng lớn hơn 0.');
                }
                if (isset($normalized[$maHang])) throw new \RuntimeException('Không chọn trùng một mặt hàng; hãy sửa số lượng trên dòng đó.');
                $unit = (string)$hh['donViTinhChuan'];
                $normalized[$maHang] = [(float)$qtyRaw, $unit];
            }
            if (!$normalized) throw new \RuntimeException('Vui lòng thêm ít nhất một mặt hàng.');
            $head = 'YCNK' . date('ymd');
            $last = static::one('SELECT maYeuCauNhap FROM PhieuYeuCauNhapKho WHERE maYeuCauNhap LIKE ? ORDER BY maYeuCauNhap DESC LIMIT 1 FOR UPDATE', [$head . '%']);
            $seq = $last ? (int)substr((string)$last['maYeuCauNhap'], strlen($head)) + 1 : 1;
            if ($seq > 9999) throw new \RuntimeException('Đã hết số yêu cầu trong ngày.');
            $id = $head . str_pad((string)$seq, 4, '0', STR_PAD_LEFT);
            static::exec("INSERT INTO PhieuYeuCauNhapKho (maYeuCauNhap, nguonNhap, maXuong, maKhoNhan, maNhanVienLap, ngayYeuCau, trangThai, lyDoNhap)
                VALUES (?, 'Xưởng sản xuất', ?, NULL, ?, NOW(), 'Chờ xử lý', ?)",
                [$id, $maXuong, $maNhanVien, $lyDo !== '' ? $lyDo : null]);
            foreach ($normalized as $maHang => [$qty, $unit]) {
                static::exec('INSERT INTO ChiTietYeuCauNhapKho (maYeuCauNhap, maHangHoa, soLuongYeuCau, donViTinh) VALUES (?, ?, ?, ?)', [$id, $maHang, $qty, $unit]);
            }
            return $id;
        });
    }

    /* ------------------------------ Danh sách & chứng từ ------------------------------ */

    /**
     * Chứng từ chờ tiếp nhận (phiếu giao NCC + yêu cầu nhập từ xưởng) còn dòng hàng cần tiếp nhận.
     * $scopeKho: null = mọi kho (Quản trị viên/BGĐ); 'K...' = chỉ chứng từ được chỉ định cho kho này.
     */
    public static function pending(string $q = '', ?string $scopeKho = null, string $loai = '', string $maKhoLoc = '', bool $warehouseStaffCanReceiveFactoryRequests = false): array
    {
        $p1 = [];
        $p2 = [];
        $cond1 = '';
        $cond2 = '';
        if ($q !== '') {
            $like = '%' . HangHoa::escapeLike($q) . '%';
            $cond1 = ' AND pg.maPhieuGiao LIKE ?';
            $cond2 = ' AND y.maYeuCauNhap LIKE ?';
            $p1[] = $like;
            $p2[] = $like;
        }
        if ($scopeKho !== null) {
            $cond1 .= ' AND pg.maKhoNhan = ?';
            $p1[] = $scopeKho;
            // Yêu cầu nhập từ xưởng được phân công theo kho nhận, không theo người tạo
            // hay kho mặc định của nhân viên đang đăng nhập.
            if (!$warehouseStaffCanReceiveFactoryRequests) {
                $cond2 .= ' AND y.maKhoNhan = ?';
                $p2[] = $scopeKho;
            }
        }
        if ($loai === self::NCC) $cond2 .= ' AND 1 = 0';
        elseif ($loai === self::XUONG) $cond1 .= ' AND 1 = 0';
        if ($maKhoLoc !== '') {
            $cond1 .= ' AND pg.maKhoNhan = ?';
            $cond2 .= ' AND y.maKhoNhan = ?';
            $p1[] = $maKhoLoc;
            $p2[] = $maKhoLoc;
        }
        $p = array_merge($p1, $p2);
        $rows = static::all(
            "SELECT pg.maPhieuGiao AS soChungTu, 'ncc' AS loai, ncc.tenNCC AS nguonGiao, pg.ngayGiao AS ngayGiao,
                    pg.trangThai AS trangThaiGoc, pg.maKhoNhan, k.tenKho AS tenKhoNhan,
                    (EXISTS (SELECT 1 FROM PhieuTiepNhan ptn JOIN LoHang lh ON lh.maPhieuTiepNhan = ptn.maPhieuTiepNhan WHERE ptn.maPhieuGiao = pg.maPhieuGiao)
                     AND NOT EXISTS (SELECT 1 FROM PhieuTiepNhan ptn JOIN LoHang lh ON lh.maPhieuTiepNhan = ptn.maPhieuTiepNhan
                        WHERE ptn.maPhieuGiao = pg.maPhieuGiao AND NOT EXISTS (SELECT 1 FROM BienBanKiemDinhChatLuong bb WHERE bb.maLoHang = lh.maLoHang))) AS daKiemTra,
                    EXISTS (SELECT 1 FROM PhieuTiepNhan ptn WHERE ptn.maPhieuGiao = pg.maPhieuGiao) AS coPhieuTiepNhan,
                    (pg.trangThai IN ('Chờ tiếp nhận', 'Đang tiếp nhận') AND EXISTS (
                        SELECT 1 FROM ChiTietPhieuGiaoNCC cr WHERE cr.maPhieuGiao = pg.maPhieuGiao
                          AND COALESCE(cr.soLuongThucNhan, 0) < cr.soLuongGiao - 0.0005
                    )) AS coTheTiepNhan
             FROM PhieuGiaoNCC pg
             JOIN NhaCungCap ncc ON ncc.maNCC = pg.maNCC
             LEFT JOIN Kho k ON k.maKho = pg.maKhoNhan
             WHERE (
                    (pg.trangThai IN ('Chờ tiếp nhận', 'Đang tiếp nhận') AND EXISTS (
                        SELECT 1 FROM ChiTietPhieuGiaoNCC c WHERE c.maPhieuGiao = pg.maPhieuGiao
                          AND COALESCE(c.soLuongThucNhan, 0) < c.soLuongGiao - 0.0005
                    ))
                    OR (pg.trangThai = 'Đã tiếp nhận' AND EXISTS (
                        SELECT 1 FROM PhieuTiepNhan ptn WHERE ptn.maPhieuGiao = pg.maPhieuGiao
                    ))
               )$cond1
             UNION ALL
             SELECT y.maYeuCauNhap, 'xuong', xs.tenXuong, DATE(y.ngayYeuCau), y.trangThai,
                    CASE WHEN y.trangThai = 'Chờ xử lý' THEN NULL ELSE y.maKhoNhan END,
                    CASE WHEN y.trangThai = 'Chờ xử lý' THEN NULL ELSE k2.tenKho END,
                    (EXISTS (SELECT 1 FROM PhieuTiepNhan ptn JOIN LoHang lh ON lh.maPhieuTiepNhan = ptn.maPhieuTiepNhan WHERE ptn.maXuong = y.maXuong)
                     AND NOT EXISTS (SELECT 1 FROM PhieuTiepNhan ptn JOIN LoHang lh ON lh.maPhieuTiepNhan = ptn.maPhieuTiepNhan
                        WHERE ptn.maXuong = y.maXuong AND NOT EXISTS (SELECT 1 FROM BienBanKiemDinhChatLuong bb WHERE bb.maLoHang = lh.maLoHang))) AS daKiemTra,
                    EXISTS (SELECT 1 FROM PhieuTiepNhan ptn WHERE ptn.maXuong = y.maXuong) AS coPhieuTiepNhan,
                    (y.trangThai = 'Chờ xử lý') AS coTheTiepNhan
             FROM PhieuYeuCauNhapKho y
             JOIN XuongSanXuat xs ON xs.maXuong = y.maXuong
             LEFT JOIN Kho k2 ON k2.maKho = y.maKhoNhan
             WHERE y.nguonNhap = 'Xưởng sản xuất' AND (
                    (y.trangThai = 'Chờ xử lý' AND EXISTS (
                        SELECT 1 FROM ChiTietYeuCauNhapKho c WHERE c.maYeuCauNhap = y.maYeuCauNhap
                    )) OR y.trangThai IN ('Đang nhập kho', 'Đã hoàn tất')
               )$cond2
             ORDER BY coTheTiepNhan DESC, ngayGiao DESC, soChungTu",
            $p
        );
        foreach ($rows as &$r) {
            $r['coTheTiepNhan'] = (bool)$r['coTheTiepNhan'];
            $r['tinhTrang'] = $r['coTheTiepNhan']
                ? self::tinhTrang($r['trangThaiGoc'])
                : match ($r['trangThaiGoc']) {
                    'Đang nhập kho' => !empty($r['daKiemTra']) ? 'Đã kiểm tra' : 'Chờ QC',
                    'Đã hoàn tất' => 'Đã nhập kho',
                    'Đã tiếp nhận' => !empty($r['daKiemTra']) ? 'Đã kiểm tra' : 'Chờ QC',
                    default => $r['trangThaiGoc'],
                };
        }
        unset($r);
        return $rows;
    }

    /** Tình trạng hiển thị ngắn gọn cho hàng đợi tiếp nhận. */
    public static function tinhTrang(string $trangThaiGoc): string
    {
        return $trangThaiGoc === 'Đang tiếp nhận' ? 'Đã nhận một phần' : 'Chờ xác nhận';
    }

    /** Chi tiết các phiếu tiếp nhận và lô đã tạo từ một chứng từ nguồn. */
    public static function receiptDetails(string $so, ?string $scopeKho, bool $warehouseStaffCanViewFactoryReceipts = false): array
    {
        if (!preg_match('/^(PG|YCNK)\d{10}$/', $so)) return [];
        $where = str_starts_with($so, 'PG') ? 'ptn.maPhieuGiao = ?' : 'y.maYeuCauNhap = ?';
        $params = [$so];
        $scope = '';
        if ($scopeKho !== null) {
            $scope = $warehouseStaffCanViewFactoryReceipts && str_starts_with($so, 'YCNK')
                ? " AND (k.maKho = ? OR y.nguonNhap = 'Xưởng sản xuất')"
                : ' AND k.maKho = ?';
            $params[] = $scopeKho;
        }
        return static::all("SELECT ptn.maPhieuTiepNhan, ptn.ngayTiepNhan, ptn.trangThai AS trangThaiPhieu,
                ptn.ghiChu AS ghiChuPhieu, nv.hoTen AS nguoiTiepNhan, ptn.maViTriTam,
                vt.tenViTri, kv.tenKhuVuc, k.maKho, k.tenKho,
                COALESCE(ncc.tenNCC, xs.tenXuong) AS nguonGiao, COALESCE(pg.maPhieuGiao, y.maYeuCauNhap) AS soChungTu,
                lh.maLoHang, lh.soLoNhaCungCap, lh.ngaySanXuat, lh.ngayHetHan, lh.soLuongBanDau,
                lh.trangThaiQC, hh.maHangHoa, hh.tenHangHoa, hh.donViTinhChuan
            FROM PhieuTiepNhan ptn
            JOIN LoHang lh ON lh.maPhieuTiepNhan = ptn.maPhieuTiepNhan
            JOIN HangHoa hh ON hh.maHangHoa = lh.maHangHoa
            JOIN NhanVien nv ON nv.maNhanVien = ptn.maNhanVienTiepNhan
            JOIN ViTriLuuTru vt ON vt.maViTri = ptn.maViTriTam
            JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc
            JOIN Kho k ON k.maKho = kv.maKho
            LEFT JOIN PhieuGiaoNCC pg ON pg.maPhieuGiao = ptn.maPhieuGiao
            LEFT JOIN NhaCungCap ncc ON ncc.maNCC = pg.maNCC
            LEFT JOIN XuongSanXuat xs ON xs.maXuong = ptn.maXuong
            LEFT JOIN PhieuYeuCauNhapKho y ON y.maXuong = ptn.maXuong AND y.nguonNhap = 'Xưởng sản xuất'
            WHERE $where$scope
            ORDER BY ptn.ngayTiepNhan DESC, lh.maLoHang", $params);
    }

    /**
     * Một chứng từ kèm các dòng hàng CÒN PHẢI TIẾP NHẬN ('dong'), hoặc null nếu không có.
     * Mỗi dòng: id, maHangHoa, tenHangHoa, trangThaiHang, hanChuan (ngày), soLoNCC, nsxNCC, hsdNCC,
     * soLuongGiao, daNhan, conLai, donViTinh, heSo (kg trên 1 đơn vị).
     * 'conHieuLuc' = chứng từ còn ở tình trạng được phép tiếp nhận.
     */
    public static function chungTu(string $so): ?array
    {
        if (preg_match('/^PG\d{10}$/', $so)) {
            $h = static::one(
                "SELECT pg.maPhieuGiao AS soChungTu, pg.ngayGiao, pg.trangThai AS trangThaiGoc, pg.ghiChu,
                        ncc.tenNCC AS nguonGiao, pg.nguoiGiao, pg.soBienSoXe, pg.soHoaDonNCC,
                        pg.maKhoNhan, k.tenKho AS tenKhoNhan
                 FROM PhieuGiaoNCC pg
                 JOIN NhaCungCap ncc ON ncc.maNCC = pg.maNCC
                 LEFT JOIN Kho k ON k.maKho = pg.maKhoNhan
                 WHERE pg.maPhieuGiao = ?",
                [$so]
            );
            if (!$h) {
                return null;
            }
            $h['loai'] = self::NCC;
            $h['conHieuLuc'] = in_array($h['trangThaiGoc'], ['Chờ tiếp nhận', 'Đang tiếp nhận'], true);
            $lines = static::all(
                "SELECT c.maChiTietPhieuGiao AS id, c.maHangHoa, h.tenHangHoa, h.trangThai AS trangThaiHang,
                        h.hanSuDungTieuChuanNgay AS hanChuan, c.soLoNCC, c.ngaySanXuatNCC AS nsxNCC, c.hanSuDungNCC AS hsdNCC,
                        c.soLuongGiao, COALESCE(c.soLuongThucNhan, 0) AS daNhan, c.donViTinh, c.heSoQuyDoiApDung AS heSo
                 FROM ChiTietPhieuGiaoNCC c JOIN HangHoa h ON h.maHangHoa = c.maHangHoa
                 WHERE c.maPhieuGiao = ?
                 ORDER BY c.maChiTietPhieuGiao",
                [$so]
            );
        } elseif (preg_match('/^YCNK\d{10}$/', $so)) {
            $h = static::one(
                "SELECT y.maYeuCauNhap AS soChungTu, DATE(y.ngayYeuCau) AS ngayGiao, y.trangThai AS trangThaiGoc, y.lyDoNhap AS ghiChu,
                        xs.tenXuong AS nguonGiao, y.maXuong,
                        CASE WHEN y.trangThai = 'Chờ xử lý' THEN NULL ELSE y.maKhoNhan END AS maKhoNhan,
                        CASE WHEN y.trangThai = 'Chờ xử lý' THEN NULL ELSE k.tenKho END AS tenKhoNhan
                 FROM PhieuYeuCauNhapKho y
                 JOIN XuongSanXuat xs ON xs.maXuong = y.maXuong
                 LEFT JOIN Kho k ON k.maKho = y.maKhoNhan
                 WHERE y.maYeuCauNhap = ? AND y.nguonNhap = 'Xưởng sản xuất'",
                [$so]
            );
            if (!$h) {
                return null;
            }
            $h['loai'] = self::XUONG;
            $h['conHieuLuc'] = $h['trangThaiGoc'] === 'Chờ xử lý';
            $lines = static::all(
                "SELECT c.maChiTietYeuCauNhap AS id, c.maHangHoa, h.tenHangHoa, h.trangThai AS trangThaiHang,
                        h.hanSuDungTieuChuanNgay AS hanChuan, NULL AS soLoNCC, NULL AS nsxNCC, NULL AS hsdNCC,
                        c.soLuongYeuCau AS soLuongGiao, 0 AS daNhan, c.donViTinh,
                        CASE WHEN c.donViTinh = 'kg' THEN 1 ELSE h.heSoQuyDoi END AS heSo
                 FROM ChiTietYeuCauNhapKho c JOIN HangHoa h ON h.maHangHoa = c.maHangHoa
                 WHERE c.maYeuCauNhap = ?
                 ORDER BY c.maChiTietYeuCauNhap",
                [$so]
            );
        } else {
            return null;
        }
        $h['tinhTrang'] = self::tinhTrang($h['trangThaiGoc']);
        $h['dong'] = [];
        foreach ($lines as $l) {
            $l['id'] = (int)$l['id'];
            $l['soLuongGiao'] = (float)$l['soLuongGiao'];
            $l['daNhan'] = (float)$l['daNhan'];
            $l['heSo'] = (float)$l['heSo'];
            $l['conLai'] = round($l['soLuongGiao'] - $l['daNhan'], 3);
            if ($l['conLai'] > self::EPS) {
                $h['dong'][$l['id']] = $l;
            }
        }
        return $h;
    }

    /**
     * Vị trí lưu trữ tạm hợp lệ: khu vực 'Tiếp nhận tạm' đang hoạt động, ô chưa khóa/bảo trì/lấp đầy.
     * $maKho: chỉ lấy vị trí của kho này (Quản lý/Nhân viên kho); null = mọi kho (quản trị viên).
     * Trả về [maViTri => nhãn].
     */
    public static function viTriTam(?string $maKho): array
    {
        $p = [];
        $cond = '';
        if ($maKho !== null) {   // '' (chưa gán kho) không khớp kho nào → không có vị trí
            $cond = ' AND k.maKho = ?';
            $p[] = $maKho;
        }
        $rows = static::all(
            "SELECT vt.maViTri, CONCAT(kv.tenKhuVuc, ' › ', vt.tenViTri) AS nhan
             FROM ViTriLuuTru vt
             JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc
             JOIN Kho k ON k.maKho = kv.maKho
             WHERE kv.loaiKhuVuc = 'Tiếp nhận tạm' AND kv.trangThai = 'Đang hoạt động' AND k.trangThai = 'Đang hoạt động'
               AND vt.trangThai NOT IN ('Đang bảo trì', 'Đã khóa', 'Đã lấp đầy')$cond
             ORDER BY k.maKho, kv.maKhuVuc, vt.maViTri",
            $p
        );
        return array_column($rows, 'nhan', 'maViTri');
    }

    /** Mã kho của nhân viên (null nếu không thuộc kho nào, VD quản trị viên). */
    public static function maKhoCua(string $maNhanVien): ?string
    {
        $r = static::one('SELECT maKho FROM NhanVien WHERE maNhanVien = ?', [$maNhanVien]);
        return $r['maKho'] ?? null;
    }

    /* ------------------------------ Xử lý dòng hàng ------------------------------ */

    /**
     * Ngày sản xuất và hạn sử dụng của lô: ưu tiên giá trị người dùng nhập, rồi giá trị trên chứng từ NCC,
     * rồi tính từ hạn sử dụng tiêu chuẩn của hàng hóa. Trả về [nsx, hsd] dạng Y-m-d.
     * @throws \RuntimeException nếu không xác định được hoặc hạn nhỏ hơn ngày sản xuất.
     */
    public static function resolveDates(array $line, ?string $nsxIn, ?string $hsdIn): array
    {
        $nsx = $nsxIn ?: ($line['nsxNCC'] ?: date('Y-m-d'));
        $hsd = $hsdIn ?: $line['hsdNCC'];
        if (!$hsd && $line['hanChuan'] !== null) {
            $hsd = date('Y-m-d', strtotime($nsx . ' +' . (int)$line['hanChuan'] . ' days'));
        }
        if (!$hsd) {
            throw new \RuntimeException('Chưa xác định được hạn sử dụng của "' . $line['tenHangHoa'] . '". Vui lòng nhập hạn sử dụng.');
        }
        if ($hsd < $nsx) {
            throw new \RuntimeException('Hạn sử dụng của "' . $line['tenHangHoa'] . '" phải lớn hơn hoặc bằng ngày sản xuất.');
        }
        return [$nsx, $hsd];
    }

    /** Mã mới dạng <prefix> + yymmdd + 4 số thứ tự (VD PTN2611230001), khóa dòng để tránh trùng. */
    private static function nextCode(string $table, string $col, string $prefix): string
    {
        $head = $prefix . date('ymd');
        $r = static::one("SELECT MAX($col) AS m FROM $table WHERE $col LIKE ? FOR UPDATE", [$head . '%']);
        $seq = !empty($r['m']) ? (int)substr((string)$r['m'], strlen($head)) + 1 : 1;
        if ($seq > 9999) {
            throw new \RuntimeException('Không thể tạo mã tự động. Vui lòng thử lại sau.');
        }
        return $head . str_pad((string)$seq, 4, '0', STR_PAD_LEFT);
    }

    /** Phiếu nhập kho cần một yêu cầu nguồn; với NCC, tạo liên kết nội bộ ngay lúc tiếp nhận. */
    private static function ensureYeuCauNcc(string $so, string $maKho, string $maNhanVien, array $ct, array $chon): void
    {
        $yc = static::one("SELECT maYeuCauNhap FROM PhieuYeuCauNhapKho
            WHERE nguonNhap = 'Nhà cung cấp' AND maPhieuGiao = ? AND maKhoNhan = ?
              AND trangThai IN ('Chờ xử lý','Đang nhập kho')
            ORDER BY (trangThai = 'Đang nhập kho') DESC, maYeuCauNhap DESC LIMIT 1 FOR UPDATE", [$so, $maKho]);
        if (!$yc) {
            $maYeuCau = self::nextCode('PhieuYeuCauNhapKho', 'maYeuCauNhap', 'YCNK');
            static::exec("INSERT INTO PhieuYeuCauNhapKho
                (maYeuCauNhap,nguonNhap,maPhieuGiao,maXuong,maKhoNhan,maNhanVienLap,ngayYeuCau,trangThai,lyDoNhap)
                VALUES (?,'Nhà cung cấp',?,NULL,?,?,NOW(),'Đang nhập kho',?)",
                [$maYeuCau, $so, $maKho, $maNhanVien, 'Tự động tạo từ phiếu tiếp nhận ' . $so]);
        } else {
            $maYeuCau = (string)$yc['maYeuCauNhap'];
            static::exec("UPDATE PhieuYeuCauNhapKho SET trangThai='Đang nhập kho'
                WHERE maYeuCauNhap=? AND trangThai='Chờ xử lý'", [$maYeuCau]);
        }
        foreach ($chon as $id => $in) {
            $line = $ct['dong'][$id];
            $exists = static::one('SELECT maChiTietYeuCauNhap FROM ChiTietYeuCauNhapKho WHERE maYeuCauNhap=? AND maHangHoa=? FOR UPDATE',
                [$maYeuCau, $line['maHangHoa']]);
            if (!$exists) {
                static::exec('INSERT INTO ChiTietYeuCauNhapKho (maYeuCauNhap,maHangHoa,soLuongYeuCau,donViTinh) VALUES (?,?,?,?)',
                    [$maYeuCau, $line['maHangHoa'], (float)$in['sl'], $line['donViTinh']]);
            }
        }
    }

    /**
     * D-22 — Chỉ định kho nhận cho chứng từ (mỗi chứng từ chỉ một kho nhận).
     * $scopeKho: null = Quản trị viên (mọi kho); 'K...' = Quản lý kho chỉ được chỉ định kho mình.
     */
    public static function designateKho(string $so, string $maKho, ?string $scopeKho = null): void
    {
        $kho = static::one("SELECT maKho, tenKho FROM Kho WHERE maKho = ? AND trangThai = 'Đang hoạt động'", [$maKho]);
        if (!$kho) {
            throw new \RuntimeException('Kho ' . $maKho . ' không tồn tại hoặc đã ngừng hoạt động.');
        }
        if ($scopeKho !== null && $scopeKho !== '' && $maKho !== $scopeKho) {
            throw new \RuntimeException('Bạn chỉ được chỉ định kho mình phụ trách.');
        }

        static::transaction(function () use ($so, $maKho, $kho) {
            if (strpos($so, 'PG') === 0) {
                $row = static::one('SELECT maKhoNhan FROM PhieuGiaoNCC WHERE maPhieuGiao = ? FOR UPDATE', [$so]);
                if (!$row) {
                    throw new \RuntimeException('Không tìm thấy phiếu giao hàng ' . $so . '.');
                }
                if (!empty($row['maKhoNhan']) && (string)$row['maKhoNhan'] !== $maKho) {
                    throw new \RuntimeException('Chứng từ đã được chỉ định cho kho ' . $row['maKhoNhan'] . '; không thể đổi sang kho khác.');
                }
                static::exec('UPDATE PhieuGiaoNCC SET maKhoNhan = ? WHERE maPhieuGiao = ?', [$maKho, $so]);
                return;
            }
            if (strpos($so, 'YCNK') === 0) {
                throw new \RuntimeException('Yêu cầu từ xưởng sẽ tự gắn kho theo nhân viên tiếp nhận; không cần chỉ định kho trước.');
            }
            throw new \RuntimeException('Chứng từ ' . $so . ' không hợp lệ để chỉ định kho nhận.');
        });
    }

    /**
     * Ghi nhận tiếp nhận trong một giao dịch: tạo phiếu tiếp nhận, các lô hàng, cập nhật số lượng đã nhận và tình trạng chứng từ.
     * Nếu có lỗi thì không thay đổi gì (rollback).
     *
     * @param array $chon  [id dòng => ['sl' => float, 'nsx' => ?string, 'hsd' => ?string]] — chỉ các dòng được tiếp nhận
     * @param ?string $maKho kho của người tiếp nhận: vị trí tạm bắt buộc thuộc kho này (null = không giới hạn)
     * @return array ['maPhieuTiepNhan' => string, 'lo' => [mã lô...], 'tongKg' => float]
     * @throws \RuntimeException lỗi nghiệp vụ (thông báo hiển thị được cho người dùng)
     */
    public static function receive(string $so, string $maViTri, string $maNhanVien, string $ghiChu, array $chon, ?string $maKho = null): array
    {
        return static::transaction(function () use ($so, $maViTri, $maNhanVien, $ghiChu, $chon, $maKho) {
            // Khóa chứng từ rồi đọc lại để bảo đảm chưa ai tiếp nhận trước đó
            if (strpos($so, 'PG') === 0) {
                static::one('SELECT maPhieuGiao FROM PhieuGiaoNCC WHERE maPhieuGiao = ? FOR UPDATE', [$so]);
            } else {
                static::one('SELECT maYeuCauNhap FROM PhieuYeuCauNhapKho WHERE maYeuCauNhap = ? FOR UPDATE', [$so]);
            }
            $ct = self::chungTu($so);
            if (!$ct || !$ct['conHieuLuc'] || !$ct['dong']) {
                throw new \RuntimeException('Không thể tiếp nhận hàng do không có chứng từ giao hàng hợp lệ');
            }
            // Yêu cầu xưởng chưa có kho nhận: kho được chốt theo nhân viên thực sự xác nhận phiếu.
            $nhanVien = static::one("SELECT maKho FROM NhanVien WHERE maNhanVien = ? AND vaiTro = 'Nhân viên kho' AND trangThai = 'Đang làm việc'" . ($maKho !== null ? ' FOR UPDATE' : ''), [$maNhanVien]);
            if (!$nhanVien || empty($nhanVien['maKho'])) {
                throw new \RuntimeException('Tài khoản chưa được gán kho làm việc nên không thể tiếp nhận.');
            }
            $maKhoNhan = (string)$nhanVien['maKho'];
            if ($ct['loai'] === self::NCC && (string)$ct['maKhoNhan'] !== $maKhoNhan) {
                throw new \RuntimeException('Phiếu giao nhà cung cấp không thuộc kho bạn phụ trách.');
            }
            if ($ct['loai'] === self::XUONG) {
                static::exec("UPDATE PhieuYeuCauNhapKho SET maKhoNhan = ? WHERE maYeuCauNhap = ? AND trangThai = 'Chờ xử lý'",
                    [$maKhoNhan, $so]);
                $ct['maKhoNhan'] = $maKhoNhan;
            }
            if ($maKho !== null && $maKho !== $maKhoNhan) {
                throw new \RuntimeException('Kho làm việc của nhân viên đã thay đổi. Vui lòng tải lại trang.');
            }
            if (!$chon) {
                throw new \RuntimeException('Vui lòng chọn ít nhất một dòng hàng để tiếp nhận.');
            }
            $kScope = ' AND kv.maKho = ?';
            if (!static::one(
                "SELECT vt.maViTri FROM ViTriLuuTru vt JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc
                 WHERE vt.maViTri = ? AND kv.loaiKhuVuc = 'Tiếp nhận tạm' AND kv.trangThai = 'Đang hoạt động'
                   AND vt.trangThai NOT IN ('Đang bảo trì', 'Đã khóa', 'Đã lấp đầy')$kScope",
                [$maViTri, $maKhoNhan]
            )) {
                throw new \RuntimeException('Vị trí lưu trữ tạm không hợp lệ, không còn sử dụng được hoặc không thuộc kho của bạn.');
            }

            // Kiểm tra từng dòng
            foreach ($chon as $id => $in) {
                $line = $ct['dong'][$id] ?? null;
                if (!$line) {
                    throw new \RuntimeException('Có dòng hàng không hợp lệ hoặc đã được tiếp nhận đủ. Vui lòng tải lại chứng từ.');
                }
                if ($line['trangThaiHang'] !== HangHoa::TT_DANG_DUNG) {
                    throw new \RuntimeException('Hàng hóa "' . $line['tenHangHoa'] . '" đã ngừng sử dụng, không thể tiếp nhận.');
                }
                if (!($in['sl'] > 0) || $in['sl'] > $line['conLai'] + self::EPS) {
                    throw new \RuntimeException('Số lượng thực nhận của "' . $line['tenHangHoa'] . '" phải lớn hơn 0 và không vượt quá ' . $line['conLai'] . ' ' . $line['donViTinh'] . ' còn phải nhận.');
                }
            }

            $ma = self::nextCode('PhieuTiepNhan', 'maPhieuTiepNhan', 'PTN');
            static::exec(
                'INSERT INTO PhieuTiepNhan (maPhieuTiepNhan, maPhieuGiao, maXuong, maViTriTam, maNhanVienTiepNhan, ngayTiepNhan, trangThai, ghiChu)
                 VALUES (?, ?, ?, ?, ?, NOW(), ?, ?)',
                [$ma, $ct['loai'] === self::NCC ? $so : null, $ct['loai'] === self::XUONG ? $ct['maXuong'] : null,
                 $maViTri, $maNhanVien, 'Chờ kiểm định', $ghiChu !== '' ? mb_substr($ghiChu, 0, 255) : null]
            );

            $lots = [];
            $tongKg = 0.0;
            foreach ($chon as $id => $in) {
                $line = $ct['dong'][$id];
                [$nsx, $hsd] = self::resolveDates($line, $in['nsx'] ?? null, $in['hsd'] ?? null);
                $kg = round($in['sl'] * $line['heSo'], 3);
                if (!($kg > 0)) {
                    throw new \RuntimeException('Số lượng quy đổi của "' . $line['tenHangHoa'] . '" không hợp lệ.');
                }
                $lo = self::nextCode('LoHang', 'maLoHang', 'LO');
                static::exec(
                    'INSERT INTO LoHang (maLoHang, maHangHoa, maPhieuTiepNhan, soLoNhaCungCap, ngaySanXuat, ngayHetHan, soLuongBanDau, trangThaiQC, trangThaiVongDoi)
                     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
                    [$lo, $line['maHangHoa'], $ma, $line['soLoNCC'], $nsx, $hsd, $kg, 'Chờ kiểm tra', 'Đã tạo']
                );
                if ($ct['loai'] === self::NCC) {
                    static::exec(
                        'UPDATE ChiTietPhieuGiaoNCC SET soLuongThucNhan = COALESCE(soLuongThucNhan, 0) + ? WHERE maChiTietPhieuGiao = ?',
                        [(float)$in['sl'], $id]
                    );
                }
                $lots[] = $lo;
                $tongKg += $kg;
            }

            // Cập nhật tình trạng chứng từ
            if ($ct['loai'] === self::NCC) {
                self::ensureYeuCauNcc($so, $maKhoNhan, $maNhanVien, $ct, $chon);
                $left = static::one(
                    'SELECT COUNT(*) AS c FROM ChiTietPhieuGiaoNCC WHERE maPhieuGiao = ? AND COALESCE(soLuongThucNhan, 0) < soLuongGiao - ?',
                    [$so, self::EPS]
                );
                static::exec(
                    'UPDATE PhieuGiaoNCC SET trangThai = ? WHERE maPhieuGiao = ?',
                    [((int)($left['c'] ?? 0)) === 0 ? 'Đã tiếp nhận' : 'Đang tiếp nhận', $so]
                );
            } else {
                // Phiếu yêu cầu nhập từ xưởng không lưu số lượng đã nhận từng dòng: tiếp nhận một lần rồi chuyển sang nhập kho
                static::exec("UPDATE PhieuYeuCauNhapKho SET trangThai = 'Đang nhập kho' WHERE maYeuCauNhap = ?", [$so]);
            }

            return ['maPhieuTiepNhan' => $ma, 'lo' => $lots, 'tongKg' => round($tongKg, 3)];
        });
    }
}
