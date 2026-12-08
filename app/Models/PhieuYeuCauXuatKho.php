<?php
namespace App\Models;

use Core\Model;

/**
 * Phiếu yêu cầu xuất kho (UC18–UC21).
 * Bảng: PhieuYeuCauXuatKho, ChiTietYeuCauXuatKho.
 *
 * Luồng trạng thái được dùng trong module:
 *   Chờ duyệt -> Đã duyệt | Đã từ chối -> Đã xuất kho.
 * Các trạng thái khác có trong schema được giữ lại để hiển thị dữ liệu cũ,
 * nhưng module hiện tại không tạo ra chúng.
 */
class PhieuYeuCauXuatKho extends Model
{
    public const STATUS_PENDING   = 'Chờ duyệt';
    public const STATUS_APPROVED  = 'Đã duyệt';
    public const STATUS_REJECTED  = 'Đã từ chối';
    public const STATUS_EXPORTED  = 'Đã xuất kho';

    public const TYPE_SALE        = 'Xuất bán';
    public const TYPE_PRODUCTION  = 'Xuất sản xuất';
    public const TYPE_RETURN      = 'Xuất trả NCC';
    public const TYPE_DESTROY     = 'Xuất hủy';

    /** Nhãn trạng thái theo đúng giá trị lưu trong CSDL. */
    public static function statusLabels(): array
    {
        return [
            self::STATUS_PENDING  => 'Chờ duyệt',
            self::STATUS_APPROVED => 'Đã duyệt',
            self::STATUS_REJECTED => 'Đã từ chối',
            'Đang giữ chỗ'        => 'Đang giữ chỗ',
            'Đang xuất'           => 'Đang xuất',
            self::STATUS_EXPORTED => 'Đã xuất kho',
            'Đã hủy'              => 'Đã hủy',
        ];
    }

    /** Nhãn loại yêu cầu theo đúng giá trị lưu trong CSDL. */
    public static function typeLabels(): array
    {
        return [
            self::TYPE_SALE       => 'Xuất bán',
            self::TYPE_PRODUCTION => 'Xuất sản xuất',
            self::TYPE_RETURN     => 'Xuất trả NCC',
            self::TYPE_DESTROY    => 'Xuất hủy',
        ];
    }

    /** Đơn vị tính được dùng trong chi tiết yêu cầu/phiếu xuất. */
    public static function unitLabels(): array
    {
        return ['kg' => 'kg', 'bao' => 'bao', 'thùng' => 'thùng'];
    }

    /**
     * Tìm kiếm có phân trang. Trả về [các dòng, tổng số].
     * $scopeKho: mã kho người dùng được phép truy cập (null = không giới hạn).
     */
    public static function search(array $f, int $page, int $perPage, ?string $scopeKho = null): array
    {
        $where  = ['1 = 1'];
        $params = [];

        if ($scopeKho !== null && $scopeKho !== '') {
            $where[] = 'y.maKho = ?';
            $params[] = $scopeKho;
        }

        $q = trim((string)($f['q'] ?? ''));
        if ($q !== '') {
            $like = '%' . $q . '%';
            $where[] = '(y.maYeuCauXuat LIKE ? OR y.lyDoXuat LIKE ? OR n.hoTen LIKE ? OR d.tenKhachHang LIKE ?)';
            array_push($params, $like, $like, $like, $like);
        }

        $status = trim((string)($f['trangThai'] ?? ''));
        if ($status !== '' && isset(self::statusLabels()[$status])) {
            $where[] = 'y.trangThai = ?';
            $params[] = $status;
        }

        $type = trim((string)($f['loaiYeuCauXuat'] ?? ''));
        if ($type !== '' && isset(self::typeLabels()[$type])) {
            $where[] = 'y.loaiYeuCauXuat = ?';
            $params[] = $type;
        }

        $from = trim((string)($f['tuNgay'] ?? ''));
        if ($from !== '' && preg_match('/^\d{4}-\d{2}-\d{2}$/', $from)) {
            $where[] = 'DATE(y.ngayYeuCau) >= ?';
            $params[] = $from;
        }

        $to = trim((string)($f['denNgay'] ?? ''));
        if ($to !== '' && preg_match('/^\d{4}-\d{2}-\d{2}$/', $to)) {
            $where[] = 'DATE(y.ngayYeuCau) <= ?';
            $params[] = $to;
        }

        $fromSql =
            ' FROM PhieuYeuCauXuatKho y
              JOIN NhanVien n ON n.maNhanVien = y.maNhanVienLap
              LEFT JOIN DonHang d ON d.maDonHang = y.maDonHang
              LEFT JOIN KeHoachSanXuat k ON k.maKeHoach = y.maKeHoach';

        $whereSql = implode(' AND ', $where);

        $totalRow = static::one('SELECT COUNT(*) AS c' . $fromSql . ' WHERE ' . $whereSql, $params);
        $total = (int)($totalRow['c'] ?? 0);

        $rows = static::all(
            'SELECT y.*, n.hoTen AS tenNhanVienLap,
                    d.tenKhachHang, d.ngayGiaoDuKien, d.trangThai AS trangThaiDonHang,
                    k.maKeHoach, k.maXuong, k.trangThai AS trangThaiKeHoach,
                    (SELECT COUNT(*) FROM ChiTietYeuCauXuatKho ct WHERE ct.maYeuCauXuat = y.maYeuCauXuat) AS soDong
             ' . $fromSql . '
             WHERE ' . $whereSql . '
             ORDER BY y.ngayYeuCau DESC, y.maYeuCauXuat DESC
             LIMIT ? OFFSET ?',
            array_merge($params, [$perPage, max(0, ($page - 1) * $perPage)])
        );

        return [$rows, $total];
    }

    /**
     * Header + thông tin đơn hàng/kế hoạch/nhân viên.
     * $scopeKho: chỉ trả về khi yêu cầu thuộc kho được phép (null = không giới hạn).
     */
    public static function find(string $id, ?string $scopeKho = null): ?array
    {
        $params = [$id];
        $scopeSql = '';
        if ($scopeKho !== null && $scopeKho !== '') {
            $scopeSql = ' AND y.maKho = ?';
            $params[] = $scopeKho;
        }

        return static::one(
            'SELECT y.*, n.hoTen AS tenNhanVienLap, n.maKho AS maKhoNhanVienLap,
                    n2.hoTen AS tenNhanVienDuyet,
                    d.tenKhachHang, d.soDienThoai, d.ngayGiaoDuKien,
                    d.trangThai AS trangThaiDonHang,
                    k.maKeHoach, k.maXuong, k.ngayBatDau, k.ngayKetThuc,
                    k.trangThai AS trangThaiKeHoach
             FROM PhieuYeuCauXuatKho y
             JOIN NhanVien n ON n.maNhanVien = y.maNhanVienLap
             LEFT JOIN NhanVien n2 ON n2.maNhanVien = y.maNhanVienDuyet
             LEFT JOIN DonHang d ON d.maDonHang = y.maDonHang
             LEFT JOIN KeHoachSanXuat k ON k.maKeHoach = y.maKeHoach
             WHERE y.maYeuCauXuat = ?' . $scopeSql,
            $params
        );
    }

    /** Khóa dòng yêu cầu để kiểm tra/cập nhật trong transaction. */
    public static function findForUpdate(string $id): ?array
    {
        return static::one('SELECT * FROM PhieuYeuCauXuatKho WHERE maYeuCauXuat = ? FOR UPDATE', [$id]);
    }

    /** Chi tiết yêu cầu kèm thông tin hàng hóa. */
    public static function details(string $id): array
    {
        return static::all(
            'SELECT ct.*, hh.tenHangHoa, hh.loaiHangHoa, hh.donViTinhChuan,
                    hh.heSoQuyDoi, hh.trangThai AS trangThaiHangHoa
             FROM ChiTietYeuCauXuatKho ct
             JOIN HangHoa hh ON hh.maHangHoa = ct.maHangHoa
             WHERE ct.maYeuCauXuat = ?
             ORDER BY ct.maChiTietYeuCauXuat',
            [$id]
        );
    }

    /** Hàng hóa được phép chọn khi lập yêu cầu xuất. */
    public static function productOptions(): array
    {
        $maKho = self::currentStaffKho();
        return static::all(
            "SELECT h.maHangHoa, h.tenHangHoa, h.loaiHangHoa, h.donViTinhChuan,
                    h.heSoQuyDoi,
                    COALESCE((
                        SELECT SUM(GREATEST(0, t.soLuongTon - t.soLuongDaGiu - t.soLuongCachLy))
                        FROM TonKho t
                        JOIN LoHang l ON l.maLoHang = t.maLoHang
                        JOIN ViTriLuuTru vt ON vt.maViTri = t.maViTri
                        JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc
                        WHERE l.maHangHoa = h.maHangHoa
                          AND kv.maKho = ?
                          AND (t.soLuongTon - t.soLuongCachLy) > 0.000001
                          AND l.ngayHetHan >= CURDATE()
                          AND l.trangThaiQC = 'Đã đạt chuẩn'
                          AND l.trangThaiVongDoi NOT IN ('Đang cách ly', 'Đã xuất hết', 'Đã thanh lý', 'Đã tiêu hủy')
                    ), 0) AS availableKg
             FROM HangHoa h
             WHERE h.trangThai = 'Đang kinh doanh'
             HAVING availableKg > 0.000001
             ORDER BY h.tenHangHoa, h.maHangHoa",
            [$maKho]
        );
    }

    /** Đơn hàng đang chờ hoặc đang xuất để chọn cho yêu cầu Xuất bán. */
    public static function orderOptions(): array
    {
        return static::all(
            'SELECT maDonHang, tenKhachHang, ngayDatHang, ngayGiaoDuKien, trangThai
             FROM DonHang
             WHERE trangThai IN (?, ?)
             ORDER BY ngayDatHang DESC, maDonHang DESC',
            ['Chờ xuất kho', 'Đang xuất kho']
        );
    }

    /** Kế hoạch sản xuất kèm xưởng để chọn cho yêu cầu Xuất sản xuất. */
    public static function planOptions(): array
    {
        return static::all(
            'SELECT k.maKeHoach, k.maXuong, k.ngayBatDau, k.ngayKetThuc,
                    k.trangThai, x.tenXuong, x.trangThai AS trangThaiXuong
             FROM KeHoachSanXuat k
             JOIN XuongSanXuat x ON x.maXuong = k.maXuong
             ORDER BY k.ngayBatDau DESC, k.maKeHoach DESC'
        );
    }

    /** Nhà cung cấp đang giao dịch để chọn cho yêu cầu Xuất trả NCC. */
    public static function supplierOptions(): array
    {
        return static::all(
            'SELECT maNCC, tenNCC
             FROM NhaCungCap
             WHERE trangThai = ?
             ORDER BY tenNCC, maNCC',
            ['Đang giao dịch']
        );
    }

    /**
     * Kiểm tra dữ liệu đầu vào của UC18/UC19.
     * Trả về ['error' => string, 'data' => array, 'lines' => array].
     */
    public static function validate(array $input): array
    {
        $type   = is_scalar($input['loaiYeuCauXuat'] ?? '') ? trim((string)$input['loaiYeuCauXuat']) : '';
        $order  = is_scalar($input['maDonHang'] ?? '') ? trim((string)$input['maDonHang']) : '';
        $deliveryDate = is_scalar($input['ngayGiaoDuKien'] ?? '') ? trim((string)$input['ngayGiaoDuKien']) : '';
        $plan   = is_scalar($input['maKeHoach'] ?? '') ? trim((string)$input['maKeHoach']) : '';
        $workshop = is_scalar($input['maXuong'] ?? '') ? trim((string)$input['maXuong']) : '';
        $supplierId = is_scalar($input['maNCC'] ?? '') ? trim((string)$input['maNCC']) : '';
        $reason = is_scalar($input['lyDoXuat'] ?? '') ? trim((string)$input['lyDoXuat']) : '';

        if (!isset(self::typeLabels()[$type])) {
            return ['error' => 'Vui lòng chọn loại yêu cầu xuất kho.', 'data' => [], 'lines' => []];
        }

        if ($type === self::TYPE_SALE) {
            $plan = '';
            if ($order === '') {
                return ['error' => 'Yêu cầu Xuất bán phải chọn đơn hàng.', 'data' => [], 'lines' => []];
            }
            $orderRow = static::one(
                'SELECT maDonHang, trangThai FROM DonHang WHERE maDonHang = ?',
                [$order]
            );
            if (!$orderRow) {
                return ['error' => 'Đơn hàng đã chọn không tồn tại.', 'data' => [], 'lines' => []];
            }
            if (!in_array((string)$orderRow['trangThai'], ['Chờ xuất kho', 'Đang xuất kho'], true)) {
                return ['error' => 'Đơn hàng đã chọn không phù hợp để lập yêu cầu xuất bán.', 'data' => [], 'lines' => []];
            }
            if ($deliveryDate === '') {
                return ['error' => 'Vui lòng chọn ngày giao dự kiến.', 'data' => [], 'lines' => []];
            }
            $dateParts = explode('-', $deliveryDate);
            if (count($dateParts) !== 3 || !checkdate((int)$dateParts[1], (int)$dateParts[2], (int)$dateParts[0])) {
                return ['error' => 'Ngày giao dự kiến không hợp lệ.', 'data' => [], 'lines' => []];
            }
            if ($deliveryDate <= date('Y-m-d')) {
                return ['error' => 'Ngày giao dự kiến phải lớn hơn ngày yêu cầu.', 'data' => [], 'lines' => []];
            }
        } elseif ($type === self::TYPE_PRODUCTION) {
            $order = '';
            if ($plan === '') {
                return ['error' => 'Yêu cầu Xuất sản xuất phải chọn kế hoạch sản xuất.', 'data' => [], 'lines' => []];
            }
            if (!static::one('SELECT maKeHoach FROM KeHoachSanXuat WHERE maKeHoach = ?', [$plan])) {
                return ['error' => 'Kế hoạch sản xuất đã chọn không tồn tại.', 'data' => [], 'lines' => []];
            }
            $planRow = static::one(
                'SELECT k.maKeHoach, k.maXuong, k.trangThai
                 FROM KeHoachSanXuat k
                 JOIN XuongSanXuat x ON x.maXuong = k.maXuong
                 WHERE k.maKeHoach = ?',
                [$plan]
            );
            if (!$planRow) {
                return ['error' => 'Không thể xác định xưởng cho kế hoạch sản xuất đã chọn.', 'data' => [], 'lines' => []];
            }
            if ($workshop === '') {
                return ['error' => 'Vui lòng chọn xưởng sản xuất.', 'data' => [], 'lines' => []];
            }
            if ($workshop !== (string)$planRow['maXuong']) {
                return ['error' => 'Xưởng đã chọn không thuộc kế hoạch sản xuất.', 'data' => [], 'lines' => []];
            }
        } elseif ($type === self::TYPE_RETURN) {
            $order = '';
            $plan  = '';
            $workshop = '';
            if ($reason === '') {
                return ['error' => 'Yêu cầu Xuất trả NCC phải có lý do xuất.', 'data' => [], 'lines' => []];
            }
            if ($supplierId === '') {
                return ['error' => 'Vui lòng chọn nhà cung cấp.', 'data' => [], 'lines' => []];
            }
            $supplier = static::one(
                'SELECT maNCC, tenNCC FROM NhaCungCap WHERE maNCC = ? AND trangThai = ?',
                [$supplierId, 'Đang giao dịch']
            );
            if (!$supplier) {
                return ['error' => 'Nhà cung cấp đã chọn không hợp lệ.', 'data' => [], 'lines' => []];
            }
            $reason = 'NCC[' . (string)$supplier['maNCC'] . '] ' . (string)$supplier['tenNCC'] . ' — ' . $reason;
        } else {
            $order = '';
            $plan  = '';
            $workshop = '';
            if ($reason === '') {
                return ['error' => 'Yêu cầu ' . $type . ' phải có lý do xuất.', 'data' => [], 'lines' => []];
            }
        }

        if (mb_strlen($reason) > 200) {
            return ['error' => 'Lý do xuất không được vượt quá 200 ký tự.', 'data' => [], 'lines' => []];
        }

        $lines = [];
        $seen  = [];
        $rawLines = $input['lines'] ?? [];
        if (!is_array($rawLines)) {
            $rawLines = [];
        }

        foreach ($rawLines as $row) {
            if (!is_array($row)) {
                continue;
            }
            $maHang = is_scalar($row['maHangHoa'] ?? '') ? trim((string)$row['maHangHoa']) : '';
            $qtyRaw = is_scalar($row['soLuong'] ?? '') ? trim((string)$row['soLuong']) : '';
            $unit   = is_scalar($row['donViTinh'] ?? '') ? trim((string)$row['donViTinh']) : 'kg';

            if ($maHang === '' && $qtyRaw === '') {
                continue;
            }
            if ($maHang === '' || $qtyRaw === '') {
                return ['error' => 'Mỗi dòng hàng hóa phải chọn hàng hóa và nhập số lượng.', 'data' => [], 'lines' => []];
            }
            if (!is_numeric($qtyRaw) || (float)$qtyRaw <= 0) {
                return ['error' => 'Số lượng yêu cầu phải là số lớn hơn 0.', 'data' => [], 'lines' => []];
            }
            $qty = round((float)$qtyRaw, 3);
            if ($qty <= 0) {
                return ['error' => 'Số lượng yêu cầu tối thiểu là 0,001.', 'data' => [], 'lines' => []];
            }
            if (!isset(self::unitLabels()[$unit])) {
                return ['error' => 'Đơn vị tính không hợp lệ.', 'data' => [], 'lines' => []];
            }

            $product = static::one(
                "SELECT h.maHangHoa, h.tenHangHoa, h.heSoQuyDoi, h.trangThai,
                        COALESCE((
                            SELECT SUM(t.soLuongTon - t.soLuongCachLy)
                            FROM TonKho t
                            JOIN LoHang l ON l.maLoHang = t.maLoHang
                            WHERE l.maHangHoa = h.maHangHoa
                              AND (t.soLuongTon - t.soLuongCachLy) > 0.000001
                              AND l.ngayHetHan >= CURDATE()
                              AND l.trangThaiQC = 'Đã đạt chuẩn'
                              AND l.trangThaiVongDoi NOT IN ('Đang cách ly', 'Đã xuất hết', 'Đã thanh lý', 'Đã tiêu hủy')
                        ), 0) AS availableKg
                 FROM HangHoa h WHERE h.maHangHoa = ?",
                [$maHang]
            );
            if (!$product) {
                return ['error' => 'Hàng hóa ' . $maHang . ' không tồn tại.', 'data' => [], 'lines' => []];
            }
            if ($product['trangThai'] !== 'Đang kinh doanh') {
                return ['error' => 'Hàng hóa ' . $product['tenHangHoa'] . ' đã ngừng sử dụng, không thể lập yêu cầu xuất.', 'data' => [], 'lines' => []];
            }
            $coefficient = (float)$product['heSoQuyDoi'];
            if ($coefficient <= 0) {
                return ['error' => 'Hệ số quy đổi của hàng hóa không hợp lệ.', 'data' => [], 'lines' => []];
            }
            $qtyKg = round($unit === 'kg' ? $qty : $qty * $coefficient, 6);
            $availableKg = round((float)(static::availableKgForKho($maHang) ?? $product['availableKg']), 6); // R-01: khả dụng theo kho của người lập
            if ($qtyKg > $availableKg + 0.000001) {
                $availableText = xuat_kho_number($availableKg);
                return ['error' => 'Số lượng xuất không được vượt quá số lượng tồn kho khả dụng (' . $availableText . ' kg).', 'data' => [], 'lines' => []];
            }
            if (isset($seen[$maHang])) {
                return ['error' => 'Mỗi hàng hóa chỉ được xuất hiện một lần trong yêu cầu.', 'data' => [], 'lines' => []];
            }
            $seen[$maHang] = true;

            $lines[] = [
                'maHangHoa'    => $maHang,
                'soLuongYeuCau' => $qty,
                'donViTinh'    => $unit,
            ];
        }

        if (!$lines) {
            return ['error' => 'Yêu cầu phải có ít nhất một dòng hàng hóa.', 'data' => [], 'lines' => []];
        }

        return [
            'error' => '',
            'data'  => [
                'loaiYeuCauXuat' => $type,
                'maDonHang'      => $order !== '' ? $order : null,
                'ngayGiaoDuKien' => $type === self::TYPE_SALE ? $deliveryDate : null,
                'maKeHoach'      => $plan !== '' ? $plan : null,
                'lyDoXuat'       => $reason !== '' ? $reason : null,
            ],
            'lines' => $lines,
        ];
    }

    /** R-01: kho đang làm việc của người lập yêu cầu (dùng để tính tồn khả dụng theo kho). */
    private static function currentStaffKho(): string { $sid = \Core\Auth::staffId(); if ($sid === '') { return ''; } $r = static::one('SELECT maKho FROM NhanVien WHERE maNhanVien = ?', [$sid]); return (string)($r['maKho'] ?? ''); }

    /** R-01: tồn khả dụng thật của hàng hóa trong kho của người lập = ton - daGiu - cachLy. */
    private static function availableKgForKho(string $maHangHoa): ?float { $kho = self::currentStaffKho(); if ($kho === '') { return null; } $r = static::one('SELECT COALESCE(SUM(GREATEST(0, t.soLuongTon - t.soLuongDaGiu - t.soLuongCachLy)), 0) AS kg FROM TonKho t JOIN LoHang l ON l.maLoHang = t.maLoHang JOIN ViTriLuuTru vt ON vt.maViTri = t.maViTri JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc WHERE l.maHangHoa = ? AND kv.maKho = ? AND (t.soLuongTon - t.soLuongDaGiu - t.soLuongCachLy) > 0.000001 AND l.ngayHetHan >= CURDATE() AND l.trangThaiQC = ? AND l.trangThaiVongDoi NOT IN (?, ?, ?, ?)', [$maHangHoa, $kho, 'Đã đạt chuẩn', 'Đang cách ly', 'Đã xuất hết', 'Đã thanh lý', 'Đã tiêu hủy']); return (float)($r['kg'] ?? 0); }

    /** Kiểm tra lại tồn kho trong transaction trước khi lưu yêu cầu. */
    private static function checkAvailableInTransaction(array $lines, string $maKho = ''): void
    {
        $requestedKg = [];
        foreach ($lines as $line) {
            $maHang = (string)$line['maHangHoa'];
            $qty = (float)$line['soLuongYeuCau'];
            $unit = (string)$line['donViTinh'];
            $product = static::one(
                'SELECT heSoQuyDoi FROM HangHoa WHERE maHangHoa = ?',
                [$maHang]
            );
            if (!$product) {
                throw new \RuntimeException('Hàng hóa không tồn tại.');
            }
            $coefficient = $unit === 'kg' ? 1.0 : (float)$product['heSoQuyDoi'];
            $requestedKg[$maHang] = ($requestedKg[$maHang] ?? 0) + $qty * $coefficient;
        }

        foreach ($requestedKg as $maHang => $qtyKg) {
            $rows = static::all(
                'SELECT t.maLoHang, t.maViTri, t.soLuongTon, t.soLuongDaGiu, t.soLuongCachLy
                 FROM TonKho t
                 JOIN LoHang l ON l.maLoHang = t.maLoHang
                 WHERE l.maHangHoa = ?
                   AND (t.soLuongTon - t.soLuongCachLy) > 0.000001
                   AND l.ngayHetHan >= CURDATE()
                   AND l.trangThaiQC = ?
                   AND l.trangThaiVongDoi NOT IN (?, ?, ?, ?)
                 FOR UPDATE',
                [$maHang, 'Đã đạt chuẩn', 'Đang cách ly', 'Đã xuất hết', 'Đã thanh lý', 'Đã tiêu hủy']
            );
            $availableKg = 0.0;
            foreach ($rows as $row) {
                if (!ViTriLuuTru::belongsToKho((string)$row['maViTri'], $maKho)) { continue; }
            $availableKg += max(0.0, (float)$row['soLuongTon'] - (float)$row['soLuongDaGiu'] - (float)$row['soLuongCachLy']);
            }
            if ($qtyKg > round($availableKg, 6) + 0.000001) {
                throw new \RuntimeException('Số lượng xuất không được vượt quá số lượng tồn kho khả dụng (' . xuat_kho_number($availableKg) . ' kg).');
            }
        }
    }

    /** Tạo yêu cầu + chi tiết trong một transaction. Trả về mã yêu cầu. */
    public static function create(array $data, array $lines, string $staffId): string
    {
        // D-20/C-5: yêu cầu phải thuộc kho đang làm việc của người lập.
        $kho = static::one(
            "SELECT nv.maKho FROM NhanVien nv JOIN Kho k ON k.maKho = nv.maKho
             WHERE nv.maNhanVien = ? AND nv.trangThai = 'Đang làm việc'
               AND k.trangThai = 'Đang hoạt động'",
            [$staffId]
        );
        $maKho = (string)($kho['maKho'] ?? '');
        if ($maKho === '') {
            throw new \RuntimeException('Tài khoản chưa được phân công kho đang hoạt động, không thể lập yêu cầu xuất kho.');
        }

        return static::transaction(function () use ($data, $lines, $staffId, $maKho) {
            self::checkAvailableInTransaction($lines, $maKho);
            $id = self::nextCode();

            static::exec(
                'INSERT INTO PhieuYeuCauXuatKho
                    (maYeuCauXuat, maKho, loaiYeuCauXuat, maDonHang, maKeHoach, maNhanVienLap,
                     trangThai, lyDoXuat)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
                [
                    $id,
                    $maKho,
                    $data['loaiYeuCauXuat'],
                    $data['maDonHang'],
                    $data['maKeHoach'],
                    $staffId,
                    self::STATUS_PENDING,
                    $data['lyDoXuat'],
                ]
            );
            if (!empty($data['maDonHang']) && !empty($data['ngayGiaoDuKien'])) {
                static::exec(
                    'UPDATE DonHang SET ngayGiaoDuKien = ? WHERE maDonHang = ?',
                    [$data['ngayGiaoDuKien'], $data['maDonHang']]
                );
            }
            self::insertDetails($id, $lines);

            return $id;
        });
    }

    /** Cập nhật yêu cầu đang chờ duyệt + thay thế chi tiết trong một transaction. */
    public static function update(string $id, array $data, array $lines): void
    {
        static::transaction(function () use ($id, $data, $lines) {
            $row = self::findForUpdate($id);
            self::checkAvailableInTransaction($lines, (string)($row['maKho'] ?? ''));
            if (!$row) {
                throw new \RuntimeException('Không tìm thấy yêu cầu xuất kho.');
            }
            if (empty($row['maKho'])) {
                throw new \RuntimeException('Yêu cầu chưa xác định kho, cần được xác nhận kho trước khi sửa.');
            }
            if ($row['trangThai'] !== self::STATUS_PENDING) {
                throw new \RuntimeException('Chỉ được sửa yêu cầu đang ở trạng thái Chờ duyệt.');
            }

            static::exec(
                'UPDATE PhieuYeuCauXuatKho
                 SET loaiYeuCauXuat = ?, maDonHang = ?, maKeHoach = ?, lyDoXuat = ?
                 WHERE maYeuCauXuat = ?',
                [
                    $data['loaiYeuCauXuat'],
                    $data['maDonHang'],
                    $data['maKeHoach'],
                    $data['lyDoXuat'],
                    $id,
                ]
            );
            if (!empty($data['maDonHang']) && !empty($data['ngayGiaoDuKien'])) {
                static::exec(
                    'UPDATE DonHang SET ngayGiaoDuKien = ? WHERE maDonHang = ?',
                    [$data['ngayGiaoDuKien'], $data['maDonHang']]
                );
            }

            static::exec('DELETE FROM ChiTietYeuCauXuatKho WHERE maYeuCauXuat = ?', [$id]);
            self::insertDetails($id, $lines);
        });
    }

    /**
     * Phê duyệt yêu cầu đang chờ duyệt.
     * $isDirector: người duyệt là Ban giám đốc (duyệt được mọi kho).
     * Yêu cầu do Quản lý kho lập chỉ Ban giám đốc được duyệt.
     */
    /** R-01b: Hủy yêu cầu xuất kho (Chờ duyệt / Đã duyệt) khi chưa phát sinh phiếu xuất. Giải phóng giữ chỗ FEFO. */
    public static function cancel(string $id, string $staffId, string $lyDo = '', ?string $scopeKho = null): void { static::transaction(function () use ($id, $staffId, $lyDo, $scopeKho) { $row = self::findForUpdate($id); if (!$row) { throw new \RuntimeException('Không tìm thấy yêu cầu xuất kho.'); } if ($scopeKho !== null && $scopeKho !== '' && (string)$row['maKho'] !== $scopeKho) { throw new \RuntimeException('Bạn chỉ được hủy yêu cầu thuộc kho mình phụ trách.'); } if (!in_array((string)$row['trangThai'], [self::STATUS_PENDING, self::STATUS_APPROVED], true)) { throw new \RuntimeException('Chỉ được hủy yêu cầu ở trạng thái Chờ duyệt hoặc Đã duyệt.'); } $slip = static::one('SELECT maPhieuXuat FROM PhieuXuatKho WHERE maYeuCauXuat = ? LIMIT 1', [$id]); if ($slip) { throw new \RuntimeException('Yêu cầu đã phát sinh phiếu xuất ' . $slip['maPhieuXuat'] . ' nên không thể hủy; hãy hủy phiếu xuất trước.'); } foreach (static::all('SELECT maDeXuat, maLoHang, maViTri, soLuongDeXuat FROM DeXuatLoHang WHERE maYeuCauXuat = ? AND trangThai = ?', [$id, 'Đã giữ chỗ']) as $g) { static::exec('UPDATE DeXuatLoHang SET trangThai = ? WHERE maDeXuat = ?', ['Đã hủy', $g['maDeXuat']]); static::exec('UPDATE TonKho SET soLuongDaGiu = GREATEST(0, soLuongDaGiu - ?), ngayCapNhatCuoi = NOW() WHERE maLoHang = ? AND maViTri = ?', [(float)$g['soLuongDeXuat'], $g['maLoHang'], $g['maViTri']]); } static::exec('UPDATE PhieuYeuCauXuatKho SET trangThai = ? WHERE maYeuCauXuat = ?', ['Đã hủy', $id]); }); }

    public static function approve(string $id, string $staffId, ?string $scopeKho = null, bool $isDirector = false): void
    {
        static::transaction(function () use ($id, $staffId, $scopeKho, $isDirector) {
            $row = self::findForUpdate($id);
            if (!$row) {
                throw new \RuntimeException('Không tìm thấy yêu cầu xuất kho.');
            }
            if ($row['trangThai'] !== self::STATUS_PENDING) {
                throw new \RuntimeException('Chỉ phê duyệt được yêu cầu đang chờ duyệt.');
            }
            if (empty($row['maKho'])) {
                throw new \RuntimeException('Yêu cầu chưa xác định kho, không thể phê duyệt. Cần xác nhận kho trước.');
            }
            if ((string)$row['maNhanVienLap'] === $staffId) {
                throw new \RuntimeException('Bạn không được tự duyệt yêu cầu do chính mình lập.');
            }
            if (!$isDirector && self::creatorIsManager((string)$row['maNhanVienLap'])) {
                throw new \RuntimeException('Yêu cầu do Quản lý kho lập phải do Ban giám đốc phê duyệt.');
            }
            if (!$isDirector && $scopeKho !== null && $scopeKho !== '' && (string)$row['maKho'] !== $scopeKho) {
                throw new \RuntimeException('Yêu cầu không thuộc kho bạn phụ trách.');
            }

            static::exec(
                'UPDATE PhieuYeuCauXuatKho
                 SET trangThai = ?, maNhanVienDuyet = ?, ngayDuyet = NOW(), lyDoTuChoi = NULL
                 WHERE maYeuCauXuat = ?',
                [self::STATUS_APPROVED, $staffId, $id]
            );
        });
    }

    /**
     * Từ chối yêu cầu đang chờ duyệt, bắt buộc có lý do.
     * $isDirector: người xử lý là Ban giám đốc (mọi kho).
     */
    public static function reject(string $id, string $staffId, string $reason, ?string $scopeKho = null, bool $isDirector = false): void
    {
        $reason = trim($reason);
        if ($reason === '') {
            throw new \RuntimeException('Vui lòng nhập lý do từ chối.');
        }

        static::transaction(function () use ($id, $staffId, $reason, $scopeKho, $isDirector) {
            $row = self::findForUpdate($id);
            if (!$row) {
                throw new \RuntimeException('Không tìm thấy yêu cầu xuất kho.');
            }
            if ($row['trangThai'] !== self::STATUS_PENDING) {
                throw new \RuntimeException('Chỉ từ chối được yêu cầu đang chờ duyệt.');
            }
            if (empty($row['maKho'])) {
                throw new \RuntimeException('Yêu cầu chưa xác định kho, không thể xử lý. Cần xác nhận kho trước.');
            }
            if ((string)$row['maNhanVienLap'] === $staffId) {
                throw new \RuntimeException('Bạn không được tự xử lý yêu cầu do chính mình lập.');
            }
            if (!$isDirector && self::creatorIsManager((string)$row['maNhanVienLap'])) {
                throw new \RuntimeException('Yêu cầu do Quản lý kho lập phải do Ban giám đốc xử lý.');
            }
            if (!$isDirector && $scopeKho !== null && $scopeKho !== '' && (string)$row['maKho'] !== $scopeKho) {
                throw new \RuntimeException('Yêu cầu không thuộc kho bạn phụ trách.');
            }

            static::exec(
                'UPDATE PhieuYeuCauXuatKho
                 SET trangThai = ?, maNhanVienDuyet = ?, ngayDuyet = NOW(), lyDoTuChoi = ?
                 WHERE maYeuCauXuat = ?',
                [self::STATUS_REJECTED, $staffId, $reason, $id]
            );
        });
    }

    /** Người lập yêu cầu có phải Quản lý kho? (dùng để xác định cấp duyệt). */
    private static function creatorIsManager(string $staffId): bool
    {
        $row = static::one('SELECT vaiTro FROM NhanVien WHERE maNhanVien = ?', [$staffId]);
        return (string)($row['vaiTro'] ?? '') === 'Quản lý kho';
    }

    /** Yêu cầu có do Quản lý kho lập? (dùng cho quy tắc cấp duyệt). */
    public static function isCreatedByManager(string $id): bool
    {
        $row = static::one(
            'SELECT n.vaiTro FROM PhieuYeuCauXuatKho y
             JOIN NhanVien n ON n.maNhanVien = y.maNhanVienLap
             WHERE y.maYeuCauXuat = ?',
            [$id]
        );
        return (string)($row['vaiTro'] ?? '') === 'Quản lý kho';
    }

    /** Yêu cầu đã có phiếu xuất chưa? */
    public static function hasSlip(string $id): bool
    {
        $row = static::one('SELECT COUNT(*) AS c FROM PhieuXuatKho WHERE maYeuCauXuat = ?', [$id]);
        return (int)($row['c'] ?? 0) > 0;
    }

    /** Sinh mã YCXK + YYMMDD + 4 số thứ tự trong ngày. */
    public static function nextCode(): string
    {
        $prefix = 'YCXK' . date('ymd');
        $row = static::one(
            'SELECT MAX(maYeuCauXuat) AS maxCode FROM PhieuYeuCauXuatKho WHERE maYeuCauXuat LIKE ?',
            [$prefix . '%']
        );
        $seq = 1;
        if (!empty($row['maxCode'])) {
            $seq = ((int)substr((string)$row['maxCode'], -4)) + 1;
        }
        if ($seq > 9999) {
            throw new \RuntimeException('Đã hết số thứ tự yêu cầu xuất trong ngày.');
        }
        return $prefix . str_pad((string)$seq, 4, '0', STR_PAD_LEFT);
    }

    private static function insertDetails(string $id, array $lines): void
    {
        foreach ($lines as $line) {
            static::exec(
                'INSERT INTO ChiTietYeuCauXuatKho
                    (maYeuCauXuat, maHangHoa, soLuongYeuCau, donViTinh)
                 VALUES (?, ?, ?, ?)',
                [$id, $line['maHangHoa'], $line['soLuongYeuCau'], $line['donViTinh']]
            );
        }
    }
}
