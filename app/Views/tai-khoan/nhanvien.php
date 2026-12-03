<?php
/**
 * Quản lý nhân sự (Batch 11).
 * Biến: $rows, $total, $page, $per, $filters, $vaiTroOptions, $khoOptions, $error, $old.
 */
?>
<?php if (!empty($error)): ?>
    <?php render_alert('error', $error); ?>
<?php endif; ?>

<?php render_search_form([
    'q' => ['label' => 'Tìm kiếm', 'type' => 'text', 'placeholder' => 'Mã, họ tên, số điện thoại'],
    'vaiTro' => ['label' => 'Vai trò', 'type' => 'select', 'options' => $vaiTroOptions],
    'maKho' => ['label' => 'Kho', 'type' => 'select', 'options' => $khoOptions],
    'trangThai' => ['label' => 'Trạng thái', 'type' => 'select', 'options' => [
        \App\Models\NhanVien::STATUS_WORKING => 'Đang làm việc',
        \App\Models\NhanVien::STATUS_LEAVE => 'Đang tạm nghỉ',
        \App\Models\NhanVien::STATUS_QUIT => 'Đã nghỉ việc',
    ]],
], $filters, route('tai-khoan/nhanvien')); ?>

<?php if (can('tai-khoan', 'create')): ?>
<div class="card">
    <div class="card-head"><h3>Thêm nhân viên</h3></div>
    <p class="muted">Quản lý kho / Nhân viên kho <strong>bắt buộc</strong> phải chọn kho. Quản trị viên, Ban giám đốc và QC không gán kho cố định (QC dùng phân công kho).</p>

    <form method="post" action="<?= e(route('tai-khoan/nhanvien/store')) ?>" data-validate novalidate>
        <?= csrf_field() ?>
        <div class="form-grid">
            <div class="field">
                <label for="hoTen">Họ tên <span class="req">*</span></label>
                <input type="text" id="hoTen" name="hoTen" maxlength="60" required value="<?= e($old['hoTen']) ?>">
            </div>
            <div class="field">
                <label for="soDienThoai">Số điện thoại <span class="req">*</span></label>
                <input type="text" id="soDienThoai" name="soDienThoai" pattern="[0-9]{9,15}" maxlength="15" required value="<?= e($old['soDienThoai']) ?>">
            </div>
            <div class="field">
                <label for="email">Email</label>
                <input type="email" id="email" name="email" maxlength="100" value="<?= e($old['email']) ?>">
            </div>
            <div class="field">
                <label for="chucVu">Chức vụ</label>
                <input type="text" id="chucVu" name="chucVu" maxlength="50" value="<?= e($old['chucVu']) ?>" placeholder="VD: Quản lý kho nguyên liệu">
            </div>
            <div class="field">
                <label for="vaiTro">Vai trò <span class="req">*</span></label>
                <select id="vaiTro" name="vaiTro" required>
                    <option value="">— Chọn vai trò —</option>
                    <?php foreach (\App\Models\NhanVien::ROLES as $vt): ?>
                        <option value="<?= e($vt) ?>" <?= $old['vaiTro'] === $vt ? 'selected' : '' ?>><?= e($vt) ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="field">
                <label for="maKho">Kho làm việc</label>
                <select id="maKho" name="maKho">
                    <option value="">— Không gán kho —</option>
                    <?php foreach ($khoOptions as $ma => $ten): ?>
                        <option value="<?= e((string)$ma) ?>" <?= $old['maKho'] === (string)$ma ? 'selected' : '' ?>><?= e((string)$ma . ' — ' . $ten) ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
        </div>

        <div class="field">
            <label>
                <input type="checkbox" name="taoTaiKhoan" value="1" <?= $old['taoTaiKhoan'] === '1' ? 'checked' : '' ?>>
                Cấp tài khoản đăng nhập ngay
            </label>
        </div>

        <div class="form-grid">
            <div class="field">
                <label for="tenDangNhap">Tên đăng nhập</label>
                <input type="text" id="tenDangNhap" name="tenDangNhap" pattern="[a-z0-9._-]{3,50}" maxlength="50" value="<?= e($old['tenDangNhap']) ?>">
            </div>
            <div class="field">
                <label for="matKhau">Mật khẩu</label>
                <input type="password" id="matKhau" name="matKhau" minlength="6" autocomplete="new-password">
            </div>
        </div>

        <div class="page-actions">
            <button type="submit" class="btn btn-primary">Thêm nhân viên</button>
            <a class="btn btn-ghost" href="<?= e(route('tai-khoan/phancong')) ?>">Phân công QC – kho</a>
        </div>
    </form>
</div>
<?php endif; ?>


<div class="card">
    <div class="card-head">
        <h3>Danh sách nhân sự</h3>
        <span class="muted"><?= fmt_number($total) ?> nhân viên</span>
    </div>
    <?php
    render_data_table([
        'maNhanVien'  => ['label' => 'Mã NV'],
        'hoTen'       => ['label' => 'Họ tên'],
        'vaiTro'      => ['label' => 'Vai trò'],
        'tenKho'      => ['label' => 'Kho làm việc', 'render' => fn($r) => (string)($r['maKho'] ?? '') !== ''
            ? e((string)$r['maKho'] . ' — ' . (string)($r['tenKho'] ?? ''))
            : '<span class="muted">— (không gán kho)</span>'],
        'soDienThoai' => ['label' => 'Điện thoại'],
        'trangThai'   => ['label' => 'Trạng thái', 'render' => fn($r) => (string)$r['trangThai'] === \App\Models\NhanVien::STATUS_WORKING
            ? '<span class="badge badge-ok">Đang làm việc</span>'
            : '<span class="badge badge-warn">' . e((string)$r['trangThai']) . '</span>'],
        'tenDangNhap' => ['label' => 'Tài khoản', 'render' => fn($r) => !empty($r['tenDangNhap'])
            ? e((string)$r['tenDangNhap'])
            : '<span class="badge badge-warn">Chưa có</span>'],
    ], $rows, [
        'stt'   => true,
        'empty' => 'Không có nhân viên phù hợp với điều kiện lọc.',
        'actions' => function ($r) {
            if (!can('tai-khoan', 'edit')) {
                return '<span class="muted">—</span>';
            }
            return '<a class="btn btn-sm" href="' . e(route('tai-khoan/nhanvien/edit', ['id' => $r['maNhanVien']])) . '">Sửa vai trò/kho</a>';
        },
    ]);
    render_pagination($page, $total, $per, route('tai-khoan/nhanvien'));
    ?>
</div>
