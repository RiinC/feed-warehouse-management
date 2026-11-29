<?php
namespace App\Controllers;

use App\Models\PhieuXuatKho;
use App\Models\PhieuYeuCauXuatKho;
use App\Models\ThongBao;
use Core\Auth;
use Core\Request;

/**
 * XuatKhoController — module "xuat-kho" (UC18–UC23).
 *
 * GET  xuat-kho/yeu-cau                 UC20 — danh sách/tra cứu
 * GET  xuat-kho/yeu-cau/create          UC18 — form lập yêu cầu
 * POST xuat-kho/yeu-cau/store           UC18 — lưu yêu cầu
 * GET  xuat-kho/yeu-cau/edit            UC19 — form sửa yêu cầu
 * POST xuat-kho/yeu-cau/update          UC19 — lưu sửa
 * GET  xuat-kho/yeu-cau/approve         UC21 — xem/phê duyệt
 * POST xuat-kho/yeu-cau/approve/save    UC21 — duyệt/từ chối
 * GET  xuat-kho/fefo                    UC22 — đề xuất FEFO
 * GET  xuat-kho/phieu-xuat              UC23 — lập phiếu xuất
 * POST xuat-kho/phieu-xuat/store        UC23 — lưu phiếu + trừ tồn
 */
class XuatKhoController extends Controller
{
    /** UC20 — Tra cứu yêu cầu xuất kho. */
    public function requests(): void
    {
        $filters = [
            'q'              => $this->getString('q'),
            'trangThai'      => $this->getString('trangThai'),
            'loaiYeuCauXuat' => $this->getString('loaiYeuCauXuat'),
            'tuNgay'         => $this->getString('tuNgay'),
            'denNgay'        => $this->getString('denNgay'),
        ];
        $page = max(1, Request::int('page', 1));
        $per  = max(1, (int)config('per_page', 10));

        [$rows, $total] = PhieuYeuCauXuatKho::search($filters, $page, $per);

        $actions = can('xuat-kho', 'request')
            ? '<a class="btn btn-primary" href="' . e(route('xuat-kho/yeu-cau/create')) . '">'
                . icon('plus', 16) . ' Lập yêu cầu xuất kho</a>'
            : '';

        $this->render('xuat-kho/yeu-cau/index', compact('rows', 'total', 'page', 'per'), $this->pageConfig(
            'Danh sách yêu cầu xuất kho',
            [['Yêu cầu xuất kho', null]],
            $actions
        ));
    }

    /** UC18 — Form lập yêu cầu. */
    public function createRequest(): void
    {
        $old = [
            'loaiYeuCauXuat' => '',
            'maDonHang'      => '',
            'maKeHoach'      => '',
            'lyDoXuat'       => '',
            'lines'          => [],
        ];

        $this->renderForm(
            $old,
            '',
            false,
            'Lập yêu cầu xuất kho',
            'xuat-kho/yeu-cau/store',
            [['Yêu cầu xuất kho', 'xuat-kho/yeu-cau'], ['Lập yêu cầu xuất kho', null]]
        );
    }

    /** UC18 — Lưu yêu cầu. */
    public function storeRequest(): void
    {
        $input  = $this->inputFromPost();
        $result = PhieuYeuCauXuatKho::validate($input);

        if ($result['error'] !== '') {
            $this->renderForm(
                $this->oldFromInput($input),
                $result['error'],
                false,
                'Lập yêu cầu xuất kho',
                'xuat-kho/yeu-cau/store',
                [['Yêu cầu xuất kho', 'xuat-kho/yeu-cau'], ['Lập yêu cầu xuất kho', null]]
            );
            return;
        }

        try {
            $id = PhieuYeuCauXuatKho::create($result['data'], $result['lines'], Auth::staffId());
        } catch (\Throwable $ex) {
            $message = $ex instanceof \RuntimeException
                ? $ex->getMessage()
                : 'Không thể lưu yêu cầu xuất kho. Vui lòng thử lại.';
            $this->renderForm(
                $this->oldFromInput($input),
                $message,
                false,
                'Lập yêu cầu xuất kho',
                'xuat-kho/yeu-cau/store',
                [['Yêu cầu xuất kho', 'xuat-kho/yeu-cau'], ['Lập yêu cầu xuất kho', null]]
            );
            return;
        }

        $this->notifySafely(function () use ($id) {
            ThongBao::notifyRole(
                ROLE_MANAGER,
                'Yêu cầu xuất kho chờ phê duyệt',
                'Yêu cầu ' . $id . ' vừa được lập và đang chờ phê duyệt.',
                'xuat-kho/yeu-cau/approve?id=' . rawurlencode($id),
                'warning',
                Auth::staffId()
            );
        });

        $this->flash('success', 'Đã lập yêu cầu xuất kho ' . $id . '.');
        $this->redirect('xuat-kho/yeu-cau');
    }

    /** UC19 — Form sửa yêu cầu đang chờ duyệt. */
    public function editRequest(): void
    {
        $request = $this->findRequestOrRedirect($this->getString('id'));
        if (!$request) {
            return;
        }
        if (!$this->canEdit($request)) {
            (new ErrorController())->show(403);
            return;
        }
        if ($request['trangThai'] !== PhieuYeuCauXuatKho::STATUS_PENDING) {
            $this->flash('warning', 'Chỉ được sửa yêu cầu đang ở trạng thái Chờ duyệt.');
            $this->redirect('xuat-kho/yeu-cau');
            return;
        }

        $details = PhieuYeuCauXuatKho::details($request['maYeuCauXuat']);
        $old = $this->oldFromRequest($request, $details);

        $this->renderForm(
            $old,
            '',
            true,
            'Sửa yêu cầu xuất kho',
            'xuat-kho/yeu-cau/update',
            [['Yêu cầu xuất kho', 'xuat-kho/yeu-cau'], ['Sửa yêu cầu xuất kho', null]],
            $request['maYeuCauXuat']
        );
    }

    /** UC19 — Lưu sửa yêu cầu. */
    public function updateRequest(): void
    {
        $id = $this->postString('maYeuCauXuat');
        $request = $this->findRequestOrRedirect($id);
        if (!$request) {
            return;
        }
        if (!$this->canEdit($request)) {
            (new ErrorController())->show(403);
            return;
        }

        $input  = $this->inputFromPost();
        $result = PhieuYeuCauXuatKho::validate($input);

        if ($result['error'] !== '') {
            $this->renderForm(
                $this->oldFromInput($input, $id),
                $result['error'],
                true,
                'Sửa yêu cầu xuất kho',
                'xuat-kho/yeu-cau/update',
                [['Yêu cầu xuất kho', 'xuat-kho/yeu-cau'], ['Sửa yêu cầu xuất kho', null]],
                $id
            );
            return;
        }

        try {
            PhieuYeuCauXuatKho::update($id, $result['data'], $result['lines']);
        } catch (\Throwable $ex) {
            $this->flash('error', $ex instanceof \RuntimeException
                ? $ex->getMessage()
                : 'Không thể cập nhật yêu cầu xuất kho. Vui lòng thử lại.');
            $this->redirect('xuat-kho/yeu-cau');
            return;
        }

        $this->flash('success', 'Đã cập nhật yêu cầu xuất kho ' . $id . '.');
        $this->redirect('xuat-kho/yeu-cau');
    }

    /** UC20 — Chi tiết yêu cầu xuất kho. */
    public function detailRequest(): void
    {
        $id = $this->getString('id');
        $request = $this->findRequestOrRedirect($id);
        if (!$request) {
            return;
        }

        $this->render('xuat-kho/yeu-cau/detail', [
            'request' => $request,
            'details' => PhieuYeuCauXuatKho::details($id),
            'hasSlip' => PhieuYeuCauXuatKho::hasSlip($id),
        ], $this->pageConfig(
            'Chi tiết yêu cầu xuất kho',
            [['Yêu cầu xuất kho', 'xuat-kho/yeu-cau'], ['Chi tiết yêu cầu xuất kho', null]]
        ));
    }

    /** UC21 — Trang xem/phê duyệt; không có id thì hiện danh sách chờ duyệt. */
    public function approveRequest(): void
    {
        $id = $this->getString('id');
        if ($id === '') {
            $pending = PhieuYeuCauXuatKho::search(
                ['trangThai' => PhieuYeuCauXuatKho::STATUS_PENDING],
                1,
                50
            )[0];
            $this->render('xuat-kho/yeu-cau/approve', [
                'request' => null,
                'details' => [],
                'pending' => $pending,
                'error'   => '',
            ], $this->pageConfig(
                'Phê duyệt yêu cầu xuất kho',
                [['Yêu cầu xuất kho', 'xuat-kho/yeu-cau'], ['Phê duyệt yêu cầu xuất kho', null]]
            ));
            return;
        }

        $request = $this->findRequestOrRedirect($id);
        if (!$request) {
            return;
        }
        if ($request['trangThai'] !== PhieuYeuCauXuatKho::STATUS_PENDING) {
            $this->flash('warning', 'Chỉ phê duyệt được yêu cầu đang chờ duyệt.');
            $this->redirect('xuat-kho/yeu-cau');
            return;
        }

        $details = PhieuYeuCauXuatKho::details($id);

        $this->render('xuat-kho/yeu-cau/approve', [
            'request' => $request,
            'details' => $details,
            'pending' => [],
            'error'   => '',
        ], $this->pageConfig(
            'Phê duyệt yêu cầu xuất kho',
            [['Yêu cầu xuất kho', 'xuat-kho/yeu-cau'], ['Phê duyệt yêu cầu xuất kho', null]]
        ));
    }

    /** UC21 — Lưu duyệt/từ chối. */
    public function saveApproval(): void
    {
        $id     = $this->postString('maYeuCauXuat');
        $action = $this->postString('action');
        $reason = $this->postString('lyDoTuChoi');

        $request = $this->findRequestOrRedirect($id);
        if (!$request) {
            return;
        }

        try {
            if ($action === 'approve') {
                PhieuYeuCauXuatKho::approve($id, Auth::staffId());
                $this->notifySafely(function () use ($request, $id) {
                    ThongBao::notifyUser(
                        $request['maNhanVienLap'],
                        'Yêu cầu xuất kho đã được duyệt',
                        'Yêu cầu ' . $id . ' đã được duyệt.',
                        'xuat-kho/phieu-xuat?id=' . rawurlencode($id),
                        'success'
                    );
                });
                $this->flash('success', 'Đã phê duyệt yêu cầu xuất kho ' . $id . '.');
            } elseif ($action === 'reject') {
                PhieuYeuCauXuatKho::reject($id, Auth::staffId(), $reason);
                $this->notifySafely(function () use ($request, $id, $reason) {
                    ThongBao::notifyUser(
                        $request['maNhanVienLap'],
                        'Yêu cầu xuất kho bị từ chối',
                        'Yêu cầu ' . $id . ' bị từ chối. Lý do: ' . $reason,
                        'xuat-kho/yeu-cau',
                        'danger'
                    );
                });
                $this->flash('success', 'Đã từ chối yêu cầu xuất kho ' . $id . '.');
            } else {
                $this->flash('error', 'Thao tác phê duyệt không hợp lệ.');
                $this->redirect('xuat-kho/yeu-cau/approve?id=' . rawurlencode($id));
                return;
            }
        } catch (\Throwable $ex) {
            $this->flash('error', $ex instanceof \RuntimeException
                ? $ex->getMessage()
                : 'Không thể cập nhật trạng thái yêu cầu. Vui lòng thử lại.');
            $this->redirect('xuat-kho/yeu-cau/approve?id=' . rawurlencode($id));
            return;
        }

        $this->redirect('xuat-kho/yeu-cau');
    }

    /** UC22 — Đề xuất lô theo FEFO. */
    public function fefo(): void
    {
        $id = $this->getString('id');
        if ($id === '') {
            $approved = PhieuYeuCauXuatKho::search(
                ['trangThai' => PhieuYeuCauXuatKho::STATUS_APPROVED],
                1,
                50
            )[0];
            $this->render('xuat-kho/fefo', [
                'request' => null,
                'details' => [],
                'lines'   => [],
                'canIssue' => false,
                'approved' => $approved,
                'fefoStatus' => 'Chưa đề xuất',
                'fefoAccepted' => false,
            ], $this->pageConfig(
                'Đề xuất lô hàng xuất kho theo FEFO',
                [['Yêu cầu xuất kho', 'xuat-kho/yeu-cau'], ['Đề xuất lô hàng xuất kho theo FEFO', null]]
            ));
            return;
        }

        $request = $this->findRequestOrRedirect($id);
        if (!$request) {
            return;
        }

        $staffKho = PhieuXuatKho::warehouseOfStaff(Auth::staffId());
        $proposal = PhieuXuatKho::buildProposal($id, $staffKho);
        $accepted = $this->acceptedFefoFor($id, $proposal);
        $fefoStatus = $accepted
            ? 'Đã chấp nhận'
            : (!empty($proposal['lines']) && $proposal['canIssue'] ? 'Đã đề xuất' : 'Chưa đề xuất');

        $this->render('xuat-kho/fefo', [
            'request'  => $request,
            'details'  => PhieuYeuCauXuatKho::details($id),
            'lines'    => $proposal['lines'],
            'canIssue' => $proposal['canIssue'],
            'approved' => [],
            'fefoStatus' => $fefoStatus,
            'fefoAccepted' => $accepted,
        ], $this->pageConfig(
            'Đề xuất lô hàng xuất kho theo FEFO',
            [['Yêu cầu xuất kho', 'xuat-kho/yeu-cau'], ['Đề xuất lô hàng xuất kho theo FEFO', null]]
        ));
    }

    /** Nhận/chấp nhận phương án FEFO trong phiên làm việc hiện tại. */
    public function acceptFefo(): void
    {
        $id = $this->postString('maYeuCauXuat');
        $request = $this->findRequestOrRedirect($id);
        if (!$request) {
            return;
        }
        if ($request['trangThai'] !== PhieuYeuCauXuatKho::STATUS_APPROVED) {
            $this->flash('warning', 'Chỉ chấp nhận FEFO cho yêu cầu đã được duyệt.');
            $this->redirect('xuat-kho/fefo?id=' . rawurlencode($id));
            return;
        }
        if (PhieuYeuCauXuatKho::hasSlip($id)) {
            $this->flash('warning', 'Yêu cầu này đã có phiếu xuất kho.');
            $this->redirect('xuat-kho/fefo?id=' . rawurlencode($id));
            return;
        }

        $staffKho = PhieuXuatKho::warehouseOfStaff(Auth::staffId());
        $proposal = PhieuXuatKho::buildProposal($id, $staffKho);
        if (!$proposal['canIssue']) {
            $this->flash('warning', 'Chưa thể chấp nhận FEFO vì tồn kho không đủ hoặc đề xuất chưa hợp lệ.');
            $this->redirect('xuat-kho/fefo?id=' . rawurlencode($id));
            return;
        }

        $allocations = $this->suggestedFefoAllocations($proposal);
        if (!$allocations) {
            $this->flash('warning', 'Không có phương án FEFO hợp lệ để chấp nhận.');
            $this->redirect('xuat-kho/fefo?id=' . rawurlencode($id));
            return;
        }

        if (!isset($_SESSION['fefo_acceptances']) || !is_array($_SESSION['fefo_acceptances'])) {
            $_SESSION['fefo_acceptances'] = [];
        }
        $_SESSION['fefo_acceptances'][$id] = [
            'staffId' => Auth::staffId(),
            'fingerprint' => $this->fefoFingerprint($allocations),
            'allocations' => $allocations,
            'acceptedAt' => date('Y-m-d H:i:s'),
        ];

        $this->flash('success', 'Đã chấp nhận đề xuất FEFO cho yêu cầu ' . $id . '.');
        $this->redirect('xuat-kho/fefo?id=' . rawurlencode($id));
    }

    /** UC23 — Trang lập phiếu xuất; không có id thì hiện danh sách đã duyệt. */
    public function issue(): void
    {
        $id = $this->getString('id');
        if ($id === '') {
            $approved = PhieuYeuCauXuatKho::search(
                ['trangThai' => PhieuYeuCauXuatKho::STATUS_APPROVED],
                1,
                50
            )[0];
            $this->render('xuat-kho/phieu-xuat', [
                'request'   => null,
                'details'   => [],
                'lines'     => [],
                'canIssue'  => false,
                'hasSlip'   => false,
                'approved'  => $approved,
                'error'     => '',
                'oldAlloc'  => [],
                'oldReason' => '',
                'oldNote'   => '',
            ], $this->pageConfig(
                'Lập phiếu xuất kho',
                [['Yêu cầu xuất kho', 'xuat-kho/yeu-cau'], ['Lập phiếu xuất kho', null]]
            ));
            return;
        }

        $request = $this->findRequestOrRedirect($id);
        if (!$request) {
            return;
        }
        if ($request['trangThai'] !== PhieuYeuCauXuatKho::STATUS_APPROVED) {
            $this->flash('warning', 'Chỉ lập được phiếu xuất từ yêu cầu đã duyệt.');
            $this->redirect('xuat-kho/yeu-cau');
            return;
        }

        $staffKho = PhieuXuatKho::warehouseOfStaff(Auth::staffId());
        $proposal = PhieuXuatKho::buildProposal($id, $staffKho);
        if (!$this->acceptedFefoFor($id, $proposal)) {
            $this->flash('warning', 'Nhân viên kho phải chấp nhận đề xuất FEFO trước khi lập phiếu xuất.');
            $this->redirect('xuat-kho/fefo?id=' . rawurlencode($id));
            return;
        }
        $accepted = $this->acceptedFefoFor($id, $proposal);
        $acceptedLines = $this->acceptedProposalLines($proposal, $accepted);

        $this->render('xuat-kho/phieu-xuat', [
            'request'   => $request,
            'details'   => PhieuYeuCauXuatKho::details($id),
            'lines'     => $acceptedLines,
            'canIssue'  => $proposal['canIssue'],
            'hasSlip'   => PhieuYeuCauXuatKho::hasSlip($id),
            'approved'  => [],
            'error'     => '',
            'oldAlloc'  => [],
            'oldReason' => '',
            'oldNote'   => '',
        ], $this->pageConfig(
            'Lập phiếu xuất kho',
            [['Yêu cầu xuất kho', 'xuat-kho/yeu-cau'], ['Lập phiếu xuất kho', null]]
        ));
    }

    /** UC23 — Lưu phiếu xuất + trừ tồn. */
    public function storeIssue(): void
    {
        $id = $this->postString('maYeuCauXuat');
        $request = $this->findRequestOrRedirect($id);
        if (!$request) {
            return;
        }

        $reason = $this->postString('lyDoChonKhac');
        $note   = $this->postString('ghiChu');
        $rawAlloc = Request::post('alloc', []);
        if (!is_array($rawAlloc)) {
            $rawAlloc = [];
        }

        if ($request['trangThai'] !== PhieuYeuCauXuatKho::STATUS_APPROVED) {
            $this->flash('warning', 'Chỉ lập được phiếu xuất từ yêu cầu đã duyệt.');
            $this->redirect('xuat-kho/yeu-cau');
            return;
        }

        $staffKho = PhieuXuatKho::warehouseOfStaff(Auth::staffId());
        $proposal = PhieuXuatKho::buildProposal($id, $staffKho);
        $accepted = $this->acceptedFefoFor($id, $proposal);
        if (!$accepted) {
            $this->flash('warning', 'Nhân viên kho phải chấp nhận đề xuất FEFO hiện tại trước khi lập phiếu xuất.');
            $this->redirect('xuat-kho/fefo?id=' . rawurlencode($id));
            return;
        }
        $rawAlloc = $accepted['allocations'];
        $acceptedLines = $this->acceptedProposalLines($proposal, $accepted);

        $error = '';
        try {
            $allocations = PhieuXuatKho::normalizeSubmitted($proposal, $rawAlloc);
            if (PhieuXuatKho::differsFromProposal($proposal, $allocations) && $reason === '') {
                throw new \RuntimeException('Bạn đã chọn khác đề xuất FEFO; vui lòng ghi lý do.');
            }
            $maPhieuXuat = PhieuXuatKho::issue($id, $rawAlloc, Auth::staffId(), $reason, $note);
            $this->flash('success', 'Đã lập phiếu xuất kho ' . $maPhieuXuat . ' và cập nhật tồn kho.');
            $this->redirect('xuat-kho/yeu-cau');
            return;
        } catch (\Throwable $ex) {
            $error = $ex instanceof \RuntimeException
                ? $ex->getMessage()
                : 'Không thể lập phiếu xuất kho. Vui lòng thử lại.';
        }

        $this->render('xuat-kho/phieu-xuat', [
            'request'   => $request,
            'details'   => PhieuYeuCauXuatKho::details($id),
            'lines'     => $acceptedLines,
            'canIssue'  => $proposal['canIssue'],
            'hasSlip'   => PhieuYeuCauXuatKho::hasSlip($id),
            'approved'  => [],
            'error'     => $error,
            'oldAlloc'  => $rawAlloc,
            'oldReason' => $reason,
            'oldNote'   => $note,
        ], $this->pageConfig(
            'Lập phiếu xuất kho',
            [['Yêu cầu xuất kho', 'xuat-kho/yeu-cau'], ['Lập phiếu xuất kho', null]]
        ));
    }

    /* ------------------------------------------------------------------ */

    private function getString(string $key): string
    {
        $value = Request::get($key, '');
        return is_scalar($value) ? trim((string)$value) : '';
    }

    private function postString(string $key): string
    {
        $value = Request::post($key, '');
        return is_scalar($value) ? trim((string)$value) : '';
    }

    /** Lỗi gửi thông báo không được làm hỏng nghiệp vụ đã commit. */
    private function notifySafely(callable $fn): void
    {
        try {
            $fn();
        } catch (\Throwable $ex) {
            // Bỏ qua lỗi thông báo; nghiệp vụ chính đã hoàn tất.
        }
    }

    private function pageConfig(string $title, array $breadcrumb, string $actions = ''): array
    {
        return [
            'title'      => $title,
            'module'     => 'xuat-kho',
            'breadcrumb' => $breadcrumb,
            'actions'    => $actions,
        ];
    }

    private function findRequestOrRedirect(string $id): ?array
    {
        $id = trim($id);
        if ($id === '') {
            $this->flash('error', 'Thiếu mã yêu cầu xuất kho.');
            $this->redirect('xuat-kho/yeu-cau');
            return null;
        }
        $request = PhieuYeuCauXuatKho::find($id);
        if (!$request) {
            $this->flash('error', 'Không tìm thấy yêu cầu xuất kho ' . $id . '.');
            $this->redirect('xuat-kho/yeu-cau');
            return null;
        }
        return $request;
    }

    /** Chỉ người lập hoặc Quản trị viên được sửa yêu cầu. */
    private function canEdit(array $request): bool
    {
        if (current_role() === ROLE_ADMIN) {
            return true;
        }
        return (string)$request['maNhanVienLap'] === Auth::staffId();
    }

    private function inputFromPost(): array
    {
        return [
            'loaiYeuCauXuat' => $this->postString('loaiYeuCauXuat'),
            'maDonHang'      => $this->postString('maDonHang'),
            'ngayGiaoDuKien' => $this->postString('ngayGiaoDuKien'),
            'maKeHoach'      => $this->postString('maKeHoach'),
            'maXuong'        => $this->postString('maXuong'),
            'maNCC'          => $this->postString('maNCC'),
            'lyDoXuat'       => $this->postString('lyDoXuat'),
            'lines'          => Request::post('lines', []),
        ];
    }

    private function oldFromInput(array $input, string $id = ''): array
    {
        $lines = [];
        $rawLines = is_array($input['lines'] ?? null) ? $input['lines'] : [];
        foreach ($rawLines as $row) {
            if (!is_array($row)) {
                continue;
            }
            $lines[] = [
                'maHangHoa' => is_scalar($row['maHangHoa'] ?? '') ? (string)$row['maHangHoa'] : '',
                'soLuong'   => is_scalar($row['soLuong'] ?? '') ? (string)$row['soLuong'] : '',
                'donViTinh' => is_scalar($row['donViTinh'] ?? '') ? (string)$row['donViTinh'] : 'kg',
            ];
        }

        return [
            'maYeuCauXuat'   => $id,
            'loaiYeuCauXuat' => (string)($input['loaiYeuCauXuat'] ?? ''),
            'maDonHang'      => (string)($input['maDonHang'] ?? ''),
            'ngayGiaoDuKien' => (string)($input['ngayGiaoDuKien'] ?? ''),
            'trangThaiDonHang' => '',
            'maKeHoach'      => (string)($input['maKeHoach'] ?? ''),
            'maXuong'        => (string)($input['maXuong'] ?? ''),
            'maNCC'          => (string)($input['maNCC'] ?? ''),
            'lyDoXuat'       => (string)($input['lyDoXuat'] ?? ''),
            'lines'          => $lines,
        ];
    }

    private function oldFromRequest(array $request, array $details): array
    {
        $lines = [];
        foreach ($details as $d) {
            $lines[] = [
                'maHangHoa' => (string)$d['maHangHoa'],
                'soLuong'   => (string)$d['soLuongYeuCau'],
                'donViTinh' => (string)$d['donViTinh'],
            ];
        }

        $rawReason = (string)($request['lyDoXuat'] ?? '');
        $supplierId = '';
        $reason = $rawReason;
        if (preg_match('/^NCC\[([^\\]]+)\\]\\s+[^—]+\\s+—\\s+(.*)$/s', $rawReason, $matches)) {
            $supplierId = $matches[1];
            $reason = $matches[2];
        }

        return [
            'maYeuCauXuat'   => (string)$request['maYeuCauXuat'],
            'loaiYeuCauXuat' => (string)$request['loaiYeuCauXuat'],
            'maDonHang'      => (string)($request['maDonHang'] ?? ''),
            'ngayGiaoDuKien' => (string)($request['ngayGiaoDuKien'] ?? ''),
            'trangThaiDonHang' => (string)($request['trangThaiDonHang'] ?? ''),
            'maXuong'        => (string)($request['maXuong'] ?? ''),
            'tenNhanVienDuyet' => (string)($request['tenNhanVienDuyet'] ?? ''),
            'ngayDuyet' => (string)($request['ngayDuyet'] ?? ''),
            'trangThai' => (string)($request['trangThai'] ?? ''),
            'maKeHoach'      => (string)($request['maKeHoach'] ?? ''),
            'maNCC'          => $supplierId,
            'lyDoXuat'       => $reason,
            'lines'          => $lines,
        ];
    }

    private function suggestedFefoAllocations(array $proposal): array
    {
        $allocations = [];
        foreach ($proposal['lines'] as $line) {
            $detailId = (string)$line['detail']['maChiTietYeuCauXuat'];
            foreach ($line['rows'] as $row) {
                $suggested = (float)($row['suggestedUnit'] ?? 0);
                if ($suggested > 0.000001) {
                    $allocations[$detailId][(string)$row['allocKey']] = round($suggested, 3);
                }
            }
        }
        return $allocations;
    }

    private function fefoFingerprint(array $allocations): string
    {
        ksort($allocations);
        foreach ($allocations as &$detail) {
            ksort($detail);
        }
        unset($detail);
        return hash('sha256', json_encode($allocations, JSON_UNESCAPED_UNICODE));
    }

    private function acceptedFefoFor(string $requestId, array $proposal): ?array
    {
        $acceptances = $_SESSION['fefo_acceptances'] ?? null;
        if (!is_array($acceptances) || !isset($acceptances[$requestId])) {
            return null;
        }
        $accepted = $acceptances[$requestId];
        if (!is_array($accepted)
            || (string)($accepted['staffId'] ?? '') !== Auth::staffId()
            || !isset($accepted['allocations'])
            || !is_array($accepted['allocations'])) {
            return null;
        }
        $current = $this->suggestedFefoAllocations($proposal);
        if (!$current || $this->fefoFingerprint($current) !== (string)($accepted['fingerprint'] ?? '')) {
            unset($_SESSION['fefo_acceptances'][$requestId]);
            return null;
        }
        if ($this->fefoFingerprint($accepted['allocations']) !== $this->fefoFingerprint($current)) {
            unset($_SESSION['fefo_acceptances'][$requestId]);
            return null;
        }
        return $accepted;
    }

    private function acceptedProposalLines(array $proposal, ?array $accepted): array
    {
        if (!$accepted) {
            return [];
        }
        $allocations = $accepted['allocations'] ?? [];
        $lines = [];

        foreach ($proposal['lines'] as $line) {
            $detailId = (string)$line['detail']['maChiTietYeuCauXuat'];
            $acceptedDetail = $allocations[$detailId] ?? null;
            if (!is_array($acceptedDetail) || !$acceptedDetail) {
                continue;
            }

            $filteredRows = [];
            $acceptedKg = 0.0;
            $coefficient = (float)$line['coefficient'];
            foreach ($line['rows'] as $row) {
                $key = (string)$row['allocKey'];
                if (!isset($acceptedDetail[$key])) {
                    continue;
                }
                $qtyUnit = (float)$acceptedDetail[$key];
                $qtyKg = round($qtyUnit * $coefficient, 6);
                $acceptedKg += $qtyKg;
                $row['suggestedUnit'] = round($qtyUnit, 3);
                $row['suggestedKg'] = $qtyKg;
                $row['isSuggested'] = true;
                $filteredRows[] = $row;
            }
            if (!$filteredRows) {
                continue;
            }

            $acceptedUnit = $coefficient > 0
                ? round($acceptedKg / $coefficient, 3)
                : round($acceptedKg, 3);
            $line['detail']['soLuongYeuCau'] = $acceptedUnit;
            $line['rows'] = $filteredRows;
            $line['requiredKg'] = round($acceptedKg, 6);
            $line['availableKg'] = round(array_sum(array_map(
                fn($row) => (float)$row['availableKg'],
                $filteredRows
            )), 6);
            $line['shortageKg'] = 0.0;
            $lines[] = $line;
        }
        return $lines;
    }

    private function renderForm(
        array $old,
        string $error,
        bool $isEdit,
        string $title,
        string $formAction,
        array $breadcrumb,
        string $id = ''
    ): void {
        $this->render('xuat-kho/yeu-cau/' . ($isEdit ? 'edit' : 'create'), [
            'old'        => $old,
            'error'      => $error,
            'isEdit'     => $isEdit,
            'formAction' => $formAction,
            'products'   => PhieuYeuCauXuatKho::productOptions(),
            'orders'     => PhieuYeuCauXuatKho::orderOptions(),
            'plans'      => PhieuYeuCauXuatKho::planOptions(),
            'suppliers'  => PhieuYeuCauXuatKho::supplierOptions(),
            'id'         => $id,
        ], $this->pageConfig($title, $breadcrumb));
    }
}
