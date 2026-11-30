<?php
namespace App\Models;

use Core\Auth;
use Core\Model;

/**
 * Phân công kho (D-19 / C-2).
 * Bảng: PhanCongKho — một nhân viên có thể được phân công nhiều kho;
 * mỗi dòng có hiệu lực theo tuNgay/denNgay và trạng thái 'Đang hiệu lực' | 'Đã kết thúc'.
 *
 * Quy ước phạm vi:
 *  - Quản lý kho / Nhân viên kho: vẫn dùng NhanVien.maKho (một kho cố định).
 *  - Nhân viên QC: dùng bảng này; nếu nhiều kho thì chọn kho làm việc trong session.
 */
class PhanCongKho extends Model
{
    public const TT_ACTIVE = 'Đang hiệu lực';
    public const TT_ENDED  = 'Đã kết thúc';

    /** Điều kiện SQL: phân công đang hiệu lực tại ngày hiện tại. */
    private static function activeSql(string $alias = ''): string
    {
        $p = $alias !== '' ? $alias . '.' : '';
        return $p . "trangThai = '" . self::TT_ACTIVE . "'"
            . ' AND (' . $p . 'tuNgay IS NULL OR ' . $p . 'tuNgay <= CURDATE())'
            . ' AND (' . $p . 'denNgay IS NULL OR ' . $p . 'denNgay >= CURDATE())';
    }

    /** Danh sách mã kho đang được phân công cho nhân viên. */
    public static function activeKhoIds(string $staffId): array
    {
        $rows = static::all(
            'SELECT maKho FROM PhanCongKho WHERE maNhanVien = ? AND ' . self::activeSql() . ' ORDER BY maKho',
            [$staffId]
        );
        return array_values(array_unique(array_map(static fn($r) => (string)$r['maKho'], $rows)));
    }

    /** Danh sách phân công của một nhân viên (kèm tên kho). */
    public static function byStaff(string $staffId): array
    {
        return static::all(
            "SELECT pc.*, k.tenKho, k.loaiKho
               FROM PhanCongKho pc
               JOIN Kho k ON k.maKho = pc.maKho
              WHERE pc.maNhanVien = ?
              ORDER BY (pc.trangThai = '" . self::TT_ACTIVE . "') DESC, pc.maKho",
            [$staffId]
        );
    }

    /** Toàn bộ phân công (lọc theo kho nếu người xem bị giới hạn phạm vi). */
    public static function listAll(?string $scopeKho = null, int $limit = 200): array
    {
        $sql = "SELECT pc.*, n.hoTen, n.vaiTro, n.maKho AS maKhoCoDinh, k.tenKho
                  FROM PhanCongKho pc
                  JOIN NhanVien n ON n.maNhanVien = pc.maNhanVien
                  JOIN Kho k ON k.maKho = pc.maKho";
        $params = [];
        if ($scopeKho !== null && $scopeKho !== '') {
            $sql .= ' WHERE pc.maKho = ?';
            $params[] = $scopeKho;
        }
        $sql .= " ORDER BY (pc.trangThai = '" . self::TT_ACTIVE . "') DESC, pc.maKho, n.hoTen"
              . ' LIMIT ' . max(1, min(500, $limit));
        return static::all($sql, $params);
    }

    /** Nhân viên có thể được phân công kho (QC — vai trò không cố định kho). */
    public static function assignableStaff(?string $scopeKho = null): array
    {
        $sql = "SELECT maNhanVien, hoTen, vaiTro, maKho
                  FROM NhanVien
                 WHERE trangThai = 'Đang làm việc' AND vaiTro = 'Nhân viên QC'";
        $params = [];
        if ($scopeKho !== null && $scopeKho !== '') {
            $sql .= ' AND maKho = ?';
            $params[] = $scopeKho;
        }
        $sql .= ' ORDER BY hoTen';
        return static::all($sql, $params);
    }

    /** Kho được phép chọn khi phân công (Quản lý kho chỉ được kho mình). */
    public static function assignableKho(?string $scopeKho = null): array
    {
        if ($scopeKho !== null && $scopeKho !== '') {
            return static::all('SELECT maKho, tenKho, loaiKho FROM Kho WHERE maKho = ?', [$scopeKho]);
        }
        return static::all("SELECT maKho, tenKho, loaiKho FROM Kho WHERE trangThai = 'Đang hoạt động' ORDER BY maKho");
    }

    /**
     * Gán (hoặc kích hoạt lại) phân công QC–kho.
     * $scopeKho: phạm vi của người thao tác ('' = Quản trị viên được tất cả).
     */
    public static function assign(string $staffId, string $maKho, string $tuNgay, string $denNgay, ?string $scopeKho = null): void
    {
        if ($scopeKho !== null && $scopeKho !== '' && $maKho !== $scopeKho) {
            throw new \RuntimeException('Bạn chỉ được phân công nhân viên vào kho mình phụ trách.');
        }
        $staff = NhanVien::find($staffId);
        if (!$staff) {
            throw new \RuntimeException('Không tìm thấy nhân viên ' . $staffId . '.');
        }
        if ((string)$staff['vaiTro'] !== 'Nhân viên QC') {
            throw new \RuntimeException('Chỉ phân công kho cho nhân viên QC; quản lý/nhân viên kho dùng kho cố định.');
        }
        $kho = static::one("SELECT maKho FROM Kho WHERE maKho = ? AND trangThai = 'Đang hoạt động'", [$maKho]);
        if (!$kho) {
            throw new \RuntimeException('Kho ' . $maKho . ' không tồn tại hoặc đã ngừng hoạt động.');
        }
        $tuNgay = trim($tuNgay);
        $denNgay = trim($denNgay);
        foreach (['Ngày bắt đầu' => $tuNgay, 'Ngày kết thúc' => $denNgay] as $label => $value) {
            if ($value !== '' && !preg_match('/^\d{4}-\d{2}-\d{2}$/', $value)) {
                throw new \RuntimeException($label . ' không hợp lệ.');
            }
        }
        if ($tuNgay !== '' && $denNgay !== '' && $denNgay < $tuNgay) {
            throw new \RuntimeException('Ngày kết thúc phải sau ngày bắt đầu.');
        }

        $exist = static::one(
            'SELECT maPhanCong FROM PhanCongKho WHERE maNhanVien = ? AND maKho = ?',
            [$staffId, $maKho]
        );

        static::transaction(function () use ($exist, $staffId, $maKho, $tuNgay, $denNgay) {
            $tu = $tuNgay !== '' ? $tuNgay : null;
            $den = $denNgay !== '' ? $denNgay : null;
            if ($exist) {
                static::exec(
                    'UPDATE PhanCongKho SET trangThai = ?, tuNgay = ?, denNgay = ? WHERE maPhanCong = ?',
                    [self::TT_ACTIVE, $tu, $den, $exist['maPhanCong']]
                );
                return;
            }
            static::exec(
                'INSERT INTO PhanCongKho (maNhanVien, maKho, tuNgay, denNgay, trangThai) VALUES (?, ?, ?, ?, ?)',
                [$staffId, $maKho, $tu, $den, self::TT_ACTIVE]
            );
        });
    }

    /** Kết thúc một phân công (giữ lịch sử, không xoá). */
    public static function end(int $maPhanCong, ?string $scopeKho = null): void
    {
        $row = static::one('SELECT * FROM PhanCongKho WHERE maPhanCong = ?', [$maPhanCong]);
        if (!$row) {
            throw new \RuntimeException('Không tìm thấy phân công cần kết thúc.');
        }
        if ($scopeKho !== null && $scopeKho !== '' && (string)$row['maKho'] !== $scopeKho) {
            throw new \RuntimeException('Bạn không có quyền kết thúc phân công của kho khác.');
        }
        if ((string)$row['trangThai'] === self::TT_ENDED) {
            throw new \RuntimeException('Phân công này đã kết thúc.');
        }
        static::exec(
            'UPDATE PhanCongKho SET trangThai = ?, denNgay = IFNULL(denNgay, CURDATE()) WHERE maPhanCong = ?',
            [self::TT_ENDED, $maPhanCong]
        );
    }

    /** Kho làm việc đang chọn trong session (chỉ nhận nếu thực sự được phân công). */
    public static function workingKho(): ?string
    {
        if (!Auth::check()) {
            return null;
        }
        $kho = (string)($_SESSION['khoLamViec'] ?? '');
        if ($kho === '' || !in_array($kho, self::activeKhoIds(Auth::staffId()), true)) {
            return null;
        }
        return $kho;
    }

    /** Đặt kho làm việc cho phiên hiện tại; chỉ chấp nhận kho đã được phân công. */
    public static function setWorkingKho(string $maKho): void
    {
        if ($maKho !== '' && !in_array($maKho, self::activeKhoIds(Auth::staffId()), true)) {
            throw new \RuntimeException('Bạn không được phân công vào kho này.');
        }
        $_SESSION['khoLamViec'] = $maKho;
    }

    /**
     * Phạm vi kho của một nhân viên QC: session hợp lệ → kho duy nhất → kho đầu tiên được phân công.
     * Trả '' nếu chưa được phân công kho nào (fail-closed).
     */
    public static function scopeForStaff(string $staffId): string
    {
        $khoIds = self::activeKhoIds($staffId);
        if (!$khoIds) {
            return '';
        }
        $chosen = (string)($_SESSION['khoLamViec'] ?? '');
        if ($chosen !== '' && in_array($chosen, $khoIds, true)) {
            return $chosen;
        }
        return (string)$khoIds[0];
    }
}
