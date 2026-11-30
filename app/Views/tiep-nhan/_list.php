<?php
/** Danh sách chứng từ chờ tiếp nhận. Biến: $q, $rows, $total, $page, $perPage, $error, $invalid, $canReceive. */
if ($error) {
    render_alert('error', $error);
}
if ($invalid) {
    render_alert('warning', $invalid);
}
render_search_form([
    'q' => ['label' => 'Số chứng từ', 'type' => 'text', 'placeholder' => 'VD: PG2611010001'],
], ['q' => $q], route('tiep-nhan'));
?>
<div class="card">
    <div class="card-head"><b>Chứng từ chờ tiếp nhận</b><span class="muted"><?= fmt_number($total) ?> chứng từ</span></div>
    <?php
    render_data_table([
        'soChungTu' => 'Số chứng từ',
        'loai'      => ['label' => 'Loại chứng từ', 'render' => fn($r) => e($r['loai'] === 'ncc' ? 'Phiếu giao hàng NCC' : 'Yêu cầu nhập thành phẩm')],
        'nguonGiao' => 'Nhà cung cấp / Xưởng giao',
        'ngayGiao'  => ['label' => 'Ngày giao', 'render' => fn($r) => e(fmt_date($r['ngayGiao']))],
        'tenKhoNhan' => ['label' => 'Kho nhận', 'render' => fn($r) => !empty($r['maKhoNhan'])
            ? e((string)$r['maKhoNhan'] . ' — ' . (string)$r['tenKhoNhan'])
            : '<span class="badge badge-warn">Chưa chỉ định</span>'],
        'tinhTrang' => ['label' => 'Tình trạng', 'render' => fn($r) => '<span class="badge ' . ($r['tinhTrang'] === 'Chờ tiếp nhận' ? 'badge-warn' : 'badge-info') . '">' . e($r['tinhTrang']) . '</span>'],
    ], $rows, [
        'empty'   => $invalid ? 'Vui lòng nhập lại số chứng từ.' : ($q !== '' ? 'Không tìm thấy chứng từ chờ tiếp nhận phù hợp.' : 'Hiện không có chứng từ nào chờ tiếp nhận.'),
        'actions' => function ($r) use ($canReceive, $canAssign, $khoOptions) {
            // Chưa chỉ định kho nhận: cho phép Quản trị viên / Quản lý kho chỉ định ngay tại dòng
            if (empty($r['maKhoNhan'])) {
                if (!$canAssign || !$khoOptions) {
                    return '<span class="text-muted">Chờ chỉ định kho</span>';
                }
                $html = '<form method="post" action="' . e(route('tiep-nhan/chi-dinh-kho')) . '" class="inline-form">'
                    . csrf_field()
                    . '<input type="hidden" name="soChungTu" value="' . e((string)$r['soChungTu']) . '">'
                    . '<select name="maKho" required>';
                foreach ($khoOptions as $k) {
                    $html .= '<option value="' . e((string)$k['maKho']) . '">' . e((string)$k['maKho'] . ' — ' . (string)($k['tenKho'] ?? '')) . '</option>';
                }
                $html .= '</select> <button type="submit" class="btn btn-sm btn-primary"'
                    . ' data-confirm="Chỉ định kho đã chọn nhận chứng từ ' . e((string)$r['soChungTu']) . '? Sau khi chỉ định không đổi được sang kho khác.">Chỉ định kho</button>'
                    . '</form>';
                return $html;
            }

            return $canReceive
                ? '<a class="btn btn-sm btn-primary" href="' . e(route('tiep-nhan', ['chung_tu' => $r['soChungTu']])) . '">Tiếp nhận</a>'
                : '';
        },
    ]);
    render_pagination($page, $total, $perPage, route('tiep-nhan'));
    ?>
</div>
