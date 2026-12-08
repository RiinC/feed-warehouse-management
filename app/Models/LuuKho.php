<?php
namespace App\Models;

use Core\Model;

/**
 * Bảng LuuKho: sổ phân bổ lô hàng vào vị trí lưu trữ (UC16).
 * Mỗi dòng là một lần gán; KHÔNG thay đổi TonKho (tổng tồn kho của lô giữ nguyên).
 */
class LuuKho extends Model
{
    private const EPS = 0.000001;

    public static function record(string $maLoHang, string $maViTri, ?string $maPhieuNhapKho, float $soLuong, string $maNhanVien, string $ghiChu = ''): int
    {
        static::exec("INSERT INTO LuuKho
            (maLoHang, maViTri, maPhieuNhapKho, soLuongPhanBo, maNhanVienThucHien, ghiChu)
            VALUES (?, ?, ?, ?, ?, ?)", [
            $maLoHang, $maViTri, $maPhieuNhapKho, $soLuong, $maNhanVien, $ghiChu !== '' ? $ghiChu : null
        ]);
        return (int)static::insertId();
    }

    public static function findRecord(int $id, ?string $scope): ?array
    {
        $sql = "SELECT lk.maLuuKho, lk.maLoHang, lk.maViTri, lk.maPhieuNhapKho, lk.soLuongPhanBo,
                       lk.thoiDiemPhanBo, lk.ghiChu, l.ngayHetHan, hh.maHangHoa, hh.tenHangHoa,
                       hh.donViTinhChuan, v.tenViTri, k.tenKhuVuc, kho.maKho, kho.tenKho, nv.hoTen
                  FROM LuuKho lk JOIN LoHang l ON l.maLoHang = lk.maLoHang
                  JOIN HangHoa hh ON hh.maHangHoa = l.maHangHoa
                  JOIN ViTriLuuTru v ON v.maViTri = lk.maViTri
                  JOIN KhuVuc k ON k.maKhuVuc = v.maKhuVuc
                  JOIN Kho kho ON kho.maKho = k.maKho
                  JOIN NhanVien nv ON nv.maNhanVien = lk.maNhanVienThucHien
                 WHERE lk.maLuuKho = ?";
        $params = [$id];
        if ($scope !== null && $scope !== '') { $sql .= ' AND kho.maKho = ?'; $params[] = $scope; }
        return static::one($sql, $params);
    }

    /**
     * Gán lô vào vị trí trong một transaction.
     * $d: maLoHang, maViTri, soLuong, ghiChu, maKho (phạm vi kho của người dùng; null = không giới hạn).
     * @return array<string,mixed>
     */
    public static function assign(array $d, string $staffId): array
    {
        return static::transaction(function () use ($d, $staffId) {
            $lot = LoHang::lockForUpdate((string)$d['maLoHang']);
            if (!in_array((string)$lot['trangThaiQC'], ['Đã đạt chuẩn', 'Đạt'], true)) {
                throw new \RuntimeException('Chỉ gán lô đã đạt chuẩn kiểm tra chất lượng.');
            }
            if ((string)$lot['ngayHetHan'] < date('Y-m-d')) {
                throw new \RuntimeException('Lô hàng đã hết hạn, không thể lưu trữ.');
            }
            if (!in_array((string)$lot['trangThaiVongDoi'], ['Đã tạo', 'Mới tạo', 'Đang lưu kho', 'Sắp hết hạn'], true)) {
                throw new \RuntimeException('Lô hàng không ở trạng thái có thể lưu trữ.');
            }
            // Lô đã đạt QC nhưng CHƯA nhập kho: phân bổ vị trí TRƯỚC (chưa đổi tồn), nhập kho chính thức sau (UC10).
            if (LoHang::isAwaitingAllocation($lot)) {
                return self::assignPending($d, $lot, $staffId);
            }
            $scope = isset($d['maKho']) && $d['maKho'] !== '' ? (string)$d['maKho'] : null;
            if ($scope !== null) {
                $ok = static::one("SELECT 1 AS ok FROM ChiTietPhieuNhapKho c
                    JOIN PhieuNhapKho p ON p.maPhieuNhapKho = c.maPhieuNhapKho
                    WHERE c.maLoHang = ? AND p.maKho = ? AND p.trangThai IN ('Đang xếp kệ', 'Đã nhập kho') LIMIT 1", [$d['maLoHang'], $scope]);
                if (!$ok) {
                    throw new \RuntimeException('Lô hàng không thuộc kho bạn phụ trách.');
                }
            }
            $state = LoHang::allocationState((string)$d['maLoHang']);
            if ($state['nhap'] <= self::EPS) {
                throw new \RuntimeException('Lô hàng chưa được nhập kho.');
            }
            $qty = (float)$d['soLuong'];
            if ($qty <= 0) {
                throw new \RuntimeException('Số lượng cần gán phải lớn hơn 0.');
            }
            if ($qty > $state['conLai'] + self::EPS) {
                throw new \RuntimeException('Số lượng vượt quá phần còn lại của lô (còn ' . round($state['conLai'], 2) . ' kg).');
            }
            $vt = ViTriLuuTru::lockForUpdate((string)$d['maViTri']);
            if ($scope !== null && $vt['maKho'] !== $scope) {
                throw new \RuntimeException('Vị trí lưu trữ không thuộc kho bạn phụ trách.');
            }
            if (!in_array($vt['trangThai'], ['Đang để trống', 'Đang chứa hàng'], true)) {
                throw new \RuntimeException('Vị trí không ở trạng thái sử dụng.');
            }
            if ($vt['khuTrangThai'] !== 'Đang hoạt động' || $vt['khoTrangThai'] !== 'Đang hoạt động') {
                throw new \RuntimeException('Kho hoặc khu vực của vị trí đã ngừng hoạt động.');
            }
            $q = ViTriLuuTru::quantities((string)$d['maViTri']);
            if ($q['daDung'] + $qty > (float)$vt['sucChuaToiDa'] + self::EPS) {
                $con = max(0, (float)$vt['sucChuaToiDa'] - $q['daDung']);
                throw new \RuntimeException('Vị trí chỉ còn ' . round($con, 2) . ' kg, không đủ để gán ' . round($qty, 2) . ' kg.');
            }
            $pnk = LoHang::firstPhieuCode((string)$d['maLoHang']);
            $note = trim((string)($d['ghiChu'] ?? ''));
            if (mb_strlen($note) > 255) { $note = mb_substr($note, 0, 255); }
            // F-02: chuyển tồn kho thực tế từ vị trí đang giữ hàng (thường là khu tiếp nhận tạm)
            // sang vị trí đích; tổng tồn của kho không đổi, mỗi chiều ghi 1 bút toán sổ cái.
            $src = static::one(
                "SELECT t.maTonKho, t.maViTri, t.soLuongTon
                   FROM TonKho t
                   JOIN ViTriLuuTru v ON v.maViTri = t.maViTri
                   JOIN KhuVuc kv ON kv.maKhuVuc = v.maKhuVuc
                  WHERE t.maLoHang = ? AND t.maViTri <> ? AND t.soLuongTon > 0
                  ORDER BY (kv.loaiKhuVuc = 'Tiếp nhận tạm') DESC, t.soLuongTon DESC
                  LIMIT 1
                  FOR UPDATE",
                [(string)$d['maLoHang'], (string)$d['maViTri']]
            );
            if ($src) {
                $move = min($qty, (float)$src['soLuongTon']);
                if ($move > self::EPS) {
                    $before = (float)$src['soLuongTon'];
                    $after  = round($before - $move, 6);
                    static::exec(
                        'UPDATE TonKho SET soLuongTon = ?, ngayCapNhatCuoi = NOW() WHERE maTonKho = ?',
                        [$after, $src['maTonKho']]
                    );
                    $dst = static::one(
                        'SELECT maTonKho, soLuongTon FROM TonKho WHERE maLoHang = ? AND maViTri = ? FOR UPDATE',
                        [(string)$d['maLoHang'], (string)$d['maViTri']]
                    );
                    if ($dst) {
                        static::exec(
                            'UPDATE TonKho SET soLuongTon = soLuongTon + ?, ngayCapNhatCuoi = NOW() WHERE maTonKho = ?',
                            [$move, $dst['maTonKho']]
                        );
                    } else {
                        static::exec(
                            'INSERT INTO TonKho (maLoHang, maViTri, soLuongTon, soLuongDaGiu, soLuongCachLy)
                             VALUES (?, ?, ?, 0, 0)',
                            [(string)$d['maLoHang'], (string)$d['maViTri'], $move]
                        );
                    }
                    static::exec(
                        'INSERT INTO LichSuBienDongTonKho
                            (maBienDong, maLoHang, maViTri, loaiGiaoDich, soLuongBienDong,
                             soLuongTonTruoc, soLuongTonSau, maChungTuLienQuan, maNhanVienThucHien, ghiChu)
                         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
                        [MaChungTu::next('LichSuBienDongTonKho'), (string)$d['maLoHang'], (string)$src['maViTri'],
                         'Điều chuyển đi', -1 * $move, $before, $after, $pnk !== null && $pnk !== '' ? $pnk : 'LUUKHO',
                         $staffId, 'Gán vị trí: chuyển sang ' . (string)$d['maViTri']]
                    );
                    $dstBefore = $dst ? (float)$dst['soLuongTon'] : 0.0;
                    static::exec(
                        'INSERT INTO LichSuBienDongTonKho
                            (maBienDong, maLoHang, maViTri, loaiGiaoDich, soLuongBienDong,
                             soLuongTonTruoc, soLuongTonSau, maChungTuLienQuan, maNhanVienThucHien, ghiChu)
                         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
                        [MaChungTu::next('LichSuBienDongTonKho'), (string)$d['maLoHang'], (string)$d['maViTri'],
                         'Điều chuyển đến', $move, $dstBefore, round($dstBefore + $move, 6),
                         $pnk !== null && $pnk !== '' ? $pnk : 'LUUKHO', $staffId,
                         'Gán vị trí: nhận từ ' . (string)$src['maViTri']]
                    );
                }
            }

            $maLuuKho = self::record((string)$d['maLoHang'], (string)$d['maViTri'], $pnk, $qty, $staffId, $note !== '' ? $note : 'Gán lô vào vị trí lưu trữ');
            ViTriLuuTru::refreshStatus((string)$d['maViTri']);
            return ['maLuuKho' => $maLuuKho, 'maLoHang' => $d['maLoHang'], 'maViTri' => $d['maViTri'], 'soLuong' => $qty, 'conLaiSau' => max(0, $state['conLai'] - $qty)];
        });
    }


    /**
     * Phân bổ vị trí cho lô CHƯA nhập kho (đã đạt QC). Chỉ ghi sổ phân bổ (LuuKho, maPhieuNhapKho = NULL):
     * KHÔNG đổi TonKho. Tồn kho chỉ phát sinh khi lập phiếu nhập kho chính thức (NhapKho::lapPhieuNhapKhoUC10).
     * Gọi trong transaction của assign(), lô đã được khóa.
     */
    private static function assignPending(array $d, array $lot, string $staffId): array
    {
        $scope = isset($d['maKho']) && $d['maKho'] !== '' ? (string)$d['maKho'] : null;
        if ($scope === null) {
            throw new \RuntimeException('Chỉ nhân viên kho được phân bổ lô hàng vào vị trí.');
        }
        $hh = static::one('SELECT * FROM HangHoa WHERE maHangHoa = ?', [$lot['maHangHoa']]);
        $kho = static::one("SELECT maKho, loaiKho, trangThai FROM Kho WHERE maKho = ?", [$scope]);
        if (!$hh || !$kho || $kho['trangThai'] !== 'Đang hoạt động') {
            throw new \RuntimeException('Kho nhận của lô không hoạt động hoặc thông tin hàng hóa không hợp lệ.');
        }
        $qty = (float)$d['soLuong'];
        if ($qty <= 0) {
            throw new \RuntimeException('Số lượng cần gán phải lớn hơn 0.');
        }
        $total = LoHang::totalKg($lot, $hh);
        $dang = LoHang::pendingKg((string)$d['maLoHang']);
        $con = max(0, $total - $dang);
        if ($qty > $con + self::EPS) {
            throw new \RuntimeException('Số lượng vượt quá phần còn lại của lô (còn ' . round($con, 2) . ' kg chưa phân bổ).');
        }
        $vt = ViTriLuuTru::lockForUpdate((string)$d['maViTri']);
        if ($vt['maKho'] !== $scope) {
            throw new \RuntimeException('Vị trí lưu trữ không thuộc kho nhận của lô hàng.');
        }
        if (!in_array($vt['trangThai'], ['Đang để trống', 'Đang chứa hàng'], true)) {
            throw new \RuntimeException('Vị trí không ở trạng thái sử dụng.');
        }
        if ($vt['khuTrangThai'] !== 'Đang hoạt động' || $vt['khoTrangThai'] !== 'Đang hoạt động') {
            throw new \RuntimeException('Kho hoặc khu vực của vị trí đã ngừng hoạt động.');
        }
        $khu = static::one('SELECT loaiKhuVuc FROM KhuVuc WHERE maKhuVuc = ?', [$vt['maKhuVuc']]);
        if (!$khu || $khu['loaiKhuVuc'] !== 'Lưu trữ chính') {
            throw new \RuntimeException('Chỉ phân bổ vào vị trí thuộc khu vực lưu trữ chính.');
        }
        $q = ViTriLuuTru::quantities((string)$d['maViTri']);
        if ($q['daDung'] + $qty > (float)$vt['sucChuaToiDa'] + self::EPS) {
            $conViTri = max(0, (float)$vt['sucChuaToiDa'] - $q['daDung']);
            throw new \RuntimeException('Vị trí chỉ còn ' . round($conViTri, 2) . ' kg, không đủ để gán ' . round($qty, 2) . ' kg.');
        }
        $note = trim((string)($d['ghiChu'] ?? ''));
        if (mb_strlen($note) > 255) { $note = mb_substr($note, 0, 255); }
        $maLuuKho = self::record((string)$d['maLoHang'], (string)$d['maViTri'], null, $qty, $staffId, $note !== '' ? $note : 'Phân bổ vị trí trước khi nhập kho');
        ViTriLuuTru::refreshStatus((string)$d['maViTri']);
        return ['maLuuKho' => $maLuuKho, 'maLoHang' => $d['maLoHang'], 'maViTri' => $d['maViTri'], 'soLuong' => $qty,
                'conLaiSau' => max(0, $con - $qty), 'choNhapKho' => true];
    }

    /** Hủy một dòng phân bổ CHỜ NHẬP (chưa gắn phiếu nhập) trong kho của người dùng; trả lại phần chưa phân bổ của lô. */
    public static function cancelPending(int $maLuuKho, ?string $scope): array
    {
        return static::transaction(function () use ($maLuuKho, $scope) {
            $r = static::one('SELECT lk.*, k.maKho FROM LuuKho lk
                JOIN ViTriLuuTru v ON v.maViTri = lk.maViTri JOIN KhuVuc k ON k.maKhuVuc = v.maKhuVuc
                WHERE lk.maLuuKho = ? FOR UPDATE', [$maLuuKho]);
            if (!$r || ($scope !== null && $scope !== '' && $r['maKho'] !== $scope)) {
                throw new \RuntimeException('Không tìm thấy dòng phân bổ trong kho bạn phụ trách.');
            }
            if ($r['maPhieuNhapKho'] !== null) {
                throw new \RuntimeException('Dòng phân bổ đã được nhập kho, không thể hủy.');
            }
            static::exec('DELETE FROM LuuKho WHERE maLuuKho = ? AND maPhieuNhapKho IS NULL', [$maLuuKho]);
            ViTriLuuTru::refreshStatus((string)$r['maViTri']);
            return ['maLoHang' => $r['maLoHang'], 'maViTri' => $r['maViTri'], 'soLuong' => (float)$r['soLuongPhanBo']];
        });
    }

    public static function allocatedForLot(string $maLoHang): float
    {
        $r = static::one("SELECT IFNULL(SUM(soLuongPhanBo), 0) AS s FROM LuuKho WHERE maLoHang = ?", [$maLoHang]);
        return (float)($r['s'] ?? 0);
    }

    /** @return array{0:array,1:int} Lịch sử phân bổ (có lọc). */
    public static function history(array $f, int $page, int $perPage, ?string $scope): array
    {
        $where = ['1 = 1'];
        $params = [];
        if ($scope !== null && $scope !== '') {
            $where[] = 'k.maKho = ?';
            $params[] = $scope;
        }
        if (!empty($f['maLoHang'])) {
            $where[] = 'lk.maLoHang = ?';
            $params[] = $f['maLoHang'];
        }
        if (!empty($f['maViTri'])) {
            $where[] = 'lk.maViTri = ?';
            $params[] = $f['maViTri'];
        }
        if (!empty($f['q'])) {
            $where[] = '(lk.maLoHang LIKE ? OR lk.maViTri LIKE ? OR hh.tenHangHoa LIKE ?)';
            $like = '%' . $f['q'] . '%';
            $params[] = $like;
            $params[] = $like;
            $params[] = $like;
        }
        $w = implode(' AND ', $where);
        $from = "FROM LuuKho lk
            JOIN LoHang l ON l.maLoHang = lk.maLoHang
            JOIN HangHoa hh ON hh.maHangHoa = l.maHangHoa
            JOIN ViTriLuuTru v ON v.maViTri = lk.maViTri
            JOIN KhuVuc k ON k.maKhuVuc = v.maKhuVuc
            JOIN Kho kho ON kho.maKho = k.maKho
            JOIN NhanVien nv ON nv.maNhanVien = lk.maNhanVienThucHien";
        $total = (int)(static::one("SELECT COUNT(*) AS c " . $from . " WHERE $w", $params)['c'] ?? 0);
        $sql = "SELECT lk.maLuuKho, lk.maLoHang, lk.maViTri, lk.maPhieuNhapKho, lk.soLuongPhanBo,
                       lk.thoiDiemPhanBo, lk.ghiChu, l.maHangHoa, hh.tenHangHoa, hh.donViTinhChuan,
                       v.tenViTri, k.tenKhuVuc, k.maKho, kho.tenKho, nv.hoTen, nv.maNhanVien
                   " . $from . " WHERE $w
            ORDER BY lk.thoiDiemPhanBo DESC, lk.maLuuKho DESC
            LIMIT ? OFFSET ?";
        $p2 = $params;
        $p2[] = $perPage;
        $p2[] = max(0, ($page - 1) * $perPage);
        return [static::all($sql, $p2), $total];
    }

    /** Các lần phân bổ tại một vị trí (cho trang xem vị trí). */
    public static function atPosition(string $maViTri): array
    {
        return static::all("SELECT lk.maLuuKho, lk.maLoHang, lk.maPhieuNhapKho, lk.soLuongPhanBo,
                lk.thoiDiemPhanBo, lk.ghiChu, l.maHangHoa, hh.tenHangHoa, nv.hoTen
            FROM LuuKho lk
            JOIN LoHang l ON l.maLoHang = lk.maLoHang
            JOIN HangHoa hh ON hh.maHangHoa = l.maHangHoa
            JOIN NhanVien nv ON nv.maNhanVien = lk.maNhanVienThucHien
            WHERE lk.maViTri = ?
            ORDER BY lk.thoiDiemPhanBo DESC, lk.maLuuKho DESC", [$maViTri]);
    }
}

