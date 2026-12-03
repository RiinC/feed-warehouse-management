<?php
namespace Core;

/**
 * Phân quyền theo vai trò. Ma trận quyền: config/permissions.php (module -> hành động -> các vai trò được phép).
 * Quản trị viên luôn được phép mọi thao tác. Quyền của từng route khai báo ở routes/web.php.
 */
final class Permission
{
    public static function matrix(): array
    {
        static $matrix = null;
        return $matrix ??= require ROOT_PATH . '/config/permissions.php';
    }

    public static function can(string $module, string $action = 'view'): bool
    {
        $role = Auth::role();
        if ($role === '') {
            return false;
        }
        if ($role === ROLE_ADMIN) {
            // G-6/Q-C7: admin chỉ XEM dữ liệu nghiệp vụ (không tham gia giao dịch kho).
            if (in_array($action, ['view', 'inventory', 'history'], true)) {
                return true;
            }
            // Chức năng quản trị hệ thống (quản lý tài khoản, chỉ định kho nhận...) phải
            // được cấp riêng cho ROLE_ADMIN trong ma trận — không mặc định.
            return in_array($role, self::matrix()[$module][$action] ?? [], true);
        }
        return in_array($role, self::matrix()[$module][$action] ?? [], true);
    }

    /** Vai trò hiện tại có được mở route (GET) này không? Route không tồn tại -> false; route công khai -> true. */
    public static function canRoute(string $path): bool
    {
        $perm = Router::instance()->permissionFor($path);
        if ($perm === null) {
            return false;
        }
        return $perm['module'] === null ? true : self::can($perm['module'], $perm['action']);
    }
}
