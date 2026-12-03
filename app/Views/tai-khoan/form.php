<?php
/**
 * Form cấp / sửa tài khoản.
 * Biến: $account (?array), $staff (mảng nhân viên chưa có tài khoản), $error, $old, $action.
 */
$isEdit = $account !== null;
?>
<?php if ($error !== ''): ?>
    <?php render_alert('error', $error); ?>
<?php endif; ?>

<div class="card">
    <div class="card-head"><h3><?= $isEdit ? 'Thông tin tài khoản' : 'Cấp tài khoản cho nhân viên' ?></h3></div>

    <?php if ($isEdit): ?>
        <dl class="detail-grid">
            <dt>Nhân viên</dt><dd><strong><?= e($account['hoTen']) ?></strong> (<?= e($account['maNhanVien']) ?>)</dd>
            <dt>Vai trò</dt><dd><?= e($account['vaiTro']) ?></dd>
            <dt>Kho phụ trách</dt><dd><?= e((string)($account['maKho'] ?? '—')) ?></dd>
            <dt>Trạng thái</dt><dd><?= e($account['trangThai']) ?></dd>
            <dt>Ngày tạo</dt><dd><?= e(fmt_datetime($account['ngayTao'])) ?></dd>
            <dt>Đăng nhập gần nhất</dt><dd><?= e($account['lanDangNhapCuoi'] ? fmt_datetime($account['lanDangNhapCuoi']) : '—') ?></dd>
        </dl>
    <?php endif; ?>

    <form method="post" action="<?= e(route($action)) ?>" data-validate novalidate>
        <?= csrf_field() ?>
        <?php if ($isEdit): ?>
            <input type="hidden" name="maTaiKhoan" value="<?= e((string)$account['maTaiKhoan']) ?>">
        <?php endif; ?>

        <div class="form-grid">
            <?php if (!$isEdit): ?>
                <div class="field full">
                    <label for="maNhanVien">Nhân viên <span class="req">*</span></label>
                    <select id="maNhanVien" name="maNhanVien" required>
                        <option value="">— Chọn nhân viên chưa có tài khoản —</option>
                        <?php foreach ($staff as $s): ?>
                            <option value="<?= e($s['maNhanVien']) ?>" <?= $old['maNhanVien'] === $s['maNhanVien'] ? 'selected' : '' ?>>
                                <?= e($s['maNhanVien'] . ' — ' . $s['hoTen'] . ' (' . $s['vaiTro'] . ($s['maKho'] ? ', ' . $s['maKho'] : '') . ')') ?>
                            </option>
                        <?php endforeach; ?>
                    </select>
                    <?php if (!$staff): ?>
                        <small class="muted">Tất cả nhân viên đang làm việc đã có tài khoản.</small>
                    <?php endif; ?>
                </div>
            <?php endif; ?>

            <div class="field">
                <label for="tenDangNhap">Tên đăng nhập <span class="req">*</span></label>
                <input type="text" id="tenDangNhap" name="tenDangNhap" value="<?= e($old['tenDangNhap']) ?>"
                       pattern="[a-z0-9._-]{3,50}" maxlength="50" required
                       placeholder="VD: qlkho07">
                <small class="muted">3–50 ký tự: chữ thường, số, dấu . _ -</small>
            </div>
        </div>

        <?php if (!$isEdit): ?>
            <div class="form-grid">
                <div class="field">
                    <label for="matKhau">Mật khẩu <span class="req">*</span></label>
                    <input type="password" id="matKhau" name="matKhau" minlength="6" required autocomplete="new-password">
                </div>
                <div class="field">
                    <label for="matKhau2">Xác nhận mật khẩu <span class="req">*</span></label>
                    <input type="password" id="matKhau2" name="matKhau2" minlength="6" required autocomplete="new-password">
                </div>
            </div>
        <?php endif; ?>

        <div class="page-actions">
            <button type="submit" class="btn btn-primary"><?= $isEdit ? 'Lưu tên đăng nhập' : 'Cấp tài khoản' ?></button>
            <a class="btn btn-ghost" href="<?= e(route('tai-khoan')) ?>">Hủy</a>
        </div>
    </form>
</div>

<?php if ($isEdit): ?>
    <div class="card">
        <div class="card-head"><h3>Đặt lại mật khẩu</h3></div>
        <form method="post" action="<?= e(route('tai-khoan/reset-password')) ?>" data-validate novalidate>
            <?= csrf_field() ?>
            <input type="hidden" name="maTaiKhoan" value="<?= e((string)$account['maTaiKhoan']) ?>">
            <div class="form-grid">
                <div class="field">
                    <label for="matKhauMoi">Mật khẩu mới <span class="req">*</span></label>
                    <input type="password" id="matKhauMoi" name="matKhau" minlength="6" required autocomplete="new-password">
                </div>
                <div class="field">
                    <label for="matKhauMoi2">Xác nhận mật khẩu mới <span class="req">*</span></label>
                    <input type="password" id="matKhauMoi2" name="matKhau2" minlength="6" required autocomplete="new-password">
                </div>
            </div>
            <div class="page-actions">
                <button type="submit" class="btn btn-primary"
                        data-confirm="Đặt lại mật khẩu cho tài khoản <?= e($account['tenDangNhap']) ?>?">Đặt lại mật khẩu</button>
            </div>
        </form>
    </div>
<?php endif; ?>
