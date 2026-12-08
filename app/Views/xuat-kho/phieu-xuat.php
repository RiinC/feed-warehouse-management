<?php
/**
 * UC23 — Lập phiếu xuất kho.
 * Biến: $request (null nếu chưa chọn), $details, $lines, $canIssue,
 *       $hasSlip, $approved, $error, $oldAlloc, $oldReason, $oldNote.
 */
?>
<?php if ($request === null): ?>
    <div class="card">
        <div class="card-head"><h3>Chọn yêu cầu đã duyệt để lập phiếu xuất</h3></div>
        <?php
        render_data_table([
            'maYeuCauXuat' => ['label' => 'Mã yêu cầu'],
            'loaiYeuCauXuat' => ['label' => 'Loại'],
            'tenNhanVienLap' => ['label' => 'Người lập'],
            'ngayYeuCau' => ['label' => 'Ngày yêu cầu', 'render' => fn($r) => e(fmt_datetime($r['ngayYeuCau']))],
            'trangThai' => ['label' => 'Trạng thái', 'render' => fn($r) => xuat_kho_status_badge((string)$r['trangThai'])],
        ], $approved, [
            'stt' => true,
            'empty' => 'Chưa có yêu cầu xuất kho nào đã duyệt.',
            'actions' => fn($r) => '<a class="btn btn-sm btn-primary" href="'
                . e(route('xuat-kho/phieu-xuat', ['id' => $r['maYeuCauXuat']])) . '">Lập phiếu xuất</a>',
        ]);
        ?>
    </div>
<?php else: ?>
    <?php if (!empty($fefoStaged)): ?>
        <?php partial('components/inbound-allocation-steps', [
            'current' => 3,
            'stepLabels' => ['Chọn lô theo FIFO', 'Chuyển đến vị trí xuất', 'Lập phiếu xuất'],
            'title' => 'Quy trình xuất hàng theo FIFO',
            'description' => 'Phương án FIFO và điều chuyển vị trí đã hoàn tất. Kiểm tra phiếu bên dưới rồi xác nhận lập phiếu xuất.',
        ]); ?>
    <?php endif; ?>
    <?php if ($error !== ''): ?>
        <?php render_alert('error', $error); ?>
    <?php endif; ?>

    <?php partial('xuat-kho/_request-info', ['request' => $request]); ?>

    <?php if ($hasSlip): ?>
        <?php render_alert('warning', 'Yêu cầu này đã có phiếu xuất kho. Không thể lập thêm phiếu.'); ?>
    <?php elseif (!$canIssue): ?>
        <?php render_alert('warning', 'Tồn kho khả dụng không đủ để xuất toàn bộ yêu cầu. Vui lòng bổ sung hàng trước khi lập phiếu.'); ?>
    <?php endif; ?>

    <?php if (!$hasSlip): ?>
        <form method="post" action="<?= e(route('xuat-kho/phieu-xuat/store')) ?>" data-xk-issue-form>
            <?= csrf_field() ?>
            <input type="hidden" name="maYeuCauXuat" value="<?= e($request['maYeuCauXuat']) ?>">

            <?php foreach ($lines as $line): ?>
                <?php
                $detail = $line['detail'];
                $detailId = (string)$detail['maChiTietYeuCauXuat'];
                $unit = (string)$detail['donViTinh'];
                $shortage = (float)$line['shortageKg'];
                ?>
                <div class="card">
                    <div class="card-head">
                        <h3><?= e($detail['maHangHoa'] . ' — ' . $detail['tenHangHoa']) ?></h3>
                        <?php if ($shortage > 0.01): ?>
                            <span class="badge badge-danger">Thiếu <?= e(xuat_kho_number($shortage)) ?> kg</span>
                        <?php else: ?>
                            <span class="badge badge-ok">Đủ hàng</span>
                        <?php endif; ?>
                    </div>

                    <div class="xk-summary-grid">
                        <div><span class="label">Yêu cầu</span><span class="value"><?= e(xuat_kho_number($detail['soLuongYeuCau'])) ?> <?= e($unit) ?></span></div>
                        <div><span class="label">Quy đổi</span><span class="value"><?= e(xuat_kho_number($line['requiredKg'])) ?> kg</span></div>
                        <div><span class="label">Khả dụng</span><span class="value"><?= e(xuat_kho_number($line['availableKg'])) ?> kg</span></div>
                        <div><span class="label">Hệ số</span><span class="value"><?= e(xuat_kho_number($line['coefficient'])) ?></span></div>
                    </div>

                    <div class="table-wrap">
                        <table class="table xk-allocation-table">
                            <thead>
                            <tr>
                                <th>Lô hàng</th>
                                <th>Hạn sử dụng</th>
                                <th>Kho</th>
                                <th>Khu vực</th>
                                <th>Vị trí</th>
                                <th class="num">Khả dụng (KG)</th>
                                <th class="num">Số lượng xuất (<?= e($unit) ?>)</th>
                                <th>FEFO</th>
                            </tr>
                            </thead>
                            <tbody>
                            <?php if (!$line['rows']): ?>
                                <tr><td colspan="8" class="empty-row">Không có lô hàng còn tồn, chưa hết hạn và đạt chất lượng.</td></tr>
                            <?php endif; ?>
                            <?php foreach ($line['rows'] as $row): ?>
                                <?php
                                $key = (string)$row['allocKey'];
                                $oldGroup = (isset($oldAlloc[$detailId]) && is_array($oldAlloc[$detailId]))
                                    ? $oldAlloc[$detailId] : [];
                                $oldValue = $oldGroup[$key] ?? null;
                                $value = $oldValue !== null ? $oldValue : $row['suggestedUnit'];
                                ?>
                                <tr>
                                    <td><b><?= e($row['maLoHang']) ?></b></td>
                                    <td><?= e(fmt_date($row['ngayHetHan'])) ?></td>
                                    <td><?= e($row['tenKho'] ?? '') ?></td>
                                    <td><?= e($row['tenKhuVuc'] ?? '') ?></td>
                                    <td><?= e($row['tenViTri'] ?? '') ?></td>
                                    <td class="num"><?= e(xuat_kho_number($row['availableKg'])) ?></td>
                                    <td class="num">
                                        <?php if (!empty($fefoStaged)): ?>
                                            <?= e(xuat_kho_number((float)$value)) ?>
                                            <input type="hidden" name="alloc[<?= e($detailId) ?>][<?= e($key) ?>]" value="<?= e((string)round((float)$value, 3)) ?>">
                                        <?php else: ?>
                                            <input type="number" step="0.001" min="0" max="<?= e((string)$row['availableUnit']) ?>" name="alloc[<?= e($detailId) ?>][<?= e($key) ?>]" value="<?= e((string)round((float)$value, 3)) ?>">
                                        <?php endif; ?>
                                    </td>
                                    <td>
                                        <?php if ($row['isSuggested']): ?>
                                            <span class="badge badge-ok">Đề xuất</span>
                                        <?php else: ?>
                                            <span class="muted">—</span>
                                        <?php endif; ?>
                                    </td>
                                </tr>
                            <?php endforeach; ?>
                            </tbody>
                        </table>
                    </div>
                </div>
            <?php endforeach; ?>

            <div class="card">
                <?php if (!empty($fefoStaged)): ?>
                    <input type="hidden" name="ghiChu" value="<?= e($oldNote) ?>">
                <?php else: ?>
                    <div class="field">
                        <label for="ghiChu">Ghi chú phiếu xuất</label>
                        <textarea id="ghiChu" name="ghiChu" rows="2" maxlength="255"><?= e($oldNote) ?></textarea>
                    </div>
                <?php endif; ?>
                <div class="page-actions">
                    <button type="submit" class="btn btn-primary"<?= !$canIssue ? ' disabled' : '' ?>
                            data-confirm="Xác nhận lập phiếu xuất và gửi Ban giám đốc phê duyệt?">Xác nhận lập phiếu xuất</button>
                    <a class="btn btn-ghost" href="<?= e(route('xuat-kho/yeu-cau')) ?>">Hủy</a>
                </div>
            </div>
        </form>
    <?php else: ?>
        <div class="page-actions">
            <a class="btn btn-ghost" href="<?= e(route('xuat-kho/yeu-cau')) ?>">Quay lại danh sách</a>
        </div>
    <?php endif; ?>
<?php endif; ?>
