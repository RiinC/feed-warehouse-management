<?php
/**
 * Danh sách tài khoản (quản trị hệ thống).
 * Biến: $rows, $total, $page, $per, $filters, $vaiTroOptions.
 */
$meId = (string)(\Core\Auth::user()['maTaiKhoan'] ?? '');
?>
<?php render_search_form([
    'q' => ['label' => 'Tìm kiếm', 'type' => 'text', 'placeholder' => 'Tên đăng nhập, họ tên, mã nhân viên'],
    'vaiTro' => ['label' => 'Vai trò', 'type' => 'select', 'options' => $vaiTroOptions],
    'maKho' => ['label' => 'Kho làm việc', 'type' => 'select', 'options' => $khoOptions],
    'trangThai' => ['label' => 'Trạng thái', 'type' => 'select', 'options' => [
        \App\Models\TaiKhoan::STATUS_ACTIVE => 'Đang hoạt động',
        \App\Models\TaiKhoan::STATUS_LOCKED => 'Đã khóa',
    ]],
], $filters, route('tai-khoan')); ?>

<div class="card">
    <div class="card-head">
        <h3>Danh sách tài khoản</h3>
        <span class="muted"><?= fmt_number($total) ?> tài khoản</span>
    </div>

    <?php
    render_data_table([
        'tenDangNhap' => ['label' => 'Tên đăng nhập'],
        'hoTen'       => ['label' => 'Nhân viên', 'render' => fn($r) => e($r['hoTen']) . ' <span class="muted">(' . e($r['maNhanVien']) . ')</span>'],
        'vaiTro'      => ['label' => 'Vai trò'],
        'maKho'       => ['label' => 'Kho làm việc', 'render' => fn($r) => (string)($r['maKho'] ?? '') !== ''
            ? e((string)$r['maKho'] . ' — ' . (string)($r['tenKho'] ?? ''))
            : '<span class="muted">— (không gán kho)</span>'],
        'trangThai'   => ['label' => 'Trạng thái', 'render' => fn($r) => (string)$r['trangThai'] === \App\Models\TaiKhoan::STATUS_ACTIVE
            ? '<span class="badge badge-ok">Đang hoạt động</span>'
            : '<span class="badge badge-danger">Đã khóa</span>'],
        'lanDangNhapCuoi' => ['label' => 'Đăng nhập gần nhất', 'render' => fn($r) => e($r['lanDangNhapCuoi'] ? fmt_datetime($r['lanDangNhapCuoi']) : '—')],
    ], $rows, [
        'stt'   => true,
        'empty' => 'Không có tài khoản phù hợp với điều kiện lọc.',
        'actions' => function ($r) use ($meId) {
            $id = (string)$r['maTaiKhoan'];
            $active = (string)$r['trangThai'] === \App\Models\TaiKhoan::STATUS_ACTIVE;
            $links = [];

            if (can('tai-khoan', 'edit')) {
                $links[] = '<a class="btn btn-sm" href="' . e(route('tai-khoan/edit', ['id' => $id])) . '">Sửa</a>';
            }
            if (can('tai-khoan', 'lock')) {
                $label = $active ? 'Khóa' : 'Mở khóa';
                $class = $active ? 'btn-sm btn-danger' : 'btn-sm';
                $confirm = $active
                    ? 'Khóa tài khoản ' . e($r['tenDangNhap']) . '? Người dùng sẽ không đăng nhập được.'
                    : 'Mở khóa tài khoản ' . e($r['tenDangNhap']) . '?';
                $links[] = '<form method="post" action="' . e(route('tai-khoan/toggle-status')) . '" class="inline-form">'
                    . csrf_field()
                    . '<input type="hidden" name="maTaiKhoan" value="' . e($id) . '">'
                    . '<button type="submit" class="btn ' . $class . '" data-confirm="' . $confirm . '">' . $label . '</button>'
                    . '</form>';
            }

            return implode('', $links) ?: '<span class="muted">—</span>';
        },
    ]);
    render_pagination($page, $total, $per, route('tai-khoan'));
    ?>
</div>

