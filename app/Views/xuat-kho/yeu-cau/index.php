<?php
/**
 * UC20 — Tra cứu yêu cầu xuất kho.
 * Biến: $rows, $total, $page, $per.
 */
?>
<div class="xk-search">
<?php
render_search_form([
    'q' => ['label' => 'Từ khóa', 'placeholder' => 'Mã yêu cầu, lý do, người lập, khách hàng'],
    'trangThai' => ['label' => 'Trạng thái', 'type' => 'select', 'options' => xuat_kho_status_options()],
    'loaiYeuCauXuat' => ['label' => 'Loại yêu cầu', 'type' => 'select', 'options' => xuat_kho_type_options()],
    'tuNgay' => ['label' => 'Từ ngày', 'type' => 'date'],
    'denNgay' => ['label' => 'Đến ngày', 'type' => 'date'],
], $_GET);
?>
</div>

<?php
$meId = (string)(current_user()['maNhanVien'] ?? '');
$isAdmin = current_role() === ROLE_ADMIN;
?>
<div class="card xk-requests">
<div class="card-head"><h2>Danh sách yêu cầu xuất kho</h2></div>
<?php
render_data_table([
    'maYeuCauXuat' => [
        'label' => 'Mã yêu cầu',
        'render' => fn($r) => '<b>' . e($r['maYeuCauXuat']) . '</b>',
    ],
    'tenNhanVienLap' => ['label' => 'Người lập'],
    'ngayYeuCau' => ['label' => 'Ngày yêu cầu', 'render' => fn($r) => e(fmt_datetime($r['ngayYeuCau']))],
    'trangThai' => ['label' => 'Trạng thái', 'render' => fn($r) => xuat_kho_status_badge((string)$r['trangThai'])],
], $rows, [
    'stt' => true,
    'empty' => 'Không có yêu cầu xuất kho phù hợp.',
    'actions' => function ($r) use ($meId, $isAdmin) {
        $links = [];
        $status = (string)$r['trangThai'];
        $id = (string)$r['maYeuCauXuat'];

        $links[] = '<a class="btn btn-sm" href="' . e(route('xuat-kho/yeu-cau/detail', ['id' => $id])) . '">Chi tiết</a>';

        if ($status === \App\Models\PhieuYeuCauXuatKho::STATUS_PENDING
            && can('xuat-kho', 'request')
            && ($isAdmin || (string)$r['maNhanVienLap'] === $meId)) {
            $links[] = '<a class="btn btn-sm" href="' . e(route('xuat-kho/yeu-cau/edit', ['id' => $id])) . '">Sửa</a>';
        }
        if ($status === \App\Models\PhieuYeuCauXuatKho::STATUS_PENDING && can('xuat-kho', 'approve')) {
            $links[] = '<a class="btn btn-sm" href="' . e(route('xuat-kho/yeu-cau/approve', ['id' => $id])) . '">Duyệt</a>';
        }
        if ($status === \App\Models\PhieuYeuCauXuatKho::STATUS_PENDING && can('xuat-kho', 'approve-director')) {
            $links[] = '<a class="btn btn-sm" href="' . e(route('xuat-kho/yeu-cau/approve-director', ['id' => $id])) . '">Duyệt (BGĐ)</a>';
        }
        if (in_array($status, [\App\Models\PhieuYeuCauXuatKho::STATUS_PENDING, \App\Models\PhieuYeuCauXuatKho::STATUS_APPROVED], true)
            && can('xuat-kho', 'fefo')) {
            $links[] = '<a class="btn btn-sm" href="' . e(route('xuat-kho/fefo', ['id' => $id])) . '">FEFO</a>';
        }
        if ($status === \App\Models\PhieuYeuCauXuatKho::STATUS_APPROVED && can('xuat-kho', 'issue')) {
            $links[] = '<a class="btn btn-sm btn-primary" href="' . e(route('xuat-kho/phieu-xuat', ['id' => $id])) . '">Lập phiếu xuất</a>';
        }

        return '<span class="xk-action-buttons">' . implode('', $links) . '</span>';
    },
]);
?>
<?php render_pagination($page, $total, $per); ?>
</div>
