<?php
/**
 * Ma trận phân quyền (chỉ đọc) + hướng dẫn thay đổi quyền.
 * Biến: $matrix (config/permissions.php), $roleLabel (ROLE_LABELS), $roleFromDb (ROLE_FROM_DB).
 */
$roles = [ROLE_ADMIN, ROLE_MANAGER, ROLE_WAREHOUSE, ROLE_INVENTORY, ROLE_DIRECTOR];
$label = fn(string $k): string => (string)($roleLabel[$k] ?? $k);
?>
<div class="card">
    <div class="card-head"><h3>Nguyên tắc phân quyền</h3></div>
    <ul class="muted">
        <li><strong>Quyền chức năng</strong> khai báo tại <code>config/permissions.php</code>, kiểm tra ở Router cho mọi route (GET/POST).</li>
        <li><strong>Phạm vi kho</strong> kiểm tra ở backend: Quản lý kho / Nhân viên kho theo <code>NhanVien.maKho</code>; Nhân viên QC theo bảng <code>PhanCongKho</code> (có thể nhiều kho, chọn kho làm việc trong phiên).</li>
        <li><strong>Quản trị viên</strong> chỉ xem dữ liệu nghiệp vụ; chỉ được các chức năng hệ thống được cấp riêng (quản lý tài khoản, chỉ định kho nhận).</li>
        <li><strong>Không tự duyệt</strong>: người lập phiếu không được duyệt phiếu của chính mình; YCXK do Quản lý kho lập chỉ Ban giám đốc duyệt.</li>
    </ul>
    <div class="page-actions">
        <a class="btn btn-primary" href="<?= e(route('tai-khoan/nhanvien')) ?>">Đổi vai trò / kho nhân sự</a>
        <a class="btn btn-ghost" href="<?= e(route('tai-khoan/phancong')) ?>">Phân công QC – kho</a>
        <a class="btn btn-ghost" href="<?= e(route('tai-khoan')) ?>">Danh sách tài khoản</a>
    </div>
</div>

<div class="card">
    <div class="card-head">
        <h3>Ma trận quyền theo vai trò</h3>
        <span class="muted">✓ = được phép</span>
    </div>
    <div class="table-wrap">
        <table class="table">
            <thead>
                <tr>
                    <th>Module</th>
                    <th>Hành động</th>
                    <?php foreach ($roles as $r): ?>
                        <th><?= e($label($r)) ?></th>
                    <?php endforeach; ?>
                </tr>
            </thead>
            <tbody>
                <?php foreach ($matrix as $module => $actions): ?>
                    <?php foreach ($actions as $action => $allowed): ?>
                        <tr>
                            <td><code><?= e((string)$module) ?></code></td>
                            <td><code><?= e((string)$action) ?></code></td>
                            <?php foreach ($roles as $r): ?>
                                <td><?= in_array($r, (array)$allowed, true) ? '<span class="badge badge-ok">✓</span>' : '<span class="muted">—</span>' ?></td>
                            <?php endforeach; ?>
                        </tr>
                    <?php endforeach; ?>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>
    <p class="muted">Ghi chú: Quản trị viên luôn xem được mọi dữ liệu nghiệp vụ (không hiển thị lặp ở từng dòng); các quyền ghi/duyệt của Quản trị viên chỉ áp dụng khi ma trận cấp riêng.</p>
</div>

<div class="card">
    <div class="card-head"><h3>Vai trò trong CSDL ↔ khóa vai trò</h3></div>
    <div class="table-wrap">
        <table class="table">
            <thead><tr><th>Giá trị <code>NhanVien.vaiTro</code></th><th>Khóa nội bộ</th><th>Nhãn hiển thị</th></tr></thead>
            <tbody>
                <?php foreach ($roleFromDb as $dbLabel => $key): ?>
                    <tr>
                        <td><?= e((string)$dbLabel) ?></td>
                        <td><code><?= e((string)$key) ?></code></td>
                        <td><?= e($label((string)$key)) ?></td>
                    </tr>
                <?php endforeach; ?>
            </tbody>
        </table>
    </div>
</div>
