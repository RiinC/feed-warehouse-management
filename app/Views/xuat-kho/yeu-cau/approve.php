<?php
/**
 * UC21 — Xem và phê duyệt/từ chối yêu cầu xuất kho.
 * Biến: $request (null nếu chưa chọn), $details, $pending, $error, $isDirector.
 */
$isDirector    = !empty($isDirector);
$approveRoute  = $isDirector ? 'xuat-kho/yeu-cau/approve-director' : 'xuat-kho/yeu-cau/approve';
$approveSave   = $isDirector ? 'xuat-kho/yeu-cau/approve-director/save' : 'xuat-kho/yeu-cau/approve/save';
?>
<?php if ($request === null): ?>
    <div class="card">
        <div class="card-head"><h3>Yêu cầu đang chờ duyệt</h3></div>
        <?php
        render_data_table([
            'maYeuCauXuat' => ['label' => 'Mã yêu cầu'],
            'loaiYeuCauXuat' => ['label' => 'Loại'],
            'tenNhanVienLap' => ['label' => 'Người lập'],
            'ngayYeuCau' => ['label' => 'Ngày yêu cầu', 'render' => fn($r) => e(fmt_datetime($r['ngayYeuCau']))],
            'trangThai' => ['label' => 'Trạng thái', 'render' => fn($r) => xuat_kho_status_badge((string)$r['trangThai'])],
        ], $pending, [
            'stt' => true,
            'empty' => 'Không có yêu cầu nào đang chờ duyệt.',
            'actions' => fn($r) => '<a class="btn btn-sm btn-primary" href="'
                . e(route($approveRoute, ['id' => $r['maYeuCauXuat']])) . '">Xem &amp; duyệt</a>',
        ]);
        ?>
    </div>
<?php else: ?>
    <?php if ($error !== ''): ?>
        <?php render_alert('error', $error); ?>
    <?php endif; ?>

    <div class="xk-approve-page">
        <?php partial('xuat-kho/_request-info', ['request' => $request, 'detailMode' => true]); ?>
        <?php partial('xuat-kho/_details-table', ['details' => $details, 'detailMode' => true]); ?>

        <div class="card xk-approve-actions-card">
            <div class="card-head"><h3>Quyết định phê duyệt</h3></div>

            <form method="post" action="<?= e(route($approveSave)) ?>">
                <?= csrf_field() ?>
                <input type="hidden" name="maYeuCauXuat" value="<?= e($request['maYeuCauXuat']) ?>">
                <input type="hidden" name="action" value="approve">
                <div class="page-actions xk-approve-actions">
                    <button type="submit" class="btn btn-primary"
                            data-confirm="Xác nhận phê duyệt yêu cầu này?">Phê duyệt</button>
                    <button type="button" class="btn btn-danger" id="showRejectForm">Từ chối</button>
                    <a class="btn btn-ghost" href="<?= e(route('xuat-kho/yeu-cau')) ?>">Hủy</a>
                </div>
            </form>

            <form id="rejectForm" class="xk-reject-form" method="post"
                  action="<?= e(route($approveSave)) ?>" hidden data-validate novalidate>
                <?= csrf_field() ?>
                <input type="hidden" name="maYeuCauXuat" value="<?= e($request['maYeuCauXuat']) ?>">
                <input type="hidden" name="action" value="reject">
                <div class="field">
                    <label for="lyDoTuChoi">Lý do từ chối</label>
                    <textarea id="lyDoTuChoi" name="lyDoTuChoi" rows="4" maxlength="200"
                              placeholder="Nhập lý do từ chối yêu cầu" required></textarea>
                </div>
                <div class="page-actions">
                    <button type="submit" class="btn btn-danger"
                            data-confirm="Xác nhận từ chối yêu cầu này?">Xác nhận từ chối</button>
                    <button type="button" class="btn btn-ghost" id="cancelRejectForm">Hủy</button>
                </div>
            </form>
        </div>
    </div>

    <script>
    (function () {
        var showButton = document.getElementById('showRejectForm');
        var rejectForm = document.getElementById('rejectForm');
        var cancelButton = document.getElementById('cancelRejectForm');
        var reason = document.getElementById('lyDoTuChoi');
        if (!showButton || !rejectForm || !cancelButton || !reason) return;

        showButton.addEventListener('click', function () {
            rejectForm.hidden = false;
            reason.focus();
            rejectForm.scrollIntoView({ behavior: 'smooth', block: 'nearest' });
        });

        cancelButton.addEventListener('click', function () {
            reason.value = '';
            rejectForm.hidden = true;
            showButton.focus();
        });
    })();
    </script>
<?php endif; ?>
