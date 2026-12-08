<?php
namespace App\Models;

use Core\Model;

/** Bảng NhanVien (maNhanVien, hoTen, soDienThoai, email, chucVu, vaiTro, trangThai, maKho). */
class NhanVien extends Model
{
    /** Vai trò hợp lệ theo CHECK ck_NhanVien_3. */
    public const ROLES = ['Quản trị viên', 'Ban giám đốc', 'Quản lý kho', 'Nhân viên kho', 'Nhân viên QC'];

    /** Vai trò bắt buộc phải có kho (ck_NhanVien_5). */
    public const ROLES_NEED_KHO = ['Quản lý kho', 'Nhân viên kho'];

    public const STATUS_WORKING = 'Đang làm việc';
    public const STATUS_LEAVE   = 'Đang tạm nghỉ';
    public const STATUS_QUIT    = 'Đã nghỉ việc';

    public static function find(string $maNhanVien): ?array
    {
        return static::one("SELECT * FROM NhanVien WHERE maNhanVien = ?", [$maNhanVien]);
    }

    /**
     * Mã các nhân viên ĐANG LÀM VIỆC thuộc (các) vai trò. $roles: ROLE_* hoặc mảng ROLE_*.
     * $except: bỏ qua nhân viên này (thường là người vừa thực hiện thao tác).
     */
    public static function activeIdsByRoles($roles, ?string $except = null): array
    {
        $roles = (array)$roles;
        $dbRoles = [];
        foreach (ROLE_FROM_DB as $label => $key) {
            if (in_array($key, $roles, true)) {
                $dbRoles[] = $label;
            }
        }
        if (!$dbRoles) {
            return [];
        }
        $in = implode(',', array_fill(0, count($dbRoles), '?'));
        $rows = static::all("SELECT maNhanVien FROM NhanVien WHERE trangThai = 'Đang làm việc' AND vaiTro IN ($in)", $dbRoles);
        $ids = array_column($rows, 'maNhanVien');
        return $except === null ? $ids : array_values(array_diff($ids, [$except]));
    }

    /**
     * Mã các Quản lý kho đang làm việc được phân công phụ trách đúng kho $maKho.
     * Dùng để gửi thông báo phiếu điều chuyển cho đúng người xử lý, không gửi cho mọi quản lý.
     */
    public static function activeManagerIdsByKho(string $maKho, ?string $except = null): array
    {
        $rows = static::all("SELECT maNhanVien FROM NhanVien
            WHERE trangThai = 'Đang làm việc' AND vaiTro = 'Quản lý kho' AND maKho = ?
            ORDER BY maNhanVien", [$maKho]);
        $ids = array_column($rows, 'maNhanVien');
        return $except === null ? $ids : array_values(array_diff($ids, [$except]));
    }

    /** Nhân viên QC có phân công còn hiệu lực tại kho nhận. */
    public static function activeQcIdsByKho(string $maKho, ?string $except = null): array
    {
        $rows = static::all("SELECT DISTINCT n.maNhanVien FROM NhanVien n
            INNER JOIN PhanCongKho pc ON pc.maNhanVien = n.maNhanVien
            WHERE n.trangThai = 'Đang làm việc' AND n.vaiTro = 'Nhân viên QC'
                AND pc.maKho = ? AND pc.trangThai = 'Đang hiệu lực'
                AND (pc.tuNgay IS NULL OR pc.tuNgay <= CURDATE())
                AND (pc.denNgay IS NULL OR pc.denNgay >= CURDATE())
            ORDER BY n.maNhanVien", [$maKho]);
        $ids = array_column($rows, 'maNhanVien');
        return $except === null ? $ids : array_values(array_diff($ids, [$except]));
    }

    /* ---------------------- Quản trị nhân sự (Batch 11) ---------------------- */

    /** [vaiTro => "vaiTro (số người)"] — dùng cho bộ lọc, lấy từ CSDL thay vì nhãn cấu hình. */
    public static function roleOptions(): array
    {
        $rows = static::all(
            "SELECT vaiTro, COUNT(*) AS soLuong FROM NhanVien WHERE trangThai = 'Đang làm việc' GROUP BY vaiTro ORDER BY vaiTro"
        );
        $out = [];
        foreach ($rows as $r) {
            $out[(string)$r['vaiTro']] = (string)$r['vaiTro'] . ' (' . (int)$r['soLuong'] . ')';
        }
        return $out;
    }

    /** Danh sách nhân viên + tên kho + đã có tài khoản hay chưa; lọc và phân trang. */
    public static function search(array $f, int $page, int $perPage): array
    {
        $where = ['1 = 1'];
        $params = [];

        $q = trim((string)($f['q'] ?? ''));
        if ($q !== '') {
            $like = '%' . $q . '%';
            $where[] = '(n.maNhanVien LIKE ? OR n.hoTen LIKE ? OR n.soDienThoai LIKE ?)';
            array_push($params, $like, $like, $like);
        }
        $vaiTro = trim((string)($f['vaiTro'] ?? ''));
        if ($vaiTro !== '' && in_array($vaiTro, self::ROLES, true)) {
            $where[] = 'n.vaiTro = ?';
            $params[] = $vaiTro;
        }
        $maKho = trim((string)($f['maKho'] ?? ''));
        if ($maKho !== '') {
            $where[] = 'n.maKho = ?';
            $params[] = $maKho;
        }
        $trangThai = trim((string)($f['trangThai'] ?? ''));
        if (in_array($trangThai, [self::STATUS_WORKING, self::STATUS_LEAVE, self::STATUS_QUIT], true)) {
            $where[] = 'n.trangThai = ?';
            $params[] = $trangThai;
        }

        $from = ' FROM NhanVien n
                  LEFT JOIN Kho k ON k.maKho = n.maKho
                  LEFT JOIN TaiKhoan t ON t.maNhanVien = n.maNhanVien';
        $whereSql = implode(' AND ', $where);

        $total = (int)(static::one('SELECT COUNT(*) AS c' . $from . ' WHERE ' . $whereSql, $params)['c'] ?? 0);
        $rows = static::all(
            'SELECT n.maNhanVien, n.hoTen, n.soDienThoai, n.email, n.chucVu, n.vaiTro, n.trangThai,
                    n.maKho, k.tenKho, t.maTaiKhoan, t.tenDangNhap
             ' . $from . ' WHERE ' . $whereSql . '
             ORDER BY (n.trangThai = \'Đang làm việc\') DESC, n.vaiTro, n.hoTen
             LIMIT ? OFFSET ?',
            array_merge($params, [$perPage, max(0, ($page - 1) * $perPage)])
        );

        return [$rows, $total];
    }

    /** Nhân viên đang làm việc kèm tên kho + cờ đã có tài khoản (dùng cho form cấp tài khoản). */
    public static function allForSelect(): array
    {
        return static::all(
            "SELECT n.maNhanVien, n.hoTen, n.vaiTro, n.maKho, k.tenKho,
                    (SELECT COUNT(*) FROM TaiKhoan t WHERE t.maNhanVien = n.maNhanVien) AS coTaiKhoan
             FROM NhanVien n LEFT JOIN Kho k ON k.maKho = n.maKho
             WHERE n.trangThai = 'Đang làm việc'
             ORDER BY n.vaiTro, n.hoTen"
        );
    }

    /** Mã nhân viên kế tiếp dạng NV + 6 chữ số. */
    private static function nextCode(): string
    {
        $row = static::one("SELECT MAX(maNhanVien) AS m FROM NhanVien WHERE maNhanVien LIKE 'NV%'");
        $seq = !empty($row['m']) ? ((int)substr((string)$row['m'], 2)) + 1 : 1;
        return 'NV' . str_pad((string)$seq, 6, '0', STR_PAD_LEFT);
    }

    /** Kiểm tra dữ liệu nhân sự theo CHECK của CSDL. Trả thông điệp lỗi ('' nếu hợp lệ). */
    public static function validate(array $d, ?string $exceptId = null): string
    {
        if (trim((string)($d['hoTen'] ?? '')) === '') {
            return 'Vui lòng nhập họ tên nhân viên.';
        }
        $sdt = trim((string)($d['soDienThoai'] ?? ''));
        if (!preg_match('/^[0-9]{9,15}$/', $sdt)) {
            return 'Số điện thoại phải gồm 9–15 chữ số.';
        }
        $email = trim((string)($d['email'] ?? ''));
        if ($email !== '' && !filter_var($email, FILTER_VALIDATE_EMAIL)) {
            return 'Email không hợp lệ.';
        }
        $vaiTro = (string)($d['vaiTro'] ?? '');
        if (!in_array($vaiTro, self::ROLES, true)) {
            return 'Vai trò không hợp lệ.';
        }
        $maKho = trim((string)($d['maKho'] ?? ''));
        $needKho = in_array($vaiTro, self::ROLES_NEED_KHO, true);
        if ($needKho && $maKho === '') {
            return 'Quản lý kho / Nhân viên kho phải được gán kho làm việc.';
        }
        if (!$needKho && $maKho !== '') {
            return 'Chỉ Quản lý kho / Nhân viên kho mới được gán kho cố định.';
        }
        if ($maKho !== '' && !static::one("SELECT maKho FROM Kho WHERE maKho = ? AND trangThai = 'Đang hoạt động'", [$maKho])) {
            return 'Kho ' . $maKho . ' không tồn tại hoặc đã ngừng hoạt động.';
        }

        $sql = 'SELECT COUNT(*) AS c FROM NhanVien WHERE soDienThoai = ?';
        $params = [$sdt];
        if ($exceptId !== null) {
            $sql .= ' AND maNhanVien <> ?';
            $params[] = $exceptId;
        }
        if ((int)(static::one($sql, $params)['c'] ?? 0) > 0) {
            return 'Số điện thoại đã được dùng cho nhân viên khác.';
        }
        if ($email !== '') {
            $sql = 'SELECT COUNT(*) AS c FROM NhanVien WHERE email = ?';
            $params = [$email];
            if ($exceptId !== null) {
                $sql .= ' AND maNhanVien <> ?';
                $params[] = $exceptId;
            }
            if ((int)(static::one($sql, $params)['c'] ?? 0) > 0) {
                return 'Email đã được dùng cho nhân viên khác.';
            }
        }
        return '';
    }

    /** Tạo nhân viên mới. Trả mã nhân viên. */
    public static function create(array $d): string
    {
        $email = trim((string)($d['email'] ?? ''));
        $maKho = trim((string)($d['maKho'] ?? ''));
        $chucVu = trim((string)($d['chucVu'] ?? ''));

        return static::transaction(function () use ($d, $email, $maKho, $chucVu) {
            $id = self::nextCode();
            static::exec(
                'INSERT INTO NhanVien (maNhanVien, hoTen, soDienThoai, email, chucVu, vaiTro, trangThai, maKho)
                 VALUES (?, ?, ?, ?, ?, ?, ?, ?)',
                [
                    $id,
                    trim((string)$d['hoTen']),
                    trim((string)$d['soDienThoai']),
                    $email !== '' ? $email : null,
                    $chucVu !== '' ? $chucVu : (string)$d['vaiTro'],
                    (string)$d['vaiTro'],
                    self::STATUS_WORKING,
                    $maKho !== '' ? $maKho : null,
                ]
            );
            return $id;
        });
    }

    /** Cập nhật nhân sự (họ tên, điện thoại, email, chức vụ, vai trò, trạng thái, kho). */
    public static function update(string $id, array $d): void
    {
        $email = trim((string)($d['email'] ?? ''));
        $maKho = trim((string)($d['maKho'] ?? ''));
        $chucVu = trim((string)($d['chucVu'] ?? ''));

        static::exec(
            'UPDATE NhanVien SET hoTen = ?, soDienThoai = ?, email = ?, chucVu = ?, vaiTro = ?, trangThai = ?, maKho = ?
             WHERE maNhanVien = ?',
            [
                trim((string)$d['hoTen']),
                trim((string)$d['soDienThoai']),
                $email !== '' ? $email : null,
                $chucVu !== '' ? $chucVu : (string)$d['vaiTro'],
                (string)$d['vaiTro'],
                (string)($d['trangThai'] ?? self::STATUS_WORKING),
                $maKho !== '' ? $maKho : null,
                $id,
            ]
        );
    }

    /** Số Quản trị viên đang làm việc (trừ $exceptId) — chặn hạ quyền admin cuối cùng. */
    public static function activeAdminCount(?string $exceptId = null): int
    {
        $sql = "SELECT COUNT(*) AS c FROM NhanVien WHERE vaiTro = 'Quản trị viên' AND trangThai = 'Đang làm việc'";
        $params = [];
        if ($exceptId !== null) {
            $sql .= ' AND maNhanVien <> ?';
            $params[] = $exceptId;
        }
        return (int)(static::one($sql, $params)['c'] ?? 0);
    }
}

