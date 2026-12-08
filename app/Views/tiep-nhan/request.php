<?php
/** Tạo yêu cầu nhập từ xưởng — chỉ Trung tâm phân phối. */
?>
<style>
.request-intro{display:flex;gap:12px;align-items:flex-start;padding:14px 16px;margin-bottom:16px;border:1px solid #bfdbfe;border-radius:12px;background:#eff6ff;color:#1e3a8a}
.request-intro strong{display:block;margin-bottom:3px}
.request-flow{display:flex;gap:8px;flex-wrap:wrap;margin-top:10px}
.request-flow span{padding:5px 10px;border-radius:999px;background:#fff;color:#334155;font-size:.9rem}
.request-form-grid{display:grid;grid-template-columns:minmax(240px,1fr) minmax(260px,2fr);gap:18px}
.request-lines td{vertical-align:middle}
.request-lines select,.request-lines input{width:100%;min-width:180px}
.request-footer{display:flex;justify-content:space-between;align-items:center;gap:12px;margin-top:16px}
@media(max-width:760px){.request-form-grid{grid-template-columns:1fr}.request-footer{align-items:stretch;flex-direction:column-reverse}}
</style>
<div class="request-intro">
    <div><strong>Yêu cầu nhập thành phẩm từ xưởng</strong>
        Trung tâm phân phối lập phiếu trước khi hàng được giao. Nhân viên kho sẽ tiếp nhận, QC kiểm tra, quản lý kho phân bổ vị trí, rồi nhân viên xác nhận đưa hàng vào kho.
        <div class="request-flow"><span>1. Tạo yêu cầu</span><span>2. Tiếp nhận</span><span>3. QC</span><span>4. Phân bổ vị trí</span><span>5. Nhập kho</span></div>
    </div>
</div>
<form method="post" action="<?= e(route('tiep-nhan/tao-yeu-cau')) ?>" data-validate novalidate>
    <?= csrf_field() ?>
    <div class="card">
        <div class="card-head"><b>1. Thông tin yêu cầu</b><span class="muted">Người tạo: Nhân viên kho thuộc Trung tâm phân phối</span></div>
        <div class="request-form-grid">
            <div class="field">
                <label for="maXuong">Xưởng sản xuất <span class="req">*</span></label>
                <select id="maXuong" name="maXuong" required>
                    <option value="">-- Chọn xưởng --</option>
                    <?php foreach ($xuongOptions as $x): ?><option value="<?= e($x['maXuong']) ?>"><?= e($x['tenXuong']) ?></option><?php endforeach; ?>
                </select>
            </div>
            <div class="field full">
                <label for="lyDoNhap">Ghi chú / nội dung yêu cầu</label>
                <textarea id="lyDoNhap" name="lyDoNhap" maxlength="200" rows="2"></textarea>
            </div>
        </div>
    </div>
    <div class="card">
        <div class="card-head"><b>2. Hàng hóa cần nhập</b><span class="muted">Chọn mặt hàng và nhập số lượng theo đơn vị chuẩn</span></div>
        <div class="table-wrap"><table class="table">
            <thead><tr><th>Hàng hóa</th><th>Số lượng yêu cầu</th><th></th></tr></thead>
            <tbody id="request-lines" class="request-lines">
                <tr>
                    <td><select name="lines[0][maHangHoa]" class="request-product" required><option value="">-- Chọn hàng --</option><?php foreach ($hangOptions as $h): ?><option value="<?= e($h['maHangHoa']) ?>" data-unit="<?= e($h['donViTinhChuan']) ?>"><?= e($h['maHangHoa'] . ' — ' . $h['tenHangHoa']) ?></option><?php endforeach; ?></select></td>
                    <td><input name="lines[0][soLuong]" type="number" min="0.001" step="0.001" required><span class="muted request-unit">Đơn vị: —</span></td>
                    <td></td>
                </tr>
            </tbody>
        </table></div>
        <div class="request-footer">
        <button type="button" class="btn" id="add-request-line">+ Thêm mặt hàng</button>
        <div class="modal-actions flat" style="margin:0">
            <a class="btn btn-ghost" href="<?= e(route('tiep-nhan')) ?>">Hủy</a>
            <button type="submit" class="btn btn-primary">Tạo yêu cầu nhập</button>
        </div>
        </div>
    </div>
</form>
<script>
(() => {
    const body = document.getElementById('request-lines');
    const add = document.getElementById('add-request-line');
    if (!body || !add) return;
    let next = 1;
    const setUnit = select => {
        const label = select.closest('tr').querySelector('.request-unit');
        if (label) label.textContent = `Đơn vị: ${select.selectedOptions[0]?.dataset.unit || '—'}`;
    };
    add.addEventListener('click', () => {
        if (body.rows.length >= 30) return;
        const row = body.rows[0].cloneNode(true);
        row.querySelectorAll('[name]').forEach(el => {
            el.name = el.name.replace(/lines\[\d+\]/, `lines[${next}]`);
            if (el.tagName === 'SELECT') el.selectedIndex = 0;
            else el.value = '';
        });
        const removeCell = row.cells[row.cells.length - 1];
        removeCell.innerHTML = '<button type="button" class="btn btn-ghost remove-request-line">Xóa</button>';
        body.appendChild(row);
        setUnit(row.querySelector('.request-product'));
        next++;
    });
    body.addEventListener('change', e => {
        if (e.target.matches('.request-product')) setUnit(e.target);
    });
    body.addEventListener('click', e => {
        if (e.target.matches('.remove-request-line')) e.target.closest('tr').remove();
    });
})();
</script>
