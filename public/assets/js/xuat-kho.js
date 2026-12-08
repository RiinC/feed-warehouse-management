// Xuất kho: ẩn/hiện trường theo loại yêu cầu + thêm/xóa dòng hàng hóa.
(function () {
    document.querySelectorAll('[data-xk-form]').forEach(function (form) {
        var type = form.querySelector('[name="loaiYeuCauXuat"]');
        var order = form.querySelector('[name="maDonHang"]');
        var plan = form.querySelector('[name="maKeHoach"]');
        var workshop = form.querySelector('[name="maXuong"]');
        var supplier = form.querySelector('[name="maNCC"]');
        var reason = form.querySelector('[name="lyDoXuat"]');
        var deliveryDate = form.querySelector('[name="ngayGiaoDuKien"]');
        var orderStatus = form.querySelector('#trangThaiDonHang');

        function getDefaultDeliveryDate() {
            var d = new Date();
            d.setDate(d.getDate() + 3);
            return d.toISOString().slice(0, 10);
        }

        function syncOrderFields() {
            if (!order) { return; }
            var selected = order.options[order.selectedIndex];
            if (deliveryDate && !deliveryDate.value) {
                deliveryDate.value = getDefaultDeliveryDate();
            }
            if (!selected || !selected.value) {
                if (orderStatus) { orderStatus.value = ''; }
                return;
            }
            if (orderStatus) {
                orderStatus.value = selected.getAttribute('data-trang-thai') || '';
            }
        }

        if (order) {
            order.addEventListener('change', function () {
                if (deliveryDate && !deliveryDate.value) {
                    deliveryDate.value = getDefaultDeliveryDate();
                }
                syncOrderFields();
            });
            syncOrderFields();
        }

        function syncProductionFields() {
            if (!plan || !workshop) { return; }
            var selected = plan.options[plan.selectedIndex];
            var matchingWorkshop = selected && selected.value
                ? (selected.getAttribute('data-ma-xuong') || '')
                : '';

            if (matchingWorkshop && workshop.value && workshop.value !== matchingWorkshop) {
                workshop.value = '';
            }
        }

        if (plan) {
            plan.addEventListener('change', syncProductionFields);
            syncProductionFields();
        }

        if (deliveryDate) {
            var tomorrow = new Date();
            tomorrow.setDate(tomorrow.getDate() + 1);
            deliveryDate.min = tomorrow.toISOString().slice(0, 10);

            function clearFieldError(input) {
                var field = input.closest('.field');
                if (!field) { return; }
                field.classList.remove('invalid');
                var old = field.querySelector('.err-msg');
                if (old) { old.remove(); }
                input.removeAttribute('aria-invalid');
            }

            function setFieldError(input, message) {
                var field = input.closest('.field');
                if (!field) { return; }
                field.classList.add('invalid');
                input.setAttribute('aria-invalid', 'true');
                var old = field.querySelector('.err-msg');
                if (old) { old.remove(); }
                var error = document.createElement('span');
                error.className = 'err-msg';
                error.textContent = message;
                field.appendChild(error);
            }

            deliveryDate.addEventListener('change', function () {
                clearFieldError(deliveryDate);
                if (!deliveryDate.value) {
                    setFieldError(deliveryDate, 'Vui lòng chọn ngày giao dự kiến.');
                } else if (deliveryDate.value <= new Date().toISOString().slice(0, 10)) {
                    setFieldError(deliveryDate, 'Ngày giao dự kiến phải lớn hơn ngày yêu cầu.');
                }
            });

            deliveryDate.addEventListener('input', function () {
                if (deliveryDate.value && deliveryDate.value > new Date().toISOString().slice(0, 10)) {
                    clearFieldError(deliveryDate);
                }
            });
        }

        function syncTypeFields() {
            if (!type) { return; }
            var value = type.value;
            form.querySelectorAll('[data-xk-type-field]').forEach(function (field) {
                var show = field.getAttribute('data-xk-type-field') === value;
                field.classList.toggle('xk-hidden', !show);
            });

            var sale = value === 'Xuất bán';
            var production = value === 'Xuất sản xuất';
            var supplierReturn = value === 'Xuất trả NCC';
            var reasonRequired = value === 'Xuất trả NCC' || value === 'Xuất hủy';

            if (order) {
                order.required = sale;
                var saleMark = form.querySelector('[data-xk-sale-required]');
                if (saleMark) { saleMark.hidden = !sale; }
            }
            if (plan) {
                plan.required = production;
                var planMark = form.querySelector('[data-xk-plan-required]');
                if (planMark) { planMark.hidden = !production; }
            }
            if (workshop) { workshop.required = production; }
            if (supplier) {
                supplier.required = supplierReturn;
                var supplierMark = form.querySelector('[data-xk-supplier-required]');
                if (supplierMark) { supplierMark.hidden = !supplierReturn; }
            }
            if (reason) {
                reason.required = reasonRequired;
                var reasonMark = form.querySelector('[data-xk-reason-required]');
                if (reasonMark) { reasonMark.hidden = !reasonRequired; }
            }
        }

        if (type) {
            type.addEventListener('change', syncTypeFields);
            syncTypeFields();
        }

        form.addEventListener('input', function (event) {
            var input = event.target;
            if (!input.matches('input, textarea, select')) { return; }
            var field = input.closest('.field');
            if (!field) { return; }
            if (String(input.value || '').trim()) {
                field.classList.remove('invalid');
                var old = field.querySelector('.err-msg');
                if (old) { old.remove(); }
                input.removeAttribute('aria-invalid');
            }
        });
        form.addEventListener('change', function (event) {
            var input = event.target;
            if (!input.matches('input, textarea, select')) { return; }
            var field = input.closest('.field');
            if (!field) { return; }
            if (String(input.value || '').trim()) {
                field.classList.remove('invalid');
                var old = field.querySelector('.err-msg');
                if (old) { old.remove(); }
                input.removeAttribute('aria-invalid');
            }
        });

        function clearLineErrors() {
            form.querySelectorAll('.xk-line-field').forEach(function (field) {
                field.classList.remove('invalid');
                var old = field.querySelector('.err-msg');
                if (old) { old.remove(); }
                field.querySelectorAll('select, input').forEach(function (input) {
                    input.removeAttribute('aria-invalid');
                });
            });
        }

        function setLineError(input, message) {
            var field = input.closest('.xk-line-field');
            if (!field) { return; }
            field.classList.add('invalid');
            input.setAttribute('aria-invalid', 'true');
            if (!field.querySelector('.err-msg')) {
                var error = document.createElement('span');
                error.className = 'err-msg';
                error.textContent = message;
                field.appendChild(error);
            }
        }

        function updateLineAvailability(row) {
            var product = row.querySelector('[name$="[maHangHoa]"]');
            var quantity = row.querySelector('[name$="[soLuong]"]');
            var unit = row.querySelector('[name$="[donViTinh]"]');
            if (!product || !quantity || !unit) { return; }
            var selected = product.options[product.selectedIndex];
            if (!selected || !selected.value) {
                quantity.removeAttribute('max');
                return;
            }
            var coefficient = parseFloat(selected.getAttribute('data-coefficient') || '1');
            var availableKg = parseFloat(selected.getAttribute('data-available-kg') || '0');
            if (!coefficient || coefficient <= 0) { coefficient = 1; }
            var unitCoefficient = unit.value === 'kg' ? 1 : coefficient;
            var availableUnit = availableKg / unitCoefficient;
            if (Number.isFinite(availableUnit)) {
                quantity.max = availableUnit.toFixed(3);
            }
        }

        if (body) {
            body.addEventListener('change', function (event) {
                var row = event.target.closest('tr');
                if (!row) { return; }
                if (event.target.matches('[name$="[maHangHoa]"]')) {
                    var prodSelect = event.target;
                    var prodOpt = prodSelect.options[prodSelect.selectedIndex];
                    var unitEl = row.querySelector('[name$="[donViTinh]"]');
                    var qtyEl = row.querySelector('[name$="[soLuong]"]');
                    if (prodOpt && prodOpt.value) {
                        if (unitEl) {
                            unitEl.value = 'kg';
                        }
                        if (qtyEl && (!qtyEl.value || qtyEl.value === '0')) {
                            var availKg = parseFloat(prodOpt.getAttribute('data-available-kg') || '0');
                            var defaultQty = (Number.isFinite(availKg) && availKg > 0 && availKg < 100)
                                ? Math.floor(availKg) || Number(availKg.toFixed(3))
                                : 100;
                            qtyEl.value = String(defaultQty);
                        }
                    }
                }
                updateLineAvailability(row);
                var quantity = row.querySelector('[name$="[soLuong]"]');
                if (quantity && event.target === quantity) {
                    var selected = row.querySelector('[name$="[maHangHoa]"]');
                    var selectedOption = selected ? selected.options[selected.selectedIndex] : null;
                    var unit = row.querySelector('[name$="[donViTinh]"]');
                    var value = parseFloat(quantity.value || '0');
                    var coefficient = parseFloat(selectedOption ? (selectedOption.getAttribute('data-coefficient') || '1') : '1');
                    var availableKg = parseFloat(selectedOption ? (selectedOption.getAttribute('data-available-kg') || '0') : '0');
                    var unitCoefficient = unit && unit.value !== 'kg' ? coefficient : 1;
                    var qtyKg = value * unitCoefficient;
                    var field = quantity.closest('.xk-line-field');
                    if (field && value > 0 && qtyKg <= availableKg + 0.000001) {
                        field.classList.remove('invalid');
                        var old = field.querySelector('.err-msg');
                        if (old) { old.remove(); }
                        quantity.removeAttribute('aria-invalid');
                    }
                }
            });
            body.querySelectorAll('tr').forEach(updateLineAvailability);
        }

        form.addEventListener('submit', function (event) {
            clearLineErrors();
            form.querySelectorAll('.field.invalid').forEach(function (field) {
                field.classList.remove('invalid');
                var old = field.querySelector('.err-msg');
                if (old) { old.remove(); }
            });

            var firstInvalid = null;
            function setRequiredFieldError(input, message) {
                if (!input) { return; }
                var field = input.closest('.field');
                if (!field) { return; }
                field.classList.add('invalid');
                input.setAttribute('aria-invalid', 'true');
                var old = field.querySelector('.err-msg');
                if (old) { old.remove(); }
                var error = document.createElement('span');
                error.className = 'err-msg';
                error.textContent = message;
                field.appendChild(error);
                if (!firstInvalid) { firstInvalid = input; }
            }

            if (type && !type.value) {
                setRequiredFieldError(type, 'Vui lòng chọn loại yêu cầu.');
            }
            if (order && order.required && !order.value) {
                setRequiredFieldError(order, 'Vui lòng chọn đơn vị xuất.');
            }
            if (plan && plan.required && !plan.value) {
                setRequiredFieldError(plan, 'Vui lòng chọn kế hoạch sản xuất.');
            }
            if (workshop && workshop.required && !workshop.value) {
                setRequiredFieldError(workshop, 'Vui lòng chọn xưởng.');
            }
            if (supplier && supplier.required && !supplier.value) {
                setRequiredFieldError(supplier, 'Vui lòng chọn nhà cung cấp.');
            }
            if (reason && reason.required && !String(reason.value).trim()) {
                setRequiredFieldError(reason, 'Vui lòng nhập lý do xuất.');
            }
            if (deliveryDate && deliveryDate.required) {
                if (!deliveryDate.value) {
                    setRequiredFieldError(deliveryDate, 'Vui lòng chọn ngày giao dự kiến.');
                } else if (deliveryDate.value <= new Date().toISOString().slice(0, 10)) {
                    setRequiredFieldError(deliveryDate, 'Ngày giao dự kiến phải lớn hơn ngày yêu cầu.');
                }
            }

            var body = form.querySelector('[data-line-body]');
            if (!body) { return; }
            var rows = Array.from(body.querySelectorAll('tr'));
            var hasAnyLine = false;
            var aggregateKg = {};

            rows.forEach(function (row) {
                var product = row.querySelector('[name$="[maHangHoa]"]');
                var quantity = row.querySelector('[name$="[soLuong]"]');
                var unit = row.querySelector('[name$="[donViTinh]"]');
                if (!product || !quantity) { return; }
                var productValue = String(product.value || '').trim();
                var quantityValue = String(quantity.value || '').trim();
                if (productValue || quantityValue) {
                    hasAnyLine = true;
                    if (!productValue) {
                        setLineError(product, 'Vui lòng chọn hàng hóa.');
                    }
                    if (!quantityValue || Number(quantityValue) <= 0) {
                        setLineError(quantity, 'Vui lòng nhập số lượng lớn hơn 0.');
                    }
                    if (productValue && quantityValue && Number(quantityValue) > 0) {
                        var selected = product.options[product.selectedIndex];
                        var coefficient = parseFloat(selected ? (selected.getAttribute('data-coefficient') || '1') : '1');
                        var availableKg = parseFloat(selected ? (selected.getAttribute('data-available-kg') || '0') : '0');
                        var unitCoefficient = unit && unit.value !== 'kg' ? coefficient : 1;
                        var qtyKg = Number(quantityValue) * unitCoefficient;
                        aggregateKg[productValue] = (aggregateKg[productValue] || 0) + qtyKg;
                        if (qtyKg > availableKg + 0.000001) {
                            setLineError(quantity, 'Số lượng xuất không được vượt quá số lượng tồn kho khả dụng (' + availableKg.toLocaleString('vi-VN', { maximumFractionDigits: 3 }) + ' kg).');
                        }
                    }
                }
            });

            if (!hasAnyLine && rows.length) {
                var firstProduct = rows[0].querySelector('[name$="[maHangHoa]"]');
                var firstQuantity = rows[0].querySelector('[name$="[soLuong]"]');
                if (firstProduct) { setLineError(firstProduct, 'Vui lòng chọn ít nhất một hàng hóa.'); }
                if (firstQuantity) { setLineError(firstQuantity, 'Vui lòng nhập số lượng.'); }
            }

            var invalidLines = form.querySelectorAll('.xk-line-field.invalid');
            if (invalidLines.length) {
                if (!firstInvalid) {
                    var invalidInput = invalidLines[0].querySelector('select, input');
                    if (invalidInput) { firstInvalid = invalidInput; }
                }
                event.preventDefault();
            }
            if (firstInvalid) {
                event.preventDefault();
                firstInvalid.focus();
                firstInvalid.scrollIntoView({ behavior: 'smooth', block: 'center' });
            }
        });

        var body = form.querySelector('[data-line-body]');
        var template = document.getElementById('xkLineTemplate');
        var addButton = form.querySelector('[data-add-line]');

        function renumber() {
            if (!body) { return; }
            body.querySelectorAll('.xk-line-stt').forEach(function (cell, index) {
                cell.textContent = String(index + 1);
            });
        }

        if (body && template && addButton && template.content) {
            addButton.addEventListener('click', function () {
                var next = parseInt(body.getAttribute('data-next-index') || '0', 10);
                var clone = template.content.firstElementChild.cloneNode(true);
                clone.innerHTML = clone.innerHTML.replace(/__INDEX__/g, String(next));
                body.appendChild(clone);
                body.setAttribute('data-next-index', String(next + 1));
                renumber();
            });

            body.addEventListener('click', function (event) {
                var button = event.target.closest('[data-remove-line]');
                if (!button) { return; }
                var row = button.closest('tr');
                if (!row) { return; }

                if (body.querySelectorAll('tr').length > 1) {
                    row.remove();
                } else {
                    row.querySelectorAll('input, select').forEach(function (input) {
                        if (input.tagName === 'SELECT') {
                            input.selectedIndex = 0;
                        } else {
                            input.value = '';
                        }
                    });
                }
                renumber();
            });

            renumber();
        }
    });
})();
