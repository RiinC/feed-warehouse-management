<?php
namespace App\Models;

use Core\Model;

/**
 * Bảng TaiKhoan (maTaiKhoan, tenDangNhap, matKhau, trangThai, ngayTao, lanDangNhapCuoi, maNhanVien)
 * kết hợp NhanVien (maNhanVien, hoTen, vaiTro, trangThai, maKho).
 */
class TaiKhoan extends Model
{
    /** Tài khoản + thông tin nhân viên theo tên đăng nhập; null nếu không có. */
    public static function findForLogin(string $username): ?array
    {
        return static::one(
            'SELECT t.maTaiKhoan, t.tenDangNhap, t.matKhau, t.trangThai AS trangThaiTaiKhoan,
                    n.maNhanVien, n.hoTen, n.vaiTro, n.trangThai AS trangThaiNhanVien, n.maKho
             FROM TaiKhoan t
             JOIN NhanVien n ON n.maNhanVien = t.maNhanVien
             WHERE t.tenDangNhap = ?',
            [$username]
        );
    }

    public static function touchLastLogin(string $maTaiKhoan): void
    {
        static::exec('UPDATE TaiKhoan SET lanDangNhapCuoi = NOW() WHERE maTaiKhoan = ?', [$maTaiKhoan]);
    }

    public const STATUS_ACTIVE = 'Đang hoạt động';
    public const STATUS_LOCKED = 'Đã khóa';

    /** Danh sách tài khoản + nhân viên, có lọc và phân trang. Trả [rows, total]. */
    public static function search(array $f, int $page, int $perPage): array
    {
        $where = ['1 = 1'];
        $params = [];

        $q = trim((string)($f['q'] ?? ''));
        if ($q !== '') {
            $like = '%' . $q . '%';
            $where[] = '(t.tenDangNhap LIKE ? OR n.hoTen LIKE ? OR n.maNhanVien LIKE ?)';
            array_push($params, $like, $like, $like);
        }

        $vaiTro = trim((string)($f['vaiTro'] ?? ''));
        if ($vaiTro !== '' && in_array($vaiTro, NhanVien::ROLES, true)) {
            $where[] = 'n.vaiTro = ?';
            $params[] = $vaiTro;
        }

        $maKho = trim((string)($f['maKho'] ?? ''));
        if ($maKho !== '') {
            $where[] = 'n.maKho = ?';
            $params[] = $maKho;
        }

        $trangThai = trim((string)($f['trangThai'] ?? ''));
        if (in_array($trangThai, [self::STATUS_ACTIVE, self::STATUS_LOCKED], true)) {
            $where[] = 't.trangThai = ?';
            $params[] = $trangThai;
        }

        $from = ' FROM TaiKhoan t
                  JOIN NhanVien n ON n.maNhanVien = t.maNhanVien
                  LEFT JOIN Kho k ON k.maKho = n.maKho';
        $whereSql = implode(' AND ', $where);

        $total = (int)(static::one('SELECT COUNT(*) AS c' . $from . ' WHERE ' . $whereSql, $params)['c'] ?? 0);
        $rows = static::all(
            'SELECT t.maTaiKhoan, t.tenDangNhap, t.trangThai, t.ngayTao, t.lanDangNhapCuoi,
                    n.maNhanVien, n.hoTen, n.vaiTro, n.maKho, k.tenKho
             ' . $from . ' WHERE ' . $whereSql . '
             ORDER BY (t.trangThai = \'' . self::STATUS_ACTIVE . '\') DESC, n.vaiTro, t.tenDangNhap
             LIMIT ? OFFSET ?',
            array_merge($params, [$perPage, max(0, ($page - 1) * $perPage)])
        );

        return [$rows, $total];
    }

    /** Một tài khoản theo khóa chính (dạng TK######). */
    public static function find(string $id): ?array
    {
        return static::one(
            'SELECT t.*, n.hoTen, n.vaiTro, n.maKho, n.trangThai AS trangThaiNhanVien
             FROM TaiKhoan t JOIN NhanVien n ON n.maNhanVien = t.maNhanVien
             WHERE t.maTaiKhoan = ?',
            [$id]
        );
    }

    /** Nhân viên đang làm việc nhưng chưa có tài khoản. */
    public static function staffWithoutAccount(): array
    {
        return static::all(
            "SELECT n.maNhanVien, n.hoTen, n.vaiTro, n.maKho
             FROM NhanVien n
             WHERE n.trangThai = 'Đang làm việc'
               AND NOT EXISTS (SELECT 1 FROM TaiKhoan t WHERE t.maNhanVien = n.maNhanVien)
             ORDER BY n.vaiTro, n.hoTen"
        );
    }

    /** Tên đăng nhập đã tồn tại? ($exceptId: bỏ qua chính tài khoản đang sửa). */
    public static function usernameExists(string $username, ?string $exceptId = null): bool
    {
        $sql = 'SELECT COUNT(*) AS c FROM TaiKhoan WHERE tenDangNhap = ?';
        $params = [$username];
        if ($exceptId !== null) {
            $sql .= ' AND maTaiKhoan <> ?';
            $params[] = $exceptId;
        }
        return (int)(static::one($sql, $params)['c'] ?? 0) > 0;
    }

    /** Số tài khoản Quản trị viên đang hoạt động (trừ $exceptId nếu có). */
    public static function activeAdminCount(?string $exceptId = null): int
    {
        $sql = "SELECT COUNT(*) AS c
                FROM TaiKhoan t JOIN NhanVien n ON n.maNhanVien = t.maNhanVien
                WHERE t.trangThai = ? AND n.vaiTro = 'Quản trị viên'";
        $params = [self::STATUS_ACTIVE];
        if ($exceptId !== null) {
            $sql .= ' AND t.maTaiKhoan <> ?';
            $params[] = $exceptId;
        }
        return (int)(static::one($sql, $params)['c'] ?? 0);
    }

    /** Mã tài khoản kế tiếp dạng TK + 6 chữ số. */
    private static function nextCode(): string
    {
        $row = static::one("SELECT MAX(maTaiKhoan) AS m FROM TaiKhoan WHERE maTaiKhoan LIKE 'TK%'");
        $seq = !empty($row['m']) ? ((int)substr((string)$row['m'], 2)) + 1 : 1;
        return 'TK' . str_pad((string)$seq, 6, '0', STR_PAD_LEFT);
    }

    /** Tạo tài khoản cho một nhân viên. Trả mã tài khoản mới. */
    public static function createFor(string $maNhanVien, string $username, string $password): string
    {
        return static::transaction(function () use ($maNhanVien, $username, $password) {
            $id = self::nextCode();
            static::exec(
                'INSERT INTO TaiKhoan (maTaiKhoan, tenDangNhap, matKhau, trangThai, ngayTao, maNhanVien)
                 VALUES (?, ?, ?, ?, NOW(), ?)',
                [$id, $username, password_hash($password, PASSWORD_DEFAULT), self::STATUS_ACTIVE, $maNhanVien]
            );
            return $id;
        });
    }

    /** Đổi tên đăng nhập. */
    public static function updateUsername(string $id, string $username): void
    {
        static::exec('UPDATE TaiKhoan SET tenDangNhap = ? WHERE maTaiKhoan = ?', [$username, $id]);
    }

    /** Đặt lại mật khẩu (băm bằng password_hash). */
    public static function resetPassword(string $id, string $password): void
    {
        static::exec(
            'UPDATE TaiKhoan SET matKhau = ? WHERE maTaiKhoan = ?',
            [password_hash($password, PASSWORD_DEFAULT), $id]
        );
    }

    /** Khóa / mở khóa tài khoản. */
    public static function setStatus(string $id, string $status): void
    {
        if (!in_array($status, [self::STATUS_ACTIVE, self::STATUS_LOCKED], true)) {
            throw new \RuntimeException('Trạng thái tài khoản không hợp lệ.');
        }
        static::exec('UPDATE TaiKhoan SET trangThai = ? WHERE maTaiKhoan = ?', [$status, $id]);
    }

    /* ---------------------- Trang cá nhân (Batch 12) ---------------------- */

    /** Tài khoản theo mã nhân viên (kèm thông tin nhân sự + kho). */
    public static function findByStaff(string $maNhanVien): ?array
    {
        return static::one(
            'SELECT t.maTaiKhoan, t.tenDangNhap, t.matKhau, t.trangThai, t.ngayTao, t.lanDangNhapCuoi,
                    n.maNhanVien, n.hoTen, n.soDienThoai, n.email, n.chucVu, n.vaiTro, n.maKho,
                    k.tenKho
             FROM TaiKhoan t
             JOIN NhanVien n ON n.maNhanVien = t.maNhanVien
             LEFT JOIN Kho k ON k.maKho = n.maKho
             WHERE t.maNhanVien = ?',
            [$maNhanVien]
        );
    }

    /** Người dùng tự đổi mật khẩu: phải khớp mật khẩu hiện tại. */
    public static function changeOwnPassword(string $maTaiKhoan, string $current, string $new): void
    {
        if (strlen($new) < 6) {
            throw new \RuntimeException('Mật khẩu mới phải có ít nhất 6 ký tự.');
        }
        $row = static::one('SELECT matKhau FROM TaiKhoan WHERE maTaiKhoan = ?', [$maTaiKhoan]);
        if (!$row) {
            throw new \RuntimeException('Không tìm thấy tài khoản.');
        }
        if (!password_verify($current, (string)$row['matKhau'])) {
            throw new \RuntimeException('Mật khẩu hiện tại không đúng.');
        }
        if (password_verify($new, (string)$row['matKhau'])) {
            throw new \RuntimeException('Mật khẩu mới phải khác mật khẩu hiện tại.');
        }
        static::resetPassword($maTaiKhoan, $new);
    }

    /** Người dùng tự cập nhật thông tin liên hệ (họ tên, điện thoại, email). */
    public static function updateOwnContact(string $maNhanVien, array $d): void
    {
        $hoTen = trim((string)($d['hoTen'] ?? ''));
        $sdt = trim((string)($d['soDienThoai'] ?? ''));
        $email = trim((string)($d['email'] ?? ''));

        if ($hoTen === '' || mb_strlen($hoTen) > 60) {
            throw new \RuntimeException('Họ tên bắt buộc và tối đa 60 ký tự.');
        }
        if (!preg_match('/^[0-9]{9,15}$/', $sdt)) {
            throw new \RuntimeException('Số điện thoại phải gồm 9–15 chữ số.');
        }
        if ($email !== '' && !filter_var($email, FILTER_VALIDATE_EMAIL)) {
            throw new \RuntimeException('Email không hợp lệ.');
        }

        $dup = static::one(
            'SELECT COUNT(*) AS c FROM NhanVien WHERE soDienThoai = ? AND maNhanVien <> ?',
            [$sdt, $maNhanVien]
        );
        if ((int)($dup['c'] ?? 0) > 0) {
            throw new \RuntimeException('Số điện thoại đã được dùng cho nhân viên khác.');
        }
        if ($email !== '') {
            $dup = static::one(
                'SELECT COUNT(*) AS c FROM NhanVien WHERE email = ? AND maNhanVien <> ?',
                [$email, $maNhanVien]
            );
            if ((int)($dup['c'] ?? 0) > 0) {
                throw new \RuntimeException('Email đã được dùng cho nhân viên khác.');
            }
        }

        static::exec(
            'UPDATE NhanVien SET hoTen = ?, soDienThoai = ?, email = ? WHERE maNhanVien = ?',
            [$hoTen, $sdt, $email !== '' ? $email : null, $maNhanVien]
        );
    }
}
