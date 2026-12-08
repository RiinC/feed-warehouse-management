<?php
namespace App\Controllers;

use App\Models\DanhMuc;
use App\Models\HangHoa;
use App\Models\NhanVien;
use App\Models\PhamViKho;
use App\Models\ThongBao;
use App\Models\TiepNhan;
use Core\Auth;
use Core\Request;

/**
 * TiepNhanController — module "tiep-nhan" (UC06 Tiếp nhận hàng vào kho).
 *
 *   GET  tiep-nhan                       danh sách chứng từ chờ tiếp nhận + tìm theo số chứng từ
 *   GET  tiep-nhan?chung_tu=PG...        màn hình tiếp nhận một chứng từ (ngay trong trang chính)
 *   POST tiep-nhan/luu                   kiểm tra dữ liệu và ghi nhận sau popup xác nhận
 * Quyền: xem danh sách 'tiep-nhan/view'; tiếp nhận 'tiep-nhan/create'.
 */
class TiepNhanController extends Controller
{
    /** GET/POST tiep-nhan/tao-yeu-cau — Trung tâm phân phối lập yêu cầu nhập từ xưởng. */
    public function createRequest(): void
    {
        $staffId = Auth::staffId();
        try {
            $opts = TiepNhan::distributionRequestOptions((string)$staffId);
        } catch (\Throwable $ex) {
            $this->flash('error', 'Chỉ nhân viên kho thuộc Trung tâm phân phối mới được tạo yêu cầu nhập.');
            $this->redirect('tiep-nhan');
            return;
        }
        $this->render('tiep-nhan/request', ['xuongOptions'=>$opts['xuong'], 'hangOptions'=>$opts['hang']], [
            'title'=>'Tạo yêu cầu nhập từ xưởng', 'module'=>'tiep-nhan',
            'breadcrumb'=>[['Tiếp nhận hàng vào kho','tiep-nhan'],['Tạo yêu cầu',null]],
        ]);
    }

    public function storeRequest(): void
    {
        $staffId = Auth::staffId();
        $xuong = $this->postString('maXuong');
        $lyDo = trim($this->postString('lyDoNhap'));
        $lines = $_POST['lines'] ?? [];
        try {
            if (!is_array($lines)) throw new \RuntimeException('Danh sách mặt hàng không hợp lệ.');
            $id = TiepNhan::createDistributionRequest((string)$staffId, $xuong, $lines, $lyDo);
            $this->flash('success', 'Đã tạo yêu cầu ' . $id . '. Nhân viên kho tiếp nhận sẽ chọn khu vực và hệ thống tự gắn kho của người xác nhận.');
            $this->redirect('tiep-nhan');
        } catch (\Throwable $ex) {
            $this->flash('error', $ex instanceof \RuntimeException ? $ex->getMessage() : 'Không thể tạo yêu cầu nhập. Vui lòng thử lại.');
            $this->redirect('tiep-nhan/tao-yeu-cau');
        }
    }

    /** GET tiep-nhan · quyền tiep-nhan/view */
    public function index(): void
    {
        $so = (string)Request::get('chung_tu');
        if ($so === '') {
            $this->showList();
            return;
        }
        if (!can('tiep-nhan', 'create')) {
            (new ErrorController())->show(403);
            return;
        }
        $ct = $this->loadDocument($so);
        $this->showForm($ct, $this->defaults($ct), []);
    }

    public function detail(): void
    {
        $so = (string)Request::get('chung_tu');
        $rows = TiepNhan::receiptDetails($so, $this->kho(), Auth::role() === ROLE_WAREHOUSE);
        if (!$rows) {
            $this->flash('warning', 'Chưa có phiếu tiếp nhận chi tiết cho chứng từ này.');
            $this->redirect('tiep-nhan');
            return;
        }
        $this->render('tiep-nhan/detail', ['rows' => $rows, 'head' => $rows[0]], [
            'title' => 'Chi tiết phiếu tiếp nhận', 'module' => 'tiep-nhan',
            'breadcrumb' => [['Tiếp nhận hàng vào kho', 'tiep-nhan'], ['Chi tiết phiếu', null]],
        ]);
    }

    /** POST tiep-nhan/luu · quyền tiep-nhan/create */
    public function store(): void
    {
        [$ct, $values, $chon, $errors] = $this->prepare();
        if ($errors) {
            $this->showForm($ct, $values, $errors);
            return;
        }
        try {
            // Nhân viên kho bất kỳ đều có thể nhận yêu cầu từ xưởng; vị trí vẫn phải thuộc kho đích ghi trên phiếu.
            $maKhoNhan = $ct['loai'] === TiepNhan::XUONG ? $this->kho() : (string)$ct['maKhoNhan'];
            $r = TiepNhan::receive($ct['soChungTu'], $values['vi_tri'], Auth::staffId(), $values['ghi_chu'], $chon, $maKhoNhan);
        } catch (\RuntimeException $ex) {
            // Lỗi nghiệp vụ (chứng từ đã được xử lý, vị trí không còn hợp lệ...): quay lại màn hình nhập
            $this->showForm($ct, $values, ['_form' => $ex->getMessage()]);
            return;
        } catch (\Throwable $ex) {
            // Lỗi hệ thống: giữ lại dữ liệu để người dùng gửi lại sau khi kiểm tra.
            $this->showForm($ct, $values, ['_form' => 'Tiếp nhận hàng thất bại. Vui lòng thử lại.']);
            return;
        }

        try {
            ThongBao::notifyUsers(NhanVien::activeQcIdsByKho($maKhoNhan, Auth::staffId()), 'Có lô hàng cần kiểm tra chất lượng',
                'Phiếu tiếp nhận ' . $r['maPhieuTiepNhan'] . ' có ' . count($r['lo']) . ' lô hàng chờ kiểm tra tại kho ' . $maKhoNhan . '.', 'chat-luong', 'warning');
        } catch (\Throwable $ex) {
            // Thông báo chỉ là phần phụ, không làm hỏng việc tiếp nhận đã ghi nhận
        }
        $this->flash('success', 'Tiếp nhận hàng thành công. Phiếu tiếp nhận ' . $r['maPhieuTiepNhan'] . ' đã tạo ' . count($r['lo']) . ' lô hàng (' . implode(', ', $r['lo']) . ') chờ kiểm tra chất lượng.');
        $this->redirect('tiep-nhan');
    }

    /* ------------------------------ D-22: chỉ định kho nhận ------------------------------ */

    /** POST tiep-nhan/chi-dinh-kho — chỉ định kho nhận cho chứng từ (mỗi chứng từ một kho). */
    public function designate(): void
    {
        $so = $this->postString('soChungTu');
        $maKho = $this->postString('maKho');

        try {
            TiepNhan::designateKho($so, $maKho, $this->assignmentScope());
            $this->flash('success', 'Đã chỉ định kho ' . $maKho . ' nhận chứng từ ' . $so . '.');
        } catch (\Throwable $ex) {
            $this->flash('error', $ex instanceof \RuntimeException
                ? $ex->getMessage()
                : 'Không thể chỉ định kho nhận. Vui lòng thử lại.');
        }
        $this->redirect('tiep-nhan');
    }

    /** Phạm vi chỉ định kho: null = Quản trị viên; 'K...' = kho của Quản lý kho; '-1' = bị từ chối. */
    private function assignmentScope(): ?string
    {
        if (current_role() === ROLE_ADMIN) {
            return null;
        }
        $scope = (string)($this->kho() ?? '');
        return $scope === '' ? '-1' : $scope;
    }

    /* ------------------------------ Hiển thị ------------------------------ */

    private function showList(): void
    {
        $q = (string)Request::get('q');
        $loai = (string)Request::get('loai');
        $maKhoLoc = (string)Request::get('maKho');
        $page = max(1, (int)Request::get('page', 1));
        $perPage = (int)config('per_page', 10);
        $rows = [];
        $error = null;
        $invalid = null;
        $scopeKho = $this->kho();
        $warehouseStaffCanReceiveFactoryRequests = Auth::role() === ROLE_WAREHOUSE && $scopeKho !== null && $scopeKho !== '';
        $khoMap = DanhMuc::kho();
        if ($scopeKho !== null && !$warehouseStaffCanReceiveFactoryRequests) $khoMap = array_intersect_key($khoMap, [$scopeKho => true]);
        if (!preg_match('/^[A-Za-z0-9\s._\-]{0,40}$/', $q)) {
            $invalid = 'Số chứng từ không hợp lệ. Vui lòng nhập lại.';
        } elseif (!in_array($loai, ['', TiepNhan::NCC, TiepNhan::XUONG], true)) {
            $invalid = 'Loại chứng từ không hợp lệ.';
        } elseif ($maKhoLoc !== '' && !isset($khoMap[$maKhoLoc])) {
            $invalid = 'Kho nhận không nằm trong phạm vi được xem.';
        } else {
            try {
                $rows = TiepNhan::pending($q, $scopeKho, $loai, $maKhoLoc, $warehouseStaffCanReceiveFactoryRequests);
            } catch (\Throwable $ex) {
                $error = 'Không thể tải danh sách chứng từ chờ tiếp nhận.';
            }
        }
        $total = count($rows);
        $page = min($page, max(1, (int)ceil($total / $perPage)));

        // D-22: danh mục kho được phép chỉ định (Quản trị viên: tất cả; Quản lý kho: kho mình)
        $khoOptions = [];
        foreach ($khoMap as $ma => $ten) {
            $khoOptions[] = ['maKho' => (string)$ma, 'tenKho' => (string)$ten];
        }
        $canCreateRequest = false;
        if (Auth::role() === ROLE_WAREHOUSE) {
            try { TiepNhan::distributionRequestOptions((string)Auth::staffId()); $canCreateRequest = true; }
            catch (\Throwable $ex) { $canCreateRequest = false; }
        }

        $this->render('tiep-nhan/index', [
            'step'    => 'list',
            'q'       => $q,
            'loai'    => $loai,
            'maKhoLoc' => $maKhoLoc,
            'rows'    => array_slice($rows, ($page - 1) * $perPage, $perPage),
            'total'   => $total,
            'page'    => $page,
            'perPage' => $perPage,
            'error'   => $error,
            'invalid' => $invalid,
            'canReceive' => can('tiep-nhan', 'create'),
            'canAssign'  => can('tiep-nhan', 'assign'),
            'khoOptions' => $khoOptions,
            'canCreateRequest' => $canCreateRequest,
        ], [
            'title'      => 'Tiếp nhận hàng vào kho',
            'subtitle'   => 'Phiếu nhà cung cấp vào kho được giao; yêu cầu từ xưởng sẽ tự gắn vào kho của nhân viên xác nhận.',
            'module'     => 'tiep-nhan',
            'breadcrumb' => [['Tiếp nhận hàng vào kho', null]],
        ]);
    }

    private function showForm(array $ct, array $values, array $errors): void
    {
        $this->renderStep('form', $ct, $values, $errors);
    }

    private function renderStep(string $step, array $ct, array $values, array $errors): void
    {
        $khoNhan = $ct['loai'] === TiepNhan::XUONG
            ? $this->kho()
            : (string)($ct['maKhoNhan'] ?? '');
        $viTri = TiepNhan::viTriTam($khoNhan);
        $this->render('tiep-nhan/index', [
            'step'      => $step,
            'ct'        => $ct,
            'values'    => $values,
            'errors'    => $errors,
            'viTriOptions' => $viTri,
            'viTriNhan' => $viTri[$values['vi_tri']] ?? $values['vi_tri'],
            'nguoiNhan' => (string)(Auth::user()['hoTen'] ?? ''),
            'loaiLabel' => $ct['loai'] === TiepNhan::NCC ? 'Phiếu giao hàng nhà cung cấp' : 'Phiếu yêu cầu nhập thành phẩm',
        ], [
            'title'      => 'Tiếp nhận hàng vào kho',
            'subtitle'   => 'Chứng từ ' . $ct['soChungTu'] . ($ct['loai'] === TiepNhan::XUONG
                ? ' — kho nhận sẽ tự lấy theo nhân viên xác nhận'
                : (!empty($ct['tenKhoNhan']) ? ' — tiếp nhận vào ' . $ct['tenKhoNhan'] : $this->khoNote())),
            'module'     => 'tiep-nhan',
            'breadcrumb' => [['Tiếp nhận hàng vào kho', 'tiep-nhan'], ['Tiếp nhận chứng từ ' . $ct['soChungTu'], null]],
        ]);
    }

    /* ------------------------------ Dữ liệu ------------------------------ */

    /** Phạm vi kho của người dùng: null = không giới hạn; '' = chưa gán kho (không có vị trí nào); 'K...' = kho của mình. */
    private function kho(): ?string
    {
        return PhamViKho::maKho();
    }

    private function khoNote(): string
    {
        $ten = PhamViKho::tenKho();
        return $ten === null ? '' : ' — tiếp nhận vào ' . $ten;
    }

    /** Đọc chứng từ cần tiếp nhận; không hợp lệ thì báo lỗi và quay về danh sách. */
    private function loadDocument(string $so): array
    {
        $fail = 'Không thể tiếp nhận hàng do không có chứng từ giao hàng hợp lệ';
        try {
            $ct = TiepNhan::chungTu($so);
        } catch (\Throwable $ex) {
            $ct = null;
            $fail = 'Không thể tải chứng từ. Vui lòng thử lại.';
        }
        if (!$ct || !$ct['conHieuLuc'] || !$ct['dong']) {
            $this->flash('error', $fail);
            $this->redirect('tiep-nhan');
            return [];
        }
        // Chỉ yêu cầu từ xưởng được chia sẻ cho toàn bộ nhân viên kho; phiếu NCC vẫn thuộc kho được giao.
        if (Auth::role() === ROLE_WAREHOUSE && $ct['loai'] === TiepNhan::NCC
            && (string)$ct['maKhoNhan'] !== (string)$this->kho()) {
            $this->flash('error', 'Phiếu giao nhà cung cấp không thuộc kho bạn phụ trách.');
            $this->redirect('tiep-nhan');
            return [];
        }
        return $ct;
    }

    private function defaults(array $ct): array
    {
        $lines = [];
        foreach ($ct['dong'] as $id => $l) {
            $nsx = $l['nsxNCC'] ?: date('Y-m-d');
            $hsd = $l['hsdNCC'] ?: ($l['hanChuan'] !== null ? date('Y-m-d', strtotime($nsx . ' +' . (int)$l['hanChuan'] . ' days')) : '');
            $lines[$id] = ['chon' => '1', 'sl' => $this->num($l['conLai']), 'nsx' => $nsx, 'hsd' => (string)$hsd];
        }
        return ['vi_tri' => '', 'ghi_chu' => '', 'lines' => $lines];
    }

    private function num(float $n): string
    {
        return rtrim(rtrim(number_format($n, 3, '.', ''), '0'), '.');
    }

    /**
     * Đọc & kiểm tra dữ liệu gửi lên cho cả bước xác nhận và bước lưu.
     * @return array [chứng từ, giá trị form, dòng được chọn đã chuẩn hóa, lỗi]
     */
    private function prepare(): array
    {
        $ct = $this->loadDocument((string)Request::post('chung_tu'));
        $values = ['vi_tri' => (string)Request::post('vi_tri'), 'ghi_chu' => (string)Request::post('ghi_chu'), 'lines' => []];
        $errors = [];

        $allowed = TiepNhan::viTriTam($this->kho());
        if ($values['vi_tri'] === '') {
            $errors['vi_tri'] = 'Vui lòng chọn vị trí lưu trữ tạm.';
        } elseif (!isset($allowed[$values['vi_tri']])) {
            $errors['vi_tri'] = 'Vị trí lưu trữ tạm không hợp lệ hoặc không còn ở trạng thái sử dụng.';
        }
        if (mb_strlen($values['ghi_chu']) > 255) {
            $errors['ghi_chu'] = 'Ghi chú tối đa 255 ký tự.';
        }

        $post = isset($_POST['lines']) && is_array($_POST['lines']) ? $_POST['lines'] : [];
        $chon = [];
        foreach ($ct['dong'] as $id => $line) {
            $in = isset($post[$id]) && is_array($post[$id]) ? $post[$id] : [];
            $row = [
                'chon' => !empty($in['chon']) ? '1' : '',
                'sl'   => trim((string)($in['sl'] ?? '')),
                'nsx'  => trim((string)($in['nsx'] ?? '')),
                'hsd'  => trim((string)($in['hsd'] ?? '')),
            ];
            $values['lines'][$id] = $row;
            if ($row['chon'] === '') {
                if ($ct['loai'] === TiepNhan::XUONG) {
                    $errors['line'][$id] = 'Yêu cầu từ xưởng được ghi nhận một lần; cần tiếp nhận đủ các dòng trong phiếu.';
                }
                continue;
            }
            $sl = str_replace(',', '.', $row['sl']);
            if ($line['trangThaiHang'] !== HangHoa::TT_DANG_DUNG) {
                $errors['line'][$id] = 'Hàng hóa đã ngừng sử dụng, không thể tiếp nhận.';
            } elseif ($sl === '' || !is_numeric($sl) || (float)$sl <= 0) {
                $errors['line'][$id] = 'Số lượng thực nhận phải là số lớn hơn 0.';
            } elseif ((float)$sl > $line['conLai'] + 0.0005) {
                $errors['line'][$id] = 'Số lượng thực nhận không được vượt quá ' . $this->num($line['conLai']) . ' ' . $line['donViTinh'] . ' còn phải nhận.';
            } elseif ($ct['loai'] === TiepNhan::XUONG && abs((float)$sl - (float)$line['conLai']) > 0.0005) {
                $errors['line'][$id] = 'Yêu cầu từ xưởng không theo dõi số lượng nhận từng phần; nhập đủ ' . $this->num((float)$line['conLai']) . ' ' . $line['donViTinh'] . '.';
            } elseif (($row['nsx'] !== '' && !$this->isDate($row['nsx'])) || ($row['hsd'] !== '' && !$this->isDate($row['hsd']))) {
                $errors['line'][$id] = 'Ngày sản xuất / hạn sử dụng không hợp lệ.';
            } else {
                try {
                    [$nsx, $hsd] = TiepNhan::resolveDates($line, $row['nsx'] ?: null, $row['hsd'] ?: null);
                    $chon[$id] = ['sl' => (float)$sl, 'nsx' => $nsx, 'hsd' => $hsd];
                } catch (\RuntimeException $ex) {
                    $errors['line'][$id] = $ex->getMessage();
                }
            }
        }
        if (!$chon && empty($errors['line'])) {
            $errors['_form'] = 'Vui lòng chọn ít nhất một dòng hàng để tiếp nhận.';
        }
        return [$ct, $values, $chon, $errors];
    }

    private function isDate(string $s): bool
    {
        $d = \DateTime::createFromFormat('Y-m-d', $s);
        return $d && $d->format('Y-m-d') === $s;
    }
}
