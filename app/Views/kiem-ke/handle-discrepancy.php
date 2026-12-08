<?php
/**
 * View kiem-ke/handle-discrepancy — UC27: đối chiếu → đề xuất → phê duyệt → thi hành chênh lệch.
 * (Bước chốt/hủy biên bản nằm ở trang chi tiết biên bản — detail.php.)
 * Biến từ KiemKeController::handleDiscrepancy(): $bb, $tienDo, $dong, $phuongAn, $phieu, $bienPhapThua, $bienPhapThieu.
 *
 * Thi hành phương án sẽ sinh PhieuDieuChinhTonKho + cập nhật TonKho + ghi LichSuBienDongTonKho (một giao dịch).
 * Giao diện phẳng, tinh gọn — đồng bộ 100% với detail.php và reconcile.php của module kiểm kê.
 */

/* ============================ 1. CHUẨN BỊ DỮ LIỆU ============================ */
// Phương án mới nhất của từng dòng chênh lệch (danh sách đã sắp mới nhất trước).
$paTheoCL = [];
foreach ($phuongAn as $pa) {
    $khoaCl = (string)($pa['maChenhLech'] ?? '');
    if ($khoaCl !== '' && !isset($paTheoCL[$khoaCl])) {
        $paTheoCL[$khoaCl] = $pa;
    }
}

$dongLech = array_values(array_filter($dong, static function ($r) {
    return abs((float)$r['chenhLech']) > 0.000001;
}));

$trangThaiBB = (string)$bb['trangThai'];
$coTheXuLy   = $trangThaiBB === \App\Models\BienBanKiemKe::TT_DANG; // "Chờ xác nhận": được đối chiếu / đề xuất / thi hành

/* Cột phụ chỉ hiện khi có dữ liệu: biên bản chưa ai đề xuất/duyệt thì bảng giữ 5 cột gọn. */
$coBienPhap    = false;
$coNguoiDeXuat = false;
$coNguoiDuyet  = false;
$coThaoTac     = false; // Cột Thao tác chỉ giữ khi có ít nhất 1 dòng bấm được (link / nút / form)
foreach ($dongLech as $r) {
    $clDong = (string)($r['maChenhLech'] ?? '');
    $paDong = $clDong !== '' ? ($paTheoCL[$clDong] ?? null) : null;

    if ($paDong !== null) {
        if (trim((string)($paDong['bienPhapXuLy'] ?? '')) !== '')      { $coBienPhap = true; }
        if (trim((string)($paDong['tenNguoiDeXuat'] ?? '')) !== '')   { $coNguoiDeXuat = true; }
        if (trim((string)($paDong['tenNguoiPheDuyet'] ?? '')) !== '') { $coNguoiDuyet = true; }
    }

    if (!$coThaoTac) {
        // Điều kiện y hệt khối render ô Thao tác bên dưới — lệch một nhánh là cột hiện/ẩn sai.
        $ttDong   = $paDong !== null ? proposal_status_code((string)$paDong['trangThai']) : null;
        $coDeXuat = (bool)($r['loaiChenhLech'] === 'Thừa' ? $bienPhapThua : $bienPhapThieu);
        if ($clDong === '') {
            $coThaoTac = $coTheXuLy && can('kiem-ke', 'reconcile');
        } elseif ($ttDong === \App\Models\PhuongAnXuLy::TT_HOAN_TAT) {
            $coThaoTac = false;
        } elseif ($ttDong === \App\Models\PhuongAnXuLy::TT_CHO) {
            $coThaoTac = can('kiem-ke', 'approve');
        } elseif ($ttDong === \App\Models\PhuongAnXuLy::TT_DUYET) {
            $coThaoTac = $coTheXuLy && can('kiem-ke', 'handle');
        } else {
            $coThaoTac = $coTheXuLy && can('kiem-ke', 'propose') && $coDeXuat;
        }
    }
}

// Danh sách cột đang hiển thị + chia độ rộng theo trọng số (table-layout: fixed).
$cotHienThi = ['lo', 'lech', 'nguyenNhan'];
if ($coBienPhap)    { $cotHienThi[] = 'bienPhap'; }
if ($coNguoiDeXuat) { $cotHienThi[] = 'deXuat'; }
if ($coNguoiDuyet)  { $cotHienThi[] = 'duyet'; }
$cotHienThi[] = 'trangThai';
if ($coThaoTac)     { $cotHienThi[] = 'thaoTac'; }

$trongSoCot = ['lo' => 22, 'lech' => 11, 'nguyenNhan' => 13, 'bienPhap' => 15,
               'deXuat' => 11, 'duyet' => 11, 'trangThai' => 10, 'thaoTac' => 19];
$tongTrongSo = 0;
foreach ($cotHienThi as $cot) {
    $tongTrongSo += $trongSoCot[$cot];
}
$wCot = [];
foreach ($cotHienThi as $cot) {
    $wCot[$cot] = number_format($trongSoCot[$cot] / $tongTrongSo * 100, 1, '.', '') . '%';
}

// Chuẩn hóa nhãn trạng thái phương án về mã chuẩn (dữ liệu cũ có thể lưu 'Đã thi hành', 'Chờ phê duyệt'...).
$choDuyet  = 0;
$daThiHanh = 0;
foreach ($phuongAn as $pa) {
    $paCode = proposal_status_code((string)$pa['trangThai']);
    if ($paCode === \App\Models\PhuongAnXuLy::TT_CHO) {
        $choDuyet++;
    }
    if ($paCode === \App\Models\PhuongAnXuLy::TT_HOAN_TAT) {
        $daThiHanh++;
    }
}

$tongDong   = count($dongLech);
$soChuaXuLy = (int)($tienDo['soChuaXuLy'] ?? 0);
$xongHet    = $soChuaXuLy === 0;

$urlChiTiet = route('kiem-ke/detail', ['ma' => $bb['maBienBanKiemKe']]);
?>
<style>
/* Trang xử lý chênh lệch kiểm kê (UC27) — đồng bộ detail.php / reconcile.php */
.kkd-card { background: #ffffff; border: 1px solid #e2e8f0; border-radius: 8px; padding: 20px 24px; margin-bottom: 16px; }
.kkd-card-head { display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 8px; margin-bottom: 14px; }
.kkd-card-head h2 { margin: 0; font-size: 16px; font-weight: 700; color: #0f172a; }
.kkd-table { width: 100%; border-collapse: collapse; table-layout: fixed; }
.kkd-table th { padding: 12px 10px; font-size: 12.5px; font-weight: 600; color: #475467; text-align: left; text-transform: uppercase; letter-spacing: .02em; background: #fafbfd; border-bottom: 1px solid #e2e8f0; white-space: normal; }
.kkd-table td { padding: 12px 10px; font-size: 13px; color: #0f172a; border-bottom: 1px solid #f1f5f9; vertical-align: middle; }
.kkd-table tbody tr:last-child td { border-bottom: 0; }
.kkd-table tbody tr:hover td { background: #fafbfd; }
.kkd-table .is-num { text-align: right; }
.kkd-table .is-center { text-align: center; }
.kkd-muted { color: #94a3b8; font-size: 12.5px; }
.kkd-form { display: flex; flex-wrap: wrap; gap: 6px; align-items: center; justify-content: center; }
.kkd-form select, .kkd-form input[type="text"] { height: 32px; padding: 0 8px; border: 1px solid #cbd5e1; border-radius: 6px; font-size: 12.5px; color: #0f172a; background: #ffffff; outline: none; min-width: 0; }
.kkd-form select { flex: 1 1 120px; }
.kkd-form select:focus, .kkd-form input[type="text"]:focus { border-color: #2563eb; box-shadow: 0 0 0 3px rgba(37, 99, 235, .12); }
.kkd-btn { height: 32px; padding: 0 14px; display: inline-flex; align-items: center; justify-content: center; border-radius: 6px; border: 1px solid transparent; font-size: 13px; font-weight: 600; cursor: pointer; text-decoration: none; white-space: nowrap; }
.kkd-btn-primary { background: #2563eb; color: #ffffff; }
.kkd-btn-primary:hover { background: #1d4ed8; }
.kkd-btn-danger { background: #ffffff; color: #b91c1c; border-color: #fecaca; }
.kkd-btn-danger:hover { background: #fef2f2; }
.kkd-btn-ghost { background: #ffffff; color: #344054; border-color: #d0d5dd; }
.kkd-btn-ghost:hover { background: #f8fafc; }
/* Ô thao tác: bấm Duyệt / Từ chối -> mở popup nhập ý kiến hoặc lý do (popup chuẩn fwModal) */
.kkd-act-cell { display: flex; align-items: center; justify-content: center; flex-wrap: wrap; gap: 6px; }
.kkd-btn-sm { height: 30px; padding: 0 12px; font-size: 12.5px; }
.kkd-btn-ok { background: #16a34a; color: #ffffff; }
.kkd-btn-ok:hover { background: #15803d; }
.kkd-btn-no { background: #dc2626; color: #ffffff; }
.kkd-btn-no:hover { background: #b91c1c; }
/* Cột phụ (Biện pháp / Người đề xuất / Người phê duyệt): dòng chính + dòng phụ mờ */
.kkd-cell-sub { display: block; color: #64748b; font-size: 12px; margin-top: 2px; line-height: 1.45; }
.kkd-cell-note { display: block; font-style: italic; color: #64748b; font-size: 12px; margin-top: 2px; line-height: 1.45; }
</style>
<!-- 1. CẢNH BÁO TRẠNG THÁI BIÊN BẢN (chỉ hiện khi chưa sẵn sàng xử lý chênh lệch) -->
<?php if ($trangThaiBB === \App\Models\BienBanKiemKe::TT_CHO): ?>
    <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px; padding: 12px 16px; margin-bottom: 16px; border-radius: 8px; background: #fff7ed; border: 1px solid #fed7aa; color: #b45309; font-size: 13px;">
        <span>Biên bản đang <strong>chờ kiểm kê</strong> — cần ghi kết quả kiểm đếm trước khi đối chiếu và xử lý chênh lệch.</span>
        <a class="kkd-btn kkd-btn-ghost" href="<?= e($urlChiTiet) ?>">Mở chi tiết biên bản</a>
    </div>
<?php elseif ($trangThaiBB === \App\Models\BienBanKiemKe::TT_TU_CHOI): ?>
    <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px; padding: 12px 16px; margin-bottom: 16px; border-radius: 8px; background: #fef2f2; border: 1px solid #fecaca; color: #b91c1c; font-size: 13px;">
        <span>Biên bản đã <strong>bị từ chối</strong> — nhân viên kiểm đếm cần điều chỉnh lại kết quả trên trang chi tiết biên bản.</span>
        <a class="kkd-btn kkd-btn-ghost" href="<?= e($urlChiTiet) ?>">Mở chi tiết biên bản</a>
    </div>
<?php endif; ?>

<!-- 2. THẺ SỐ LIỆU TÓM TẮT -->
<div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(190px, 1fr)); gap: 12px; margin-bottom: 16px;">
    <div style="background: #ffffff; border: 1px solid #fed7aa; border-radius: 8px; padding: 14px 18px;">
        <span style="font-size: 12px; font-weight: 600; color: #c2410c; text-transform: uppercase; letter-spacing: .03em;">Dòng chênh lệch</span>
        <div style="font-size: 22px; font-weight: 700; color: #ea580c; margin-top: 4px;"><?= $tongDong ?></div>
    </div>
    <div style="background: #ffffff; border: 1px solid #bfdbfe; border-radius: 8px; padding: 14px 18px;">
        <span style="font-size: 12px; font-weight: 600; color: #1d4ed8; text-transform: uppercase; letter-spacing: .03em;">Phương án chờ duyệt</span>
        <div style="font-size: 22px; font-weight: 700; color: #2563eb; margin-top: 4px;"><?= $choDuyet ?></div>
    </div>
    <div style="background: #ffffff; border: 1px solid #bbf7d0; border-radius: 8px; padding: 14px 18px;">
        <span style="font-size: 12px; font-weight: 600; color: #15803d; text-transform: uppercase; letter-spacing: .03em;">Phương án đã thi hành</span>
        <div style="font-size: 22px; font-weight: 700; color: #16a34a; margin-top: 4px;"><?= $daThiHanh ?></div>
    </div>
    <div style="background: #ffffff; border: 1px solid <?= $xongHet ? '#bbf7d0' : '#fecaca' ?>; border-radius: 8px; padding: 14px 18px;">
        <span style="font-size: 12px; font-weight: 600; color: <?= $xongHet ? '#15803d' : '#b91c1c' ?>; text-transform: uppercase; letter-spacing: .03em;">Chưa thi hành xong</span>
        <div style="font-size: 22px; font-weight: 700; color: <?= $xongHet ? '#16a34a' : '#dc2626' ?>; margin-top: 4px;"><?= $soChuaXuLy ?></div>
    </div>
</div>
<?php if ($coTheXuLy && $xongHet): ?>
    <div style="display: flex; align-items: center; justify-content: space-between; flex-wrap: wrap; gap: 10px; padding: 12px 16px; margin-bottom: 16px; border-radius: 8px; background: #f0fdf4; border: 1px solid #bbf7d0; color: #15803d; font-size: 13px;">
        <span>Đã thi hành xong toàn bộ phương án; biên bản được tự động hoàn tất, không cần xác nhận thêm.</span>
    </div>
<?php endif; ?>
<!-- 3. DANH SÁCH XỬ LÝ CHÊNH LỆCH (mỗi dòng chênh lệch = một dòng xử lý; bố cục đồng bộ bảng phương án xử lý của hàng bất thường) -->
<div class="kkd-card">
    <div class="kkd-card-head">
        <h2>Danh sách xử lý chênh lệch</h2>
    </div>
    <div style="border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden; background: #ffffff;">
        <table class="kkd-table">
            <thead>
            <tr>
                <th style="width: <?= $wCot['lo'] ?>;">Mã lô / hàng hóa</th>
                <th style="width: <?= $wCot['lech'] ?>; text-align: right;">Chênh lệch</th>
                <th style="width: <?= $wCot['nguyenNhan'] ?>;">Nguyên nhân</th>
                <?php if ($coBienPhap): ?>
                    <th style="width: <?= $wCot['bienPhap'] ?>;">Biện pháp xử lý</th>
                <?php endif; ?>
                <?php if ($coNguoiDeXuat): ?>
                    <th style="width: <?= $wCot['deXuat'] ?>;">Người đề xuất</th>
                <?php endif; ?>
                <?php if ($coNguoiDuyet): ?>
                    <th style="width: <?= $wCot['duyet'] ?>;">Người phê duyệt</th>
                <?php endif; ?>
                <th style="width: <?= $wCot['trangThai'] ?>; text-align: center;">Trạng thái</th>
                <?php if ($coThaoTac): ?>
                    <th style="width: <?= $wCot['thaoTac'] ?>; text-align: center;">Thao tác</th>
                <?php endif; ?>
            </tr>
            </thead>
            <tbody>
            <?php if (!$dongLech): ?>
                <tr>
                    <td colspan="<?= count($cotHienThi) ?>" style="text-align: center; padding: 32px; color: #64748b;">
                        <?= $dong ? 'Không có dòng chênh lệch nào — toàn bộ lô hàng khớp sổ sách.' : 'Chưa có kết quả kiểm kê nào để xử lý chênh lệch.' ?>
                    </td>
                </tr>
            <?php endif; ?>
            <?php foreach ($dongLech as $r):
                $clKey       = (string)($r['maChenhLech'] ?? '');
                $pa          = $clKey !== '' ? ($paTheoCL[$clKey] ?? null) : null;
                $trangThaiPa = $pa !== null ? proposal_status_code((string)$pa['trangThai']) : null;
                $lech        = (float)$r['chenhLech'];
                $dsBienPhap  = $r['loaiChenhLech'] === 'Thừa' ? $bienPhapThua : $bienPhapThieu;
                // nguyenNhan có thể lưu mã chuẩn (ChuaCapNhat) hoặc nhãn cũ (Chưa cập nhật, Thất thoát...).
                $nnRaw       = (string)($r['nguyenNhan'] ?? '');
                $nnCode      = \App\Models\ChenhLechKiemKe::normalizeNguyenNhan($nnRaw);
                $nnLabel     = $nnCode !== null ? (DISCREPANCY_REASON_MAP[$nnCode] ?? $nnRaw) : '—';
            ?>
                <tr>
                    <td title="<?= e($r['maLoHang'] . ' · ' . ($r['tenViTri'] ?? $r['maViTri']) . ' · ' . (string)($r['donViTinhChuan'] ?? 'kg')) ?>">
                        <strong style="color: #0f172a;"><?= e($r['maLoHang']) ?></strong>
                        <span style="color: #334155;">· <?= e($r['tenHangHoa']) ?></span>
                    </td>
                    <td class="is-num">
                        <div style="display: flex; align-items: center; justify-content: flex-end; gap: 6px;">
                            <span style="font-weight: 600; white-space: nowrap; color: <?= $lech > 0 ? '#0284c7' : '#dc2626' ?>;"><?= ($lech > 0 ? '+' : '-') . fmt_number(abs($lech), 2) ?></span>
                            <span class="badge <?= $lech > 0 ? 'badge-info' : 'badge-danger' ?>" style="padding: 1px 8px; font-size: 11px;"><?= e((string)$r['loaiChenhLech']) ?></span>
                        </div>
                    </td>
                    <td><?= e($nnLabel) ?></td>
                    <?php if ($coBienPhap): ?>
                        <td>
                            <?php if ($pa === null || trim((string)($pa['bienPhapXuLy'] ?? '')) === ''): ?>
                                <span class="kkd-muted">—</span>
                            <?php else: ?>
                                <?= e(resolution_method_label($pa['bienPhapXuLy'])) ?>
                            <?php endif; ?>
                        </td>
                    <?php endif; ?>
                    <?php if ($coNguoiDeXuat): ?>
                        <td>
                            <?php if ($pa === null || trim((string)($pa['tenNguoiDeXuat'] ?? '')) === ''): ?>
                                <span class="kkd-muted">—</span>
                            <?php else: ?>
                                <?= e($pa['tenNguoiDeXuat']) ?>
                                <?php if (!empty($pa['ngayDeXuat'])): ?>
                                    <span class="kkd-cell-sub"><?= e(fmt_datetime($pa['ngayDeXuat'])) ?></span>
                                <?php endif; ?>
                            <?php endif; ?>
                        </td>
                    <?php endif; ?>
                    <?php if ($coNguoiDuyet): ?>
                        <td>
                            <?php if ($pa === null || trim((string)($pa['tenNguoiPheDuyet'] ?? '')) === ''): ?>
                                <span class="kkd-muted">—</span>
                            <?php else: ?>
                                <?= e($pa['tenNguoiPheDuyet']) ?>
                                <?php if (!empty($pa['ngayPheDuyet'])): ?>
                                    <span class="kkd-cell-sub"><?= e(fmt_datetime($pa['ngayPheDuyet'])) ?></span>
                                <?php endif; ?>
                                <?php if (!empty($pa['yKienPheDuyet'])): ?>
                                    <span class="kkd-cell-note">"<?= e($pa['yKienPheDuyet']) ?>"</span>
                                <?php endif; ?>
                            <?php endif; ?>
                        </td>
                    <?php endif; ?>
                    <td class="is-center">
                        <?php if ($clKey === ''): ?>
                            <span class="badge badge-warn">Chưa đối chiếu</span>
                        <?php elseif ($pa === null): ?>
                            <span class="badge">Chưa đề xuất</span>
                        <?php else: ?>
                            <?= proposal_status_badge($trangThaiPa) ?>
                        <?php endif; ?>
                    </td>
                    <?php if ($coThaoTac): ?>
                        <td style="text-align: center;">
                            <?php if ($clKey === ''): ?>
                                <?php if ($coTheXuLy && can('kiem-ke', 'reconcile')): ?>
                                    <a class="kkd-btn kkd-btn-ghost" href="<?= e(route('kiem-ke/reconcile', ['ma' => $bb['maBienBanKiemKe']])) ?>">Đối chiếu trước</a>
                                <?php else: ?>
                                    <span class="kkd-muted">Chờ Quản lý kho đối chiếu</span>
                                <?php endif; ?>
                            <?php elseif ($trangThaiPa === \App\Models\PhuongAnXuLy::TT_HOAN_TAT): ?>
                                <span class="kkd-muted">—</span>
                            <?php elseif ($trangThaiPa === \App\Models\PhuongAnXuLy::TT_CHO): ?>
                                <?php if (can('kiem-ke', 'approve')): ?>
                                    <div class="kkd-act-cell">
                                        <button class="kkd-btn kkd-btn-ok kkd-btn-sm" type="button"
                                                onclick="kkApprove('<?= e($pa['maPhuongAn']) ?>')"
                                                title="Phê duyệt phương án <?= e($pa['maPhuongAn']) ?>">Duyệt</button>
                                        <button class="kkd-btn kkd-btn-no kkd-btn-sm" type="button"
                                                onclick="kkReject('<?= e($pa['maPhuongAn']) ?>')"
                                                title="Từ chối phương án <?= e($pa['maPhuongAn']) ?>">Từ chối</button>
                                    </div>
                                <?php else: ?>
                                    <span class="kkd-muted">Chờ Ban giám đốc phê duyệt</span>
                                <?php endif; ?>
                            <?php elseif ($trangThaiPa === \App\Models\PhuongAnXuLy::TT_DUYET): ?>
                                <?php if ($coTheXuLy && can('kiem-ke', 'handle')): ?>
                                    <div class="kkd-act-cell">
                                        <form class="kkd-form" method="post" action="<?= e(route('kiem-ke/execute')) ?>">
                                            <?= csrf_field() ?>
                                            <input type="hidden" name="ma" value="<?= e($bb['maBienBanKiemKe']) ?>">
                                            <input type="hidden" name="maPhuongAn" value="<?= e($pa['maPhuongAn']) ?>">
                                            <button class="kkd-btn kkd-btn-primary" type="submit" data-confirm="Thi hành phương án và cập nhật tồn kho?">Thi hành</button>
                                        </form>
                                        <button class="kkd-btn kkd-btn-no kkd-btn-sm" type="button" onclick="kkCancel('<?= e($pa['maPhuongAn']) ?>')">Hủy</button>
                                    </div>
                                <?php else: ?>
                                    <span class="kkd-muted">Chờ Quản lý kho thi hành</span>
                                <?php endif; ?>
                            <?php else: ?>
                                <?php if ($coTheXuLy && can('kiem-ke', 'propose') && $dsBienPhap): ?>
                                    <form class="kkd-form" method="post" action="<?= e(route('kiem-ke/propose')) ?>">
                                        <?= csrf_field() ?>
                                        <input type="hidden" name="ma" value="<?= e($bb['maBienBanKiemKe']) ?>">
                                        <input type="hidden" name="maChenhLech" value="<?= e($clKey) ?>">
                                        <select name="bienPhapXuLy" required>
                                            <?php foreach ($dsBienPhap as $bpCode => $bpLabel): ?>
                                                <option value="<?= e($bpCode) ?>"><?= e($bpLabel) ?></option>
                                            <?php endforeach; ?>
                                        </select>
                                        <button class="kkd-btn kkd-btn-primary" type="submit"><?= $trangThaiPa === \App\Models\PhuongAnXuLy::TT_TU_CHOI ? 'Đề xuất lại' : 'Đề xuất' ?></button>
                                    </form>
                                <?php elseif ($trangThaiPa === \App\Models\PhuongAnXuLy::TT_TU_CHOI || !$coTheXuLy): ?>
                                    <span class="kkd-muted">—</span>
                                <?php else: ?>
                                    <span class="kkd-muted">Chờ người có quyền đề xuất phương án</span>
                                <?php endif; ?>
                            <?php endif; ?>
                        </td>
                    <?php endif; ?>
                </tr>
            <?php endforeach; ?>
            </tbody>
        </table>
    </div>
</div>

<!-- 4. PHIẾU ĐIỀU CHỈNH TỒN KHO ĐÃ PHÁT SINH (chỉ hiện khi đã thi hành phương án) -->
<?php if ($phieu): ?>
    <div class="kkd-card">
        <div class="kkd-card-head">
            <h2>Phiếu điều chỉnh tồn kho đã phát sinh (<?= count($phieu) ?>)</h2>
            <a href="<?= e(route('ton-kho')) ?>" style="font-size: 12.5px; font-weight: 600; color: #2563eb; text-decoration: none;">Xem tồn kho →</a>
        </div>
        <div style="border: 1px solid #e2e8f0; border-radius: 8px; overflow: hidden; background: #ffffff;">
            <table class="kkd-table">
                <thead>
                <tr>
                    <th style="width: 16%;">Mã phiếu</th>
                    <th style="width: 22%;">Biện pháp</th>
                    <th style="width: 12%; text-align: center;">Loại</th>
                    <th style="width: 12%; text-align: right;">Số lượng</th>
                    <th style="width: 18%;">Người thi hành</th>
                    <th style="width: 20%;">Ghi chú</th>
                </tr>
                </thead>
                <tbody>
                <?php foreach ($phieu as $pd):
                    $laTang = in_array($pd['loaiDieuChinh'], ['Tang', 'Tăng'], true);
                    $ghiChu = trim((string)($pd['ghiChu'] ?? ''));
                ?>
                    <tr>
                        <td><strong style="color: #0f172a;"><?= e($pd['maPhieuDieuChinh']) ?></strong></td>
                        <td><?= e(resolution_method_label($pd['bienPhapXuLy'])) ?></td>
                        <td class="is-center">
                            <span class="badge <?= $laTang ? 'badge-ok' : 'badge-danger' ?>"><?= e(adjustment_type_label($pd['loaiDieuChinh'])) ?></span>
                        </td>
                        <td class="is-num"><span style="font-weight: 600;"><?= fmt_number($pd['soLuongDieuChinh'], 2) ?></span></td>
                        <td>
                            <?= e((string)($pd['tenNhanVienThiHanh'] ?? '—')) ?>
                            <?php if (!empty($pd['ngayThiHanh'])): ?>
                                <span class="kkd-cell-sub"><?= e(fmt_datetime($pd['ngayThiHanh'])) ?></span>
                            <?php endif; ?>
                        </td>
                        <td><?= $ghiChu !== '' ? e($ghiChu) : '<span class="kkd-muted">—</span>' ?></td>
                    </tr>
                <?php endforeach; ?>
                </tbody>
            </table>
        </div>
    </div>
<?php endif; ?>

<script>
// Ô thao tác phê duyệt (Ban giám đốc): bấm Duyệt / Từ chối -> popup nhập ý kiến hoặc lý do -> Xác nhận.
// Cùng cơ chế với trang Xử lý hàng bất thường (hang-bat-thuong/detail.php): fwModal.prompt + fwModal.postForm.
function kkApprove(maPhuongAn) {
    fwModal.prompt({
        title: 'Phê duyệt phương án xử lý',
        htmlMessage: 'Nhập ý kiến phê duyệt cho phương án <strong>' + maPhuongAn + '</strong>:',
        label: 'Ý kiến duyệt (không bắt buộc)',
        placeholder: 'VD: Đồng ý điều chỉnh theo kết quả kiểm đếm thực tế...',
        required: false,
        tone: 'success',
        icon: '✓',
        okText: 'Xác nhận duyệt',
        okColor: '#16a34a',
        onConfirm: function (yKien) {
            fwModal.postForm('<?= e(route('kiem-ke/approve')) ?>', {
                csrf_token: '<?= e(csrf_token()) ?>',
                ma: '<?= e($bb['maBienBanKiemKe']) ?>',
                maPhuongAn: maPhuongAn,
                yKien: yKien
            });
        }
    });
}

function kkReject(maPhuongAn) {
    fwModal.prompt({
        title: 'Từ chối phương án xử lý',
        htmlMessage: 'Nhập lý do từ chối phương án <strong>' + maPhuongAn + '</strong>:',
        label: 'Lý do từ chối',
        placeholder: 'Nhập lý do từ chối (bắt buộc)...',
        required: true,
        requiredMsg: 'Vui lòng nhập lý do từ chối phương án.',
        tone: 'danger',
        icon: '!',
        okText: 'Xác nhận từ chối',
        okColor: '#dc2626',
        onConfirm: function (lyDo) {
            fwModal.postForm('<?= e(route('kiem-ke/reject')) ?>', {
                csrf_token: '<?= e(csrf_token()) ?>',
                ma: '<?= e($bb['maBienBanKiemKe']) ?>',
                maPhuongAn: maPhuongAn,
                lyDo: lyDo
            });
        }
    });
}

function kkCancel(maPhuongAn) {
    fwModal.prompt({
        title: 'Hủy phương án xử lý',
        htmlMessage: 'Phương án <strong>' + maPhuongAn + '</strong> chưa thi hành. Bạn có thể đề xuất phương án khác sau khi hủy.',
        label: 'Lý do hủy (không bắt buộc)',
        placeholder: 'Nhập lý do hủy phương án...',
        required: false,
        tone: 'danger',
        icon: '!',
        okText: 'Xác nhận hủy',
        okColor: '#dc2626',
        onConfirm: function (lyDo) {
            fwModal.postForm('<?= e(route('kiem-ke/cancel-proposal')) ?>', {
                csrf_token: '<?= e(csrf_token()) ?>',
                ma: '<?= e($bb['maBienBanKiemKe']) ?>',
                maPhuongAn: maPhuongAn,
                lyDo: lyDo
            });
        }
    });
}
</script>

