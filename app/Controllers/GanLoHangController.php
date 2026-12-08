<?php
namespace App\Controllers;

use App\Models\KhuVuc;
use App\Models\LoHang;
use App\Models\LuuKho;
use App\Models\NhanVien;
use App\Models\ThongBao;
use App\Models\ViTriLuuTru;
use Core\Auth;
use Core\Request;

/** UC16 - Quản lý kho phân bổ vị trí; nhân viên kho xác nhận hàng đã được đưa tới vị trí. */
class GanLoHangController extends Controller
{
    /** Quản lý kho duyệt/phân bổ mọi kho; nhân viên chỉ xem trong kho được gán. */
    private function allocationScope(): ?string
    {
        return can('gan-lo-hang', 'assign') ? null : $this->warehouseScope();
    }

    public function index(): void
    {
        $scope = $this->allocationScope();
        if ($scope === '') {
            $this->flash('error', 'Tài khoản của bạn chưa được phân công kho.');
            $this->redirect('dashboard');
            return;
        }
        $f = ['q' => (string)Request::get('q')];
        $q = trim($f['q']);
        if ($q !== '' && can('gan-lo-hang', 'assign')) {
            foreach (LoHang::candidateOptions($scope) as $candidate) {
                if ((string)$candidate['maLoHang'] === $q) {
                    $this->redirect('gan-lo-hang/location?q=' . rawurlencode($q));
                    return;
                }
            }
            foreach (LoHang::candidateOptions(null) as $candidate) {
                    if ((string)$candidate['maLoHang'] === $q && $scope !== null
                    && (string)$candidate['maKho'] !== $scope) {
                    $this->flash('error', 'Lô hàng này không thuộc kho bạn phụ trách.');
                    $this->redirect('chat-luong/confirm-result');
                    return;
                }
            }
        }
        $page = max(1, Request::int('page', 1));
        $perPage = (int)config('per_page', 10);
        $hpage = max(1, Request::int('hpage', 1));
        [$rows, $total] = LoHang::candidates($f, $page, $perPage, $scope);
        [$history, $hTotal] = LuuKho::history($f, $hpage, 15, $scope);
        $this->render('gan-lo-hang/index', [
            'rows' => $rows, 'total' => $total, 'page' => $page, 'perPage' => $perPage,
            'history' => $history, 'hTotal' => $hTotal, 'hPage' => $hpage, 'hPerPage' => 15,
            'scope' => $scope,
        ], [
            'title'      => 'Phân bổ vị trí nhập kho',
            'module'     => 'gan-lo-hang',
            'breadcrumb' => [['Phân bổ vị trí nhập kho', null]],
        ]);
    }

    /** POST gan-lo-hang/select — chọn lô; lô từ QC được chọn tự động qua ?q=... */
    public function select(): void
    {
        $scope = $this->allocationScope();
        if (!can('gan-lo-hang', 'assign')) { $this->forbidden('Chỉ quản lý kho được phân bổ vị trí nhập.'); return; }
        $maLoHang = trim((string)Request::post('maLoHang'));
        $lot = null;
        foreach (LoHang::candidateOptions($scope) as $candidate) {
            if ((string)$candidate['maLoHang'] === $maLoHang) { $lot = $candidate; break; }
        }
        if (!$lot) {
            $this->flash('error', 'Lô không còn chờ phân bổ. Vui lòng tải lại danh sách.');
            $this->redirect('gan-lo-hang');
            return;
        }
        $_SESSION['gan_lo_hang_draft'] = [
            'maNhanVien' => (string)Auth::staffId(), 'maKho' => (string)$lot['maKho'],
            'maLoHang' => $maLoHang,
        ];
        $this->redirect('gan-lo-hang/location');
    }

    /** Bước phân bổ: lô và vị trí nguồn lấy sẵn từ tiếp nhận/QC. */
    public function location(): void
    {
        $scope = $this->allocationScope();
        if (!can('gan-lo-hang', 'assign')) { $this->forbidden('Chỉ quản lý kho được phân bổ vị trí nhập.'); return; }
        if ($scope === '') {
            $this->flash('error', 'Tài khoản của bạn chưa được phân công kho.');
            $this->redirect('dashboard');
            return;
        }
        $maLoHang = trim((string)Request::get('q'));
        if ($maLoHang !== '') {
            $lot = null;
            foreach (LoHang::candidateOptions($scope) as $candidate) {
                if ((string)$candidate['maLoHang'] === $maLoHang) { $lot = $candidate; break; }
            }
            if ($lot) {
                $_SESSION['gan_lo_hang_draft'] = [
                    'maNhanVien' => (string)Auth::staffId(), 'maKho' => (string)$lot['maKho'],
                    'maLoHang' => $maLoHang,
                ];
            }
        }
        $draft = $_SESSION['gan_lo_hang_draft'] ?? null;
        if (!is_array($draft) || (string)($draft['maNhanVien'] ?? '') !== (string)Auth::staffId()) {
            $this->flash('warning', 'Hãy chọn một lô hàng để phân bổ vị trí.');
            $this->redirect('gan-lo-hang');
            return;
        }
        $lot = null;
        foreach (LoHang::candidateOptions($scope) as $candidate) {
            if ((string)$candidate['maLoHang'] === (string)$draft['maLoHang']) { $lot = $candidate; break; }
        }
        if (!$lot) {
            unset($_SESSION['gan_lo_hang_draft']);
            $this->flash('error', 'Lô không còn chờ phân bổ. Vui lòng chọn lô khác.');
            $this->redirect('gan-lo-hang');
            return;
        }
        $areas = KhuVuc::options((string)$lot['maKho']);
        $allAreas = KhuVuc::optionsWithKho((string)$lot['maKho'], 'Lưu trữ chính');
        $allowedAreaCodes = array_fill_keys(array_keys($allAreas), true);
        $areas = array_intersect_key($areas, $allowedAreaCodes);
        $areaCodes = $allowedAreaCodes;
        $positions = array_values(array_filter(
            ViTriLuuTru::positionOptions((string)$lot['maKho'], true),
            static fn(array $position): bool => isset($areaCodes[(string)$position['maKhuVuc']])
        ));
        $khuVuc = (string)Request::get('khuVuc');
        if ($khuVuc !== '' && !isset($areas[$khuVuc])) { $khuVuc = ''; }
        if ($khuVuc !== '') {
            $positions = array_values(array_filter($positions, static fn(array $position): bool => (string)$position['maKhuVuc'] === $khuVuc));
        }
        $total = count($positions);
        $perPage = 10;
        $page = max(1, min($total === 0 ? 1 : (int)ceil($total / $perPage), Request::int('page', 1)));
        $positions = array_slice($positions, ($page - 1) * $perPage, $perPage);
        $this->render('gan-lo-hang/location', [
            'draft' => $draft, 'lot' => $lot, 'positions' => $positions, 'areas' => $areas,
            'khuVuc' => $khuVuc, 'page' => $page, 'total' => $total, 'perPage' => $perPage,
        ], [
            'title' => 'Chọn vị trí nhập', 'module' => 'gan-lo-hang',
            'breadcrumb' => [['Phân bổ vị trí nhập kho', 'gan-lo-hang'], ['Chọn vị trí nhập', null]],
        ]);
    }

    /** Bước 2 - nhập lượng; lý do phân bổ tự động. */
    public function info(): void
    {
        if (!can('gan-lo-hang', 'assign')) { $this->forbidden('Chỉ quản lý kho được phân bổ vị trí nhập.'); return; }
        $scope = $this->allocationScope();
        $draft = $_SESSION['gan_lo_hang_draft'] ?? null;
        if ($scope === '' || !is_array($draft) || (string)($draft['maNhanVien'] ?? '') !== (string)Auth::staffId()
            || empty($draft['maViTri'])) {
            $this->flash('warning', 'Hãy chọn vị trí đích trước khi nhập thông tin.');
            $this->redirect('gan-lo-hang');
            return;
        }
        $lot = $this->findCandidate((string)$draft['maLoHang'], $scope);
        $position = $this->findAssignablePosition((string)$draft['maViTri'], (string)($lot['maKho'] ?? ''));
        if (!$lot || !$position) {
            $this->flash('error', 'Lô hoặc vị trí đích không còn khả dụng. Vui lòng chọn lại.');
            $this->redirect('gan-lo-hang/location');
            return;
        }
        $capacity = max(0, (float)$position['sucChuaToiDa'] - (float)$position['daDung']);
        $max = min((float)$lot['conLai'], $capacity);
        $this->render('gan-lo-hang/info', [
            'draft' => $draft, 'lot' => $lot, 'position' => $position,
            'max' => $max, 'defaultQty' => min((float)($draft['soLuong'] ?? $max), $max),
        ], [
            'title' => 'Nhập thông tin phân bổ', 'module' => 'gan-lo-hang',
            'breadcrumb' => [['Phân bổ vị trí nhập kho', 'gan-lo-hang'], ['Bước 2 - Nhập thông tin', null]],
        ]);
    }

    /** POST bước 2 — lưu lượng và lý do tự động vào bản nháp. */
    public function infoSave(): void
    {
        if (!can('gan-lo-hang', 'assign')) { $this->forbidden('Chỉ quản lý kho được phân bổ vị trí nhập.'); return; }
        $scope = $this->allocationScope();
        $draft = $_SESSION['gan_lo_hang_draft'] ?? null;
        if ($scope === '' || !is_array($draft) || (string)($draft['maNhanVien'] ?? '') !== (string)Auth::staffId()
            || empty($draft['maViTri'])) {
            $this->flash('warning', 'Phiên phân bổ đã hết hạn. Vui lòng chọn lại lô.');
            $this->redirect('gan-lo-hang');
            return;
        }
        $lot = $this->findCandidate((string)$draft['maLoHang'], $scope);
        $position = $this->findAssignablePosition((string)$draft['maViTri'], (string)($lot['maKho'] ?? ''));
        $qty = parse_qty(Request::post('soLuong'), false, 2);
        if (!$lot || !$position || $qty === null || $qty <= 0
            || $qty > (float)$lot['conLai'] + 0.000001
            || $qty > (float)$position['sucChuaToiDa'] - (float)$position['daDung'] + 0.000001) {
            $this->flash('error', 'Số lượng không hợp lệ hoặc vượt phần còn lại/sức chứa vị trí.');
            $this->redirect('gan-lo-hang/info');
            return;
        }
        $draft['soLuong'] = $qty;
        $draft['ghiChu'] = 'Phân bổ vị trí nhập kho sau khi QC đạt';
        $_SESSION['gan_lo_hang_draft'] = $draft;
        $this->redirect('gan-lo-hang/confirm');
    }

    private function findCandidate(string $maLoHang, ?string $scope): ?array
    {
        foreach (LoHang::candidateOptions($scope) as $candidate) {
            if ((string)$candidate['maLoHang'] === $maLoHang) { return $candidate; }
        }
        return null;
    }

    private function findAssignablePosition(string $maViTri, string $maKho): ?array
    {
        foreach (ViTriLuuTru::positionOptions($maKho, true) as $position) {
            if ((string)$position['maViTri'] === $maViTri) {
                $areas = KhuVuc::optionsWithKho($maKho, 'Lưu trữ chính');
                return isset($areas[(string)$position['maKhuVuc']]) ? $position : null;
            }
        }
        return null;
    }

    public function confirm(): void
    {
        $scope = $this->allocationScope();
        if ($scope === '') {
            $this->flash('error', 'Tài khoản của bạn chưa được phân công kho.');
            $this->redirect('dashboard');
            return;
        }
        $draft = $_SESSION['gan_lo_hang_draft'] ?? null;
        if (!is_array($draft) || (string)($draft['maNhanVien'] ?? '') !== (string)Auth::staffId()
            || empty($draft['maViTri']) || empty($draft['soLuong'])) {
            $this->flash('warning', 'Chưa có thông tin phân bổ để xem lại.');
            $this->redirect('gan-lo-hang/info');
            return;
        }
        $lot = null;
        foreach (LoHang::candidateOptions($scope) as $candidate) {
            if ((string)$candidate['maLoHang'] === (string)$draft['maLoHang']) { $lot = $candidate; break; }
        }
        $pos = $lot ? $this->findAssignablePosition((string)$draft['maViTri'], (string)$lot['maKho']) : null;
        if (!$lot || !$pos || ($scope !== null && (string)$pos['maKho'] !== $scope)) {
            $this->flash('error', 'Lô hàng hoặc vị trí đã thay đổi. Vui lòng chọn lại.');
            $this->redirect('gan-lo-hang');
            return;
        }
        $this->render('gan-lo-hang/confirm', ['draft' => $draft, 'lot' => $lot, 'pos' => $pos], [
            'title' => 'Xem lại phiếu phân bổ vị trí', 'module' => 'gan-lo-hang',
            'breadcrumb' => [['Nhập kho', 'chat-luong/confirm-result'], ['Phân bổ vị trí nhập kho', 'gan-lo-hang'], ['Xem lại phiếu', null]],
        ]);
    }

    public function detail(): void
    {
        $scope = $this->allocationScope();
        if ($scope === '') {
            $this->flash('error', 'Tài khoản của bạn chưa được phân công kho.');
            $this->redirect('dashboard');
            return;
        }
        $id = Request::int('id', 0);
        $record = $id > 0 ? LuuKho::findRecord($id, $scope) : null;
        if (!$record) {
            $this->flash('warning', 'Không tìm thấy phiếu phân bổ hoặc phiếu không còn khả dụng.');
            $this->redirect('gan-lo-hang');
            return;
        }
        $this->render('gan-lo-hang/detail', ['record' => $record], [
            'title' => 'Chi tiết phiếu phân bổ vị trí', 'module' => 'gan-lo-hang',
            'breadcrumb' => [['Phân bổ vị trí nhập kho', 'gan-lo-hang'], ['Chi tiết phiếu', null]],
        ]);
    }

    /** POST gan-lo-hang/cancel — hủy dòng phân bổ chờ nhập kho (chưa nhập kho chính thức). */
    public function cancel(): void
    {
        $scope = $this->allocationScope();
        if ($scope === '') {
            $this->flash('error', 'Tài khoản của bạn chưa được phân công kho.');
            $this->redirect('dashboard');
            return;
        }
        $id = $this->postString('maLuuKho');
        try {
            if ($id === '' || !ctype_digit($id)) {
                throw new \RuntimeException('Dòng phân bổ không hợp lệ.');
            }
            $r = LuuKho::cancelPending((int)$id, $scope);
            $this->flash('success', 'Đã hủy phân bổ ' . fmt_number($r['soLuong'], 2) . ' kg của lô ' . $r['maLoHang'] . ' tại vị trí ' . $r['maViTri'] . '.');
        } catch (\RuntimeException $ex) {
            $this->flash('error', $ex->getMessage());
        }
        $this->redirect('gan-lo-hang');
    }

    /** POST gan-lo-hang/assign */
    public function assign(): void
    {
        if (!can('gan-lo-hang', 'assign')) { $this->forbidden('Chỉ quản lý kho được phân bổ vị trí nhập.'); return; }
        $scope = $this->allocationScope();
        if ($scope === '') {
            $this->flash('error', 'Tài khoản của bạn chưa được phân công kho.');
            $this->redirect('dashboard');
            return;
        }
        $draft = $_SESSION['gan_lo_hang_draft'] ?? null;
        if (!is_array($draft) || (string)($draft['maNhanVien'] ?? '') !== (string)Auth::staffId()) {
            $this->flash('error', 'Phiên chọn lô đã hết hạn. Vui lòng chọn lại.');
            $this->redirect('gan-lo-hang');
            return;
        }
        $selected = (string)Request::post('maViTriDich');
        $lot = $this->findCandidate((string)$draft['maLoHang'], $scope);
        $position = $lot ? $this->findAssignablePosition($selected, (string)$lot['maKho']) : null;
        if (!$position) {
            $this->flash('error', 'Vui lòng chọn vị trí đích còn sức chứa trong khu vực lưu trữ chính.');
            $this->redirect('gan-lo-hang/location');
            return;
        }
        $draft['maViTri'] = $selected;
        $draft['maKho'] = (string)$lot['maKho'];
        $_SESSION['gan_lo_hang_draft'] = $draft;
        $this->redirect('gan-lo-hang/info');
    }

    public function store(): void
    {
        $draft = $_SESSION['gan_lo_hang_draft'] ?? null;
        if (!is_array($draft) || (string)($draft['maNhanVien'] ?? '') !== (string)Auth::staffId()) {
            $this->flash('error', 'Phiên lập phiếu đã hết hạn. Vui lòng lập lại.');
            $this->redirect('gan-lo-hang');
            return;
        }
        try {
            $r = LuuKho::assign($draft, (string)Auth::staffId());
            unset($_SESSION['gan_lo_hang_draft']);
            if (!empty($r['choNhapKho']) && (float)($r['conLaiSau'] ?? 1) <= 0.0005) {
                try {
                    $maKho = (string)($draft['maKho'] ?? '');
                    if ($maKho !== '') {
                        ThongBao::notifyUsers(NhanVien::activeIdsByRoles(ROLE_WAREHOUSE, Auth::staffId()),
                            'Lô hàng đã được phân bổ, chờ xác nhận nhập kho',
                            'Lô ' . $r['maLoHang'] . ' đã được phân bổ đủ vị trí tại kho ' . $maKho . '. Vui lòng vào Nhập kho để xem chi tiết phiếu và xác nhận.',
                            'nhap-kho', 'warning');
                    }
                } catch (\Throwable $notifyError) {
                    // Thông báo không làm mất phiếu phân bổ đã lưu.
                }
            }
            $this->flash('success', 'Đã xác nhận phiếu phân bổ ' . $r['maLuuKho'] . '. Trạng thái: ' . (!empty($r['choNhapKho']) ? 'Chờ nhân viên xác nhận nhập kho' : 'Đã nhập kho') . '.');
            $this->redirect('gan-lo-hang/detail?id=' . (int)$r['maLuuKho']);
        } catch (\RuntimeException $ex) {
            $this->flash('error', $ex->getMessage());
            $this->redirect('gan-lo-hang/confirm');
        }
    }
}

