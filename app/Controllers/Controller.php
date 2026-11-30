<?php
namespace App\Controllers;

use App\Models\NhanVien;
use App\Models\PhanCongKho;
use App\Models\PhamViKho;
use App\Models\ThongBao;
use Core\Auth;
use Core\Menu;

/** Controller cơ sở: dữ liệu chung cho layout + phạm vi kho của người đang đăng nhập. */
abstract class Controller extends \Core\Controller
{
    protected function sharedData(): array
    {
        if (!Auth::check()) {
            return ['menuTree' => [], 'unread' => 0, 'recentNotifications' => []];
        }
        $id = Auth::staffId();
        $data = [
            'menuTree'            => Menu::tree(),
            'unread'              => ThongBao::unreadCount($id),
            'recentNotifications' => ThongBao::recent($id, 8),
        ];

        // D-19: QC được phân công nhiều kho có thể chọn kho làm việc trên thanh tiêu đề
        if (Auth::role() === ROLE_INVENTORY) {
            $data['khoLamViecOptions'] = array_values(array_filter(
                PhanCongKho::byStaff($id),
                static fn($r) => (string)($r['trangThai'] ?? '') === PhanCongKho::TT_ACTIVE
            ));
            $data['khoLamViec'] = PhamViKho::maKho();
        }

        return $data;
    }

    /**
     * Phạm vi kho của người dùng: null = không giới hạn (Quản trị viên, Ban giám đốc);
     * chuỗi rỗng = tài khoản chưa được phân công kho; còn lại là mã kho đang làm việc.
     * Quản lý/Nhân viên kho: NhanVien.maKho; Nhân viên QC: bảng PhanCongKho (+ kho chọn trong phiên).
     */
    protected function warehouseScope(): ?string
    {
        if (!Auth::check()) {
            return '';
        }
        if (in_array(Auth::role(), [ROLE_ADMIN, ROLE_DIRECTOR], true)) {
            return null;
        }
        return PhamViKho::maKho();
    }

    /** Trả trang 403 thật (không chỉ ẩn nút). $message: lý do nghiệp vụ hiển thị cho người dùng. */
    protected function forbidden(string $message = ''): void
    {
        (new ErrorController())->show(403, $message);
    }
}

