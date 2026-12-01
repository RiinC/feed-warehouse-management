<?php
namespace App\Controllers;

use App\Models\DanhMuc;
use App\Models\ThongKe;
use Core\Request;

/**
 * ThongKeController — KPI tổng quan và báo cáo hạn sử dụng/FEFO (G-04).
 * Phạm vi kho áp qua warehouseScope(): null = toàn hệ thống; 'K...' = kho người dùng.
 */
class ThongKeController extends Controller
{
    /** GET thong-ke — KPI tổng quan theo phạm vi kho. */
    public function index(): void
    {
        $scope = $this->warehouseScope();
        $kpi = [];
        $error = '';
        try {
            $kpi = ThongKe::kpi($scope, (int)config('expiry_warning_days', 30));
        } catch (\Throwable $ex) {
            $error = 'Không thể tải số liệu tổng quan.';
        }

        $this->render('thong-ke/index', [
            'kpi'   => $kpi,
            'scope' => $scope,
            'error' => $error,
        ], [
            'title'      => 'Tổng quan KPI',
            'module'     => 'bao-cao',
            'breadcrumb' => [['Báo cáo', 'bao-cao'], ['Tổng quan KPI', null]],
        ]);
    }

    /** GET bao-cao/han-su-dung — báo cáo hạn sử dụng / FEFO. */
    public function expiryFefo(): void
    {
        $scope = $this->warehouseScope();
        $filters = [
            'maKho'        => self::queryString('maKho'),
            'loaiHangHoa'  => self::queryString('loaiHangHoa'),
            'trangThaiHan' => self::queryString('trangThaiHan'),
        ];

        $report = ['rows' => [], 'thongKe' => [], 'tongDong' => 0];
        $error = '';
        try {
            $report = ThongKe::expiryFefo($filters, $scope, (int)config('expiry_warning_days', 30));
        } catch (\Throwable $ex) {
            $error = 'Không thể tải báo cáo hạn sử dụng.';
        }

        $khoOptions = $scope === null ? DanhMuc::kho() : [];

        $this->render('thong-ke/expiry-fefo', [
            'rows'        => $report['rows'],
            'thongKe'     => $report['thongKe'],
            'tongDong'    => $report['tongDong'],
            'filters'     => $filters,
            'khoOptions'  => $khoOptions,
            'nhomOptions' => DanhMuc::loaiHangHoa(),
            'hanLabels'   => ThongKe::hanLabels(),
            'scope'       => $scope,
            'error'       => $error,
        ], [
            'title'      => 'Báo cáo hạn sử dụng (FEFO)',
            'module'     => 'bao-cao',
            'breadcrumb' => [['Báo cáo', 'bao-cao'], ['Hạn sử dụng (FEFO)', null]],
        ]);
    }

    /** Giá trị query string dạng chuỗi (bỏ qua mảng/kiểu lạ như ?maKho[]=x). */
    private static function queryString(string $key): string
    {
        $value = Request::get($key, '');
        return is_scalar($value) ? trim((string)$value) : '';
    }
}
