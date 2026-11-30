<?php
/**
 * Sửa nhân sự: vai trò, kho, trạng thái, thông tin liên hệ.
 * Biến: $staff, $khoOptions, $vaiTroOptions, $error, $old.
 */
?>
<?php if ($error !== ''): ?>
    <?php render_alert('error', $error); ?>
<?php endif; ?>

<div class="card">
    <div class="card-head"><h3>Nhân sự <?= e($staff['maNhanVien']) ?></h3></div>

    <form method="post" action="<?= e(route('tai-khoan/nhanvien/update')) ?>" data-validate novalidate>
        <?= csrf_field() ?>
        <input type="hidden" name="maNhanVien" value="<?= e((string)$staff['maNhanVien']) ?>">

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
                <input type="text" id="chucVu" name="chucVu" maxlength="50" value="<?= e($old['chucVu']) ?>">
            </div>
            <div class="field">
                <label for="vaiTro">Vai trò <span class="req">*</span></label>
                <select id="vaiTro" name="vaiTro" required>
                    <?php foreach ($vaiTroOptions as $key => $label): ?>
                        <option value="<?= e((string)$key) ?>" <?= $old['vaiTro'] === (string)$key ? 'selected' : '' ?>><?= e($label) ?></option>
                    <?php endforeach; ?>
                </select>
                <small class="muted">Đổi vai trò sẽ thay đổi toàn bộ quyền của người này.</small>
            </div>
            <div class="field">
                <label for="maKho">Kho làm việc</label>
                <select id="maKho" name="maKho">
                    <option value="">— Không gán kho —</option>
                    <?php foreach ($khoOptions as $ma => $ten): ?>
                        <option value="<?= e((string)$ma) ?>" <?= $old['maKho'] === (string)$ma ? 'selected' : '' ?>><?= e((string)$ma . ' — ' . $ten) ?></option>
                    <?php endforeach; ?>
                </select>
                <small class="muted">Bắt buộc với Quản lý kho / Nhân viên kho; phải để trống với vai trò khác.</small>
            </div>
            <div class="field">
                <label for="trangThai">Trạng thái</label>
                <select id="trangThai" name="trangThai">
                    <?php foreach ([
                        \App\Models\NhanVien::STATUS_WORKING => 'Đang làm việc',
                        \App\Models\NhanVien::STATUS_LEAVE => 'Đang tạm nghỉ',
                        \App\Models\NhanVien::STATUS_QUIT => 'Đã nghỉ việc',
                    ] as $key => $label): ?>
                        <option value="<?= e($key) ?>" <?= $old['trangThai'] === $key ? 'selected' : '' ?>><?= e($label) ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
        </div>

        <div class="page-actions">
            <button type="submit" class="btn btn-primary"
                    data-confirm="Lưu thay đổi vai trò/kho của <?= e($staff['hoTen']) ?>? Quyền truy cập sẽ thay đổi ngay.">Lưu thay đổi</button>
            <a class="btn btn-ghost" href="<?= e(route('tai-khoan/nhanvien')) ?>">Hủy</a>
        </div>
    </form>
</div>
