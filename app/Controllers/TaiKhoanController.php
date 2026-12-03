<?php
namespace App\Controllers;

use App\Models\DanhMuc;
use App\Models\NhanVien;
use App\Models\PhanCongKho;
use App\Models\TaiKhoan;
use Core\Auth;
use Core\Request;

/**
 * TaiKhoanController — module "tai-khoan".
 * - GET tai-khoan                  : trang quản trị tài khoản (đang hoàn thiện)
 * - GET tai-khoan/phancong         : danh sách + form phân công QC–kho (D-19)
 * - POST tai-khoan/phancong/save   : gán/kích hoạt phân công
 * - POST tai-khoan/phancong/end    : kết thúc phân công
 * - POST tai-khoan/kho-lam-viec    : QC chọn kho làm việc trong phiên
 */
class TaiKhoanController extends Controller
{
    /** GET tai-khoan — danh sách tài khoản (tìm kiếm, lọc vai trò/trạng thái, phân trang). */
    public function index(): void
    {
        $filters = [
            'q'         => trim((string)Request::get('q', '')),
            'vaiTro'    => trim((string)Request::get('vaiTro', '')),
            'maKho'     => trim((string)Request::get('maKho', '')),
            'trangThai' => trim((string)Request::get('trangThai', '')),
        ];
        $page = max(1, (int)Request::get('page', 1));
        $per  = max(1, (int)config('per_page', 10));

        $rows = [];
        $total = 0;
        try {
            [$rows, $total] = TaiKhoan::search($filters, $page, $per);
        } catch (\Throwable $ex) {
            $this->flash('error', 'Không thể tải danh sách tài khoản.');
        }

        $actions = can('tai-khoan', 'create')
            ? '<a class="btn btn-primary" href="' . e(route('tai-khoan/create')) . '">' . icon('plus', 16) . ' Cấp tài khoản</a>'
              . ' <a class="btn btn-ghost" href="' . e(route('tai-khoan/nhanvien')) . '">' . icon('users', 16) . ' Quản lý nhân sự</a>'
            : '';

        $this->render('tai-khoan/index', [
            'rows'    => $rows,
            'total'   => $total,
            'page'    => $page,
            'per'     => $per,
            'filters' => $filters,
            'vaiTroOptions' => NhanVien::roleOptions(),
            'khoOptions'    => DanhMuc::kho(),
        ], [
            'title'      => 'Quản lý tài khoản',
            'module'     => 'tai-khoan',
            'breadcrumb' => [['Tài khoản', null]],
            'actions'    => $actions,
        ]);
    }

    /** GET tai-khoan/create — form cấp tài khoản cho nhân viên chưa có tài khoản. */
    public function create(): void
    {
        $this->renderFormAccount(null, TaiKhoan::staffWithoutAccount(), '', [
            'tenDangNhap' => '',
            'maNhanVien'  => '',
        ], 'Cấp tài khoản mới', 'tai-khoan/store');
    }

    /** POST tai-khoan/store */
    public function store(): void
    {
        $old = [
            'tenDangNhap' => trim($this->postString('tenDangNhap')),
            'maNhanVien'  => trim($this->postString('maNhanVien')),
        ];
        $password = (string)$this->postString('matKhau');
        $confirm  = (string)$this->postString('matKhau2');

        $error = $this->validateAccountInput($old['tenDangNhap'], $password, $confirm, null);
        if ($error === '') {
            $staff = null;
            foreach (TaiKhoan::staffWithoutAccount() as $s) {
                if ((string)$s['maNhanVien'] === $old['maNhanVien']) {
                    $staff = $s;
                    break;
                }
            }
            if (!$staff) {
                $error = 'Nhân viên đã có tài khoản hoặc không còn làm việc.';
            }
        }

        if ($error !== '') {
            $this->renderFormAccount(null, TaiKhoan::staffWithoutAccount(), $error, $old, 'Cấp tài khoản mới', 'tai-khoan/store');
            return;
        }

        try {
            TaiKhoan::createFor($old['maNhanVien'], $old['tenDangNhap'], $password);
        } catch (\Throwable $ex) {
            $this->renderFormAccount(null, TaiKhoan::staffWithoutAccount(),
                $ex instanceof \RuntimeException ? $ex->getMessage() : 'Không thể tạo tài khoản.', $old,
                'Cấp tài khoản mới', 'tai-khoan/store');
            return;
        }

        $this->flash('success', 'Đã cấp tài khoản ' . $old['tenDangNhap'] . ' cho nhân viên ' . $old['maNhanVien'] . '.');
        $this->redirect('tai-khoan');
    }

    /** GET tai-khoan/edit — sửa tên đăng nhập / đặt lại mật khẩu / khóa tài khoản. */
    public function edit(): void
    {
        $id = Request::get('id', '');
        $id = is_scalar($id) ? trim((string)$id) : '';
        $account = TaiKhoan::find($id);
        if (!$account) {
            $this->flash('error', 'Không tìm thấy tài khoản cần sửa.');
            $this->redirect('tai-khoan');
            return;
        }
        $this->renderFormAccount($account, [], '', ['tenDangNhap' => (string)$account['tenDangNhap'], 'maNhanVien' => (string)$account['maNhanVien']],
            'Sửa tài khoản ' . $account['tenDangNhap'], 'tai-khoan/update');
    }

    /** POST tai-khoan/update — đổi tên đăng nhập. */
    public function update(): void
    {
        $id = trim($this->postString('maTaiKhoan'));
        $account = TaiKhoan::find($id);
        if (!$account) {
            $this->flash('error', 'Không tìm thấy tài khoản cần sửa.');
            $this->redirect('tai-khoan');
            return;
        }

        $username = trim($this->postString('tenDangNhap'));
        $error = $this->validateUsername($username, $id);
        if ($error !== '') {
            $this->renderFormAccount($account, [], $error,
                ['tenDangNhap' => $username, 'maNhanVien' => (string)$account['maNhanVien']],
                'Sửa tài khoản ' . $account['tenDangNhap'], 'tai-khoan/update');
            return;
        }

        TaiKhoan::updateUsername($id, $username);
        $this->flash('success', 'Đã đổi tên đăng nhập thành ' . $username . '.');
        $this->redirect('tai-khoan');
    }

    /** POST tai-khoan/reset-password — đặt lại mật khẩu. */
    public function resetPassword(): void
    {
        $id = trim($this->postString('maTaiKhoan'));
        $account = TaiKhoan::find($id);
        if (!$account) {
            $this->flash('error', 'Không tìm thấy tài khoản.');
            $this->redirect('tai-khoan');
            return;
        }

        $p1 = (string)$this->postString('matKhau');
        $p2 = (string)$this->postString('matKhau2');
        $error = $this->validatePassword($p1, $p2);
        if ($error !== '') {
            $this->renderFormAccount($account, [], $error,
                ['tenDangNhap' => (string)$account['tenDangNhap'], 'maNhanVien' => (string)$account['maNhanVien']],
                'Sửa tài khoản ' . $account['tenDangNhap'], 'tai-khoan/update');
            return;
        }

        TaiKhoan::resetPassword($id, $p1);
        $this->flash('success', 'Đã đặt lại mật khẩu cho tài khoản ' . $account['tenDangNhap'] . '.');
        $this->redirect('tai-khoan');
    }

    /** POST tai-khoan/toggle-status — khóa / mở khóa tài khoản. */
    public function toggleStatus(): void
    {
        $id = trim($this->postString('maTaiKhoan'));
        $account = TaiKhoan::find($id);
        if (!$account) {
            $this->flash('error', 'Không tìm thấy tài khoản.');
            $this->redirect('tai-khoan');
            return;
        }

        $me = (string)(Auth::user()['maTaiKhoan'] ?? '');
        $locking = (string)$account['trangThai'] === TaiKhoan::STATUS_ACTIVE;
        $target = $locking ? TaiKhoan::STATUS_LOCKED : TaiKhoan::STATUS_ACTIVE;

        try {
            if ($locking && $id === $me) {
                throw new \RuntimeException('Bạn không được khóa tài khoản đang đăng nhập.');
            }
            if ($locking && (string)$account['vaiTro'] === 'Quản trị viên' && TaiKhoan::activeAdminCount($id) === 0) {
                throw new \RuntimeException('Không được khóa tài khoản Quản trị viên đang hoạt động cuối cùng.');
            }
            TaiKhoan::setStatus($id, $target);
            $this->flash('success', $locking
                ? 'Đã khóa tài khoản ' . $account['tenDangNhap'] . '.'
                : 'Đã mở khóa tài khoản ' . $account['tenDangNhap'] . '.');
        } catch (\Throwable $ex) {
            $this->flash('error', $ex instanceof \RuntimeException ? $ex->getMessage() : 'Không thể đổi trạng thái tài khoản.');
        }

        $this->redirect('tai-khoan');
    }

    /* ------------------------------ Dùng chung ------------------------------ */

    private function validateUsername(string $username, ?string $exceptId): string
    {
        if (!preg_match('/^[a-z0-9._-]{3,50}$/', $username)) {
            return 'Tên đăng nhập 3–50 ký tự, chỉ gồm chữ thường, số và dấu . _ -';
        }
        if (TaiKhoan::usernameExists($username, $exceptId)) {
            return 'Tên đăng nhập "' . $username . '" đã được sử dụng.';
        }
        return '';
    }

    private function validatePassword(string $password, string $confirm): string
    {
        if (strlen($password) < 6) {
            return 'Mật khẩu phải có ít nhất 6 ký tự.';
        }
        if ($password !== $confirm) {
            return 'Xác nhận mật khẩu không khớp.';
        }
        return '';
    }

    private function validateAccountInput(string $username, string $password, string $confirm, ?string $exceptId): string
    {
        $error = $this->validateUsername($username, $exceptId);
        return $error !== '' ? $error : $this->validatePassword($password, $confirm);
    }

    private function renderFormAccount(?array $account, array $staff, string $error, array $old, string $title, string $action): void
    {
        $this->render('tai-khoan/form', [
            'account' => $account,
            'staff'   => $staff,
            'error'   => $error,
            'old'     => $old,
            'action'  => $action,
        ], [
            'title'      => $title,
            'module'     => 'tai-khoan',
            'breadcrumb' => [['Tài khoản', 'tai-khoan'], [$title, null]],
        ]);
    }

    /* ---------------------- Quản lý nhân sự & phân quyền (Batch 11) ---------------------- */

    /** GET tai-khoan/nhanvien — danh sách nhân sự (kèm kho, tài khoản) + form thêm nhân viên. */
    public function nhanvien(): void
    {
        $filters = [
            'q'         => trim((string)Request::get('q', '')),
            'vaiTro'    => trim((string)Request::get('vaiTro', '')),
            'maKho'     => trim((string)Request::get('maKho', '')),
            'trangThai' => trim((string)Request::get('trangThai', '')),
        ];
        $page = max(1, (int)Request::get('page', 1));
        $per  = max(1, (int)config('per_page', 10));

        $rows = [];
        $total = 0;
        try {
            [$rows, $total] = NhanVien::search($filters, $page, $per);
        } catch (\Throwable $ex) {
            $this->flash('error', 'Không thể tải danh sách nhân sự.');
        }

        $this->render('tai-khoan/nhanvien', [
            'rows'      => $rows,
            'total'     => $total,
            'page'      => $page,
            'per'       => $per,
            'filters'   => $filters,
            'vaiTroOptions' => NhanVien::roleOptions(),
            'khoOptions'    => DanhMuc::kho(),
            'error'     => '',
            'old'       => ['hoTen' => '', 'soDienThoai' => '', 'email' => '', 'chucVu' => '', 'vaiTro' => '', 'maKho' => '', 'taoTaiKhoan' => '1', 'tenDangNhap' => '', 'matKhau' => ''],
        ], [
            'title'      => 'Quản lý nhân sự',
            'module'     => 'tai-khoan',
            'breadcrumb' => [['Tài khoản', 'tai-khoan'], ['Nhân sự', null]],
        ]);
    }

    /** POST tai-khoan/nhanvien/store — thêm nhân viên (tùy chọn cấp tài khoản ngay). */
    public function storeNhanVien(): void
    {
        $old = [
            'hoTen'       => trim($this->postString('hoTen')),
            'soDienThoai' => trim($this->postString('soDienThoai')),
            'email'       => trim($this->postString('email')),
            'chucVu'      => trim($this->postString('chucVu')),
            'vaiTro'      => trim($this->postString('vaiTro')),
            'maKho'       => trim($this->postString('maKho')),
            'taoTaiKhoan' => $this->postString('taoTaiKhoan') === '1' ? '1' : '0',
            'tenDangNhap' => trim($this->postString('tenDangNhap')),
            'matKhau'     => (string)$this->postString('matKhau'),
        ];

        $error = NhanVien::validate($old);
        if ($error === '' && $old['taoTaiKhoan'] === '1') {
            $error = $this->validateUsername($old['tenDangNhap'], null);
            if ($error === '') {
                $error = $this->validatePassword($old['matKhau'], $old['matKhau']);
            }
        }

        if ($error !== '') {
            $this->renderStaffForm($error, $old);
            return;
        }

        try {
            $maNhanVien = NhanVien::create($old);
            $msg = 'Đã thêm nhân viên ' . $maNhanVien . ' (' . $old['hoTen'] . ').';
            if ($old['taoTaiKhoan'] === '1') {
                TaiKhoan::createFor($maNhanVien, $old['tenDangNhap'], $old['matKhau']);
                $msg .= ' Đã cấp tài khoản ' . $old['tenDangNhap'] . '.';
            }
            $this->flash('success', $msg);
        } catch (\Throwable $ex) {
            $this->renderStaffForm($ex instanceof \RuntimeException ? $ex->getMessage() : 'Không thể thêm nhân viên.', $old);
            return;
        }

        $this->redirect('tai-khoan/nhanvien');
    }

    private function renderStaffForm(string $error, array $old): void
    {
        $this->render('tai-khoan/nhanvien', [
            'rows'      => [],
            'total'     => 0,
            'page'      => 1,
            'per'       => (int)config('per_page', 10),
            'filters'   => ['q' => '', 'vaiTro' => '', 'maKho' => '', 'trangThai' => ''],
            'vaiTroOptions' => NhanVien::roleOptions(),
            'khoOptions'    => DanhMuc::kho(),
            'error'     => $error,
            'old'       => $old,
        ], [
            'title'      => 'Quản lý nhân sự',
            'module'     => 'tai-khoan',
            'breadcrumb' => [['Tài khoản', 'tai-khoan'], ['Nhân sự', null]],
        ]);
    }

    /** GET tai-khoan/nhanvien/edit — sửa vai trò / kho / trạng thái nhân sự. */
    public function editNhanVien(): void
    {
        $id = Request::get('id', '');
        $id = is_scalar($id) ? trim((string)$id) : '';
        $staff = NhanVien::find($id);
        if (!$staff) {
            $this->flash('error', 'Không tìm thấy nhân viên.');
            $this->redirect('tai-khoan/nhanvien');
            return;
        }

        $this->render('tai-khoan/nhanvien-form', [
            'staff'         => $staff,
            'khoOptions'    => DanhMuc::kho(),
            'vaiTroOptions' => array_combine(NhanVien::ROLES, NhanVien::ROLES),
            'error'         => '',
            'old'           => [
                'hoTen' => (string)$staff['hoTen'], 'soDienThoai' => (string)$staff['soDienThoai'],
                'email' => (string)($staff['email'] ?? ''), 'chucVu' => (string)$staff['chucVu'],
                'vaiTro' => (string)$staff['vaiTro'], 'maKho' => (string)($staff['maKho'] ?? ''),
                'trangThai' => (string)$staff['trangThai'],
            ],
        ], [
            'title'      => 'Sửa nhân sự ' . $staff['maNhanVien'],
            'module'     => 'tai-khoan',
            'breadcrumb' => [['Tài khoản', 'tai-khoan'], ['Nhân sự', 'tai-khoan/nhanvien'], ['Sửa nhân sự', null]],
        ]);
    }

    /** POST tai-khoan/nhanvien/update — lưu vai trò / kho / trạng thái. */
    public function updateNhanVien(): void
    {
        $id = trim($this->postString('maNhanVien'));
        $staff = NhanVien::find($id);
        if (!$staff) {
            $this->flash('error', 'Không tìm thấy nhân viên.');
            $this->redirect('tai-khoan/nhanvien');
            return;
        }

        $old = [
            'hoTen'       => trim($this->postString('hoTen')),
            'soDienThoai' => trim($this->postString('soDienThoai')),
            'email'       => trim($this->postString('email')),
            'chucVu'      => trim($this->postString('chucVu')),
            'vaiTro'      => trim($this->postString('vaiTro')),
            'maKho'       => trim($this->postString('maKho')),
            'trangThai'   => trim($this->postString('trangThai')) ?: NhanVien::STATUS_WORKING,
        ];

        $error = NhanVien::validate($old, $id);
        if ($error === '') {
            if ($id === (string)Auth::staffId() && $old['vaiTro'] !== (string)$staff['vaiTro']) {
                $error = 'Bạn không được tự đổi vai trò của chính mình.';
            } elseif ($staff['vaiTro'] === 'Quản trị viên' && $old['vaiTro'] !== 'Quản trị viên'
                && NhanVien::activeAdminCount($id) === 0) {
                $error = 'Không được hạ quyền Quản trị viên đang làm việc cuối cùng.';
            }
        }

        if ($error !== '') {
            $this->render('tai-khoan/nhanvien-form', [
                'staff'         => $staff,
                'khoOptions'    => DanhMuc::kho(),
                'vaiTroOptions' => array_combine(NhanVien::ROLES, NhanVien::ROLES),
                'error'         => $error,
                'old'           => $old,
            ], [
                'title'      => 'Sửa nhân sự ' . $staff['maNhanVien'],
                'module'     => 'tai-khoan',
                'breadcrumb' => [['Tài khoản', 'tai-khoan'], ['Nhân sự', 'tai-khoan/nhanvien'], ['Sửa nhân sự', null]],
            ]);
            return;
        }

        NhanVien::update($id, $old);
        $this->flash('success', 'Đã cập nhật nhân sự ' . $id . ' (vai trò: ' . $old['vaiTro']
            . ($old['maKho'] !== '' ? ', kho ' . $old['maKho'] : '') . ').');
        $this->redirect('tai-khoan/nhanvien');
    }

    /** GET tai-khoan/phanquyen — ma trận phân quyền (chỉ đọc) + hướng dẫn. */
    public function phanquyen(): void
    {
        $this->render('tai-khoan/phanquyen', [
            'matrix'     => \Core\Permission::matrix(),
            'roleLabel'  => ROLE_LABELS,
            'roleFromDb' => ROLE_FROM_DB,
        ], [
            'title'      => 'Phân quyền hệ thống',
            'module'     => 'tai-khoan',
            'breadcrumb' => [['Tài khoản', 'tai-khoan'], ['Phân quyền', null]],
        ]);
    }

    /** Danh sách phân công QC–kho + form gán. Quản lý kho chỉ thấy kho mình. */
    public function phancong(): void
    {
        $scope = $this->assignmentScope();

        $this->render('tai-khoan/phancong', [
            'rows'      => PhanCongKho::listAll($scope),
            'staff'     => PhanCongKho::assignableStaff(null),
            'kho'       => PhanCongKho::assignableKho($scope),
            'scope'     => $scope,
            'old'       => ['maNhanVien' => '', 'maKho' => '', 'tuNgay' => '', 'denNgay' => ''],
            'error'     => '',
        ], [
            'title'      => 'Phân công nhân viên QC theo kho',
            'module'     => 'tai-khoan',
            'breadcrumb' => [['Tài khoản', null], ['Phân công kho', null]],
        ]);
    }

    /** Lưu phân công QC–kho. */
    public function savePhanCong(): void
    {
        $scope = $this->assignmentScope();
        $old = [
            'maNhanVien' => $this->postString('maNhanVien'),
            'maKho'      => $this->postString('maKho'),
            'tuNgay'     => $this->postString('tuNgay'),
            'denNgay'    => $this->postString('denNgay'),
        ];

        try {
            PhanCongKho::assign($old['maNhanVien'], $old['maKho'], $old['tuNgay'], $old['denNgay'], $scope);
        } catch (\Throwable $ex) {
            $this->render('tai-khoan/phancong', [
                'rows'  => PhanCongKho::listAll($scope),
                'staff' => PhanCongKho::assignableStaff(null),
                'kho'   => PhanCongKho::assignableKho($scope),
                'scope' => $scope,
                'old'   => $old,
                'error' => $ex instanceof \RuntimeException ? $ex->getMessage() : 'Không thể lưu phân công.',
            ], [
                'title'      => 'Phân công nhân viên QC theo kho',
                'module'     => 'tai-khoan',
                'breadcrumb' => [['Tài khoản', null], ['Phân công kho', null]],
            ]);
            return;
        }

        $this->flash('success', 'Đã phân công nhân viên ' . $old['maNhanVien'] . ' vào kho ' . $old['maKho'] . '.');
        $this->redirect('tai-khoan/phancong');
    }

    /** Kết thúc phân công (giữ lịch sử). */
    public function endPhanCong(): void
    {
        $id = (int)Request::post('maPhanCong', 0);
        try {
            PhanCongKho::end($id, $this->assignmentScope());
            $this->flash('success', 'Đã kết thúc phân công #' . $id . '.');
        } catch (\Throwable $ex) {
            $this->flash('error', $ex instanceof \RuntimeException ? $ex->getMessage() : 'Không thể kết thúc phân công.');
        }
        $this->redirect('tai-khoan/phancong');
    }

    /** QC chọn kho làm việc trong phiên (chỉ kho đã được phân công). */
    public function chonKhoLamViec(): void
    {
        $maKho = $this->postString('maKho');
        try {
            PhanCongKho::setWorkingKho($maKho);
            $this->flash('success', $maKho === '' ? 'Đã bỏ chọn kho làm việc.' : 'Đã chọn kho làm việc ' . $maKho . '.');
        } catch (\Throwable $ex) {
            $this->flash('error', $ex instanceof \RuntimeException ? $ex->getMessage() : 'Không thể chọn kho làm việc.');
        }
        $this->redirect('dashboard');
    }

    /** Phạm vi phân công của người thao tác: '' = Quản trị viên (toàn bộ), mã kho = Quản lý kho. */
    private function assignmentScope(): ?string
    {
        $role = current_role();
        if ($role === ROLE_ADMIN) {
            return '';
        }
        if ($role === ROLE_MANAGER) {
            $scope = (string)($this->warehouseScope() ?? '');
            return $scope === '' ? '-1' : $scope;
        }
        return '-1';
    }
}

