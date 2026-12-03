<?php
/**
 * Trang cá nhân — mọi vai trò tự xem/cập nhật thông tin và đổi mật khẩu.
 * Biến: $profile, $old, $error, $ok.
 */
?>
<div class="card">
    <div class="card-head"><h3>Thông tin tài khoản</h3></div>
    <dl class="detail-grid">
        <dt>Mã nhân viên</dt><dd><strong><?= e((string)$profile['maNhanVien']) ?></strong></dd>
        <dt>Tên đăng nhập</dt><dd><?= e((string)$profile['tenDangNhap']) ?></dd>
        <dt>Vai trò</dt><dd><?= e((string)$profile['vaiTro']) ?></dd>
        <dt>Kho làm việc</dt><dd><?= (string)($profile['maKho'] ?? '') !== ''
            ? e((string)$profile['maKho'] . ' — ' . (string)($profile['tenKho'] ?? ''))
            : '<span class="muted">— (QC: theo phân công kho)</span>' ?></dd>
        <dt>Trạng thái</dt><dd><?= e((string)$profile['trangThai']) ?></dd>
        <dt>Ngày tạo</dt><dd><?= e(fmt_datetime((string)$profile['ngayTao'])) ?></dd>
        <dt>Đăng nhập gần nhất</dt><dd><?= e($profile['lanDangNhapCuoi'] ? fmt_datetime((string)$profile['lanDangNhapCuoi']) : '—') ?></dd>
    </dl>
    <p class="muted">Vai trò và kho làm việc do quản trị viên quản lý — liên hệ quản trị nếu cần thay đổi.</p>
</div>

<div class="card">
    <div class="card-head"><h3>Cập nhật thông tin cá nhân</h3></div>
    <form method="post" action="<?= e(route('ca-nhan/cap-nhat')) ?>" data-validate novalidate>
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
            <div class="field full">
                <label for="email">Email</label>
                <input type="email" id="email" name="email" maxlength="100" value="<?= e($old['email']) ?>">
            </div>
        </div>
        <div class="page-actions">
            <button type="submit" class="btn btn-primary">Lưu thông tin</button>
        </div>
    </form>
</div>

<div class="card">
    <div class="card-head"><h3>Đổi mật khẩu</h3></div>
    <form method="post" action="<?= e(route('ca-nhan/doi-mat-khau')) ?>" data-validate novalidate>
        <?= csrf_field() ?>
        <div class="form-grid">
            <div class="field full">
                <label for="matKhauHienTai">Mật khẩu hiện tại <span class="req">*</span></label>
                <input type="password" id="matKhauHienTai" name="matKhauHienTai" required autocomplete="current-password">
            </div>
            <div class="field">
                <label for="matKhauMoi">Mật khẩu mới <span class="req">*</span></label>
                <input type="password" id="matKhauMoi" name="matKhauMoi" minlength="6" required autocomplete="new-password">
            </div>
            <div class="field">
                <label for="matKhauMoi2">Xác nhận mật khẩu mới <span class="req">*</span></label>
                <input type="password" id="matKhauMoi2" name="matKhauMoi2" minlength="6" required autocomplete="new-password">
            </div>
        </div>
        <div class="page-actions">
            <button type="submit" class="btn btn-primary"
                    data-confirm="Đổi mật khẩu đăng nhập? Bạn sẽ dùng mật khẩu mới cho lần đăng nhập sau.">Đổi mật khẩu</button>
        </div>
    </form>
</div>
