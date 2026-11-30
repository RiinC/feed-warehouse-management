<?php
namespace App\Controllers;

use App\Models\TaiKhoan;
use Core\Auth;

/**
 * CaNhanController — trang cá nhân của người đang đăng nhập (mọi vai trò).
 *
 *   GET  ca-nhan                  xem thông tin cá nhân + đổi mật khẩu
 *   POST ca-nhan/cap-nhat         cập nhật họ tên / số điện thoại / email
 *   POST ca-nhan/doi-mat-khau     đổi mật khẩu (phải nhập đúng mật khẩu hiện tại)
 */
class CaNhanController extends Controller
{
    /** GET ca-nhan */
    public function index(): void
    {
        $profile = TaiKhoan::findByStaff(Auth::staffId());
        if (!$profile) {
            $this->flash('error', 'Tài khoản của bạn chưa gắn với nhân viên nào. Vui lòng liên hệ quản trị viên.');
            $this->redirect('dashboard');
            return;
        }

        $this->render('ca-nhan/index', [
            'profile' => $profile,
            'error'   => '',
            'ok'      => '',
            'old'     => [
                'hoTen'       => (string)$profile['hoTen'],
                'soDienThoai' => (string)$profile['soDienThoai'],
                'email'       => (string)($profile['email'] ?? ''),
            ],
        ], [
            'title'      => 'Trang cá nhân',
            'module'     => 'ca-nhan',
            'breadcrumb' => [['Trang cá nhân', null]],
        ]);
    }

    /** POST ca-nhan/cap-nhat — cập nhật thông tin liên hệ. */
    public function update(): void
    {
        $old = [
            'hoTen'       => trim((string)$this->postString('hoTen')),
            'soDienThoai' => trim((string)$this->postString('soDienThoai')),
            'email'       => trim((string)$this->postString('email')),
        ];

        try {
            TaiKhoan::updateOwnContact(Auth::staffId(), $old);
            $this->flash('success', 'Đã cập nhật thông tin cá nhân.');
        } catch (\Throwable $ex) {
            $this->flash('error', $ex instanceof \RuntimeException ? $ex->getMessage() : 'Không thể cập nhật thông tin.');
        }

        $this->redirect('ca-nhan');
    }

    /** POST ca-nhan/doi-mat-khau — tự đổi mật khẩu. */
    public function changePassword(): void
    {
        $current = (string)$this->postString('matKhauHienTai');
        $new     = (string)$this->postString('matKhauMoi');
        $confirm = (string)$this->postString('matKhauMoi2');

        if ($new !== $confirm) {
            $this->flash('error', 'Xác nhận mật khẩu mới không khớp.');
            $this->redirect('ca-nhan');
            return;
        }

        try {
            $profile = TaiKhoan::findByStaff(Auth::staffId());
            if (!$profile) {
                throw new \RuntimeException('Không tìm thấy tài khoản của bạn.');
            }
            TaiKhoan::changeOwnPassword((string)$profile['maTaiKhoan'], $current, $new);
            $this->flash('success', 'Đã đổi mật khẩu. Hãy dùng mật khẩu mới cho lần đăng nhập sau.');
        } catch (\Throwable $ex) {
            $this->flash('error', $ex instanceof \RuntimeException ? $ex->getMessage() : 'Không thể đổi mật khẩu.');
        }

        $this->redirect('ca-nhan');
    }
}
