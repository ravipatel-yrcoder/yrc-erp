@php $pfContext = $pfContext ?? 'so'; @endphp

<div class="offcanvas offcanvas-end" tabindex="-1" id="addProformaInvoice" aria-labelledby="addProformaInvoiceTitle" data-bs-backdrop="static" data-bs-keyboard="false" style="width: 65%;">

    <div class="offcanvas-header">
        <h5 id="addProformaInvoiceTitle" class="offcanvas-title">New Proforma Invoice</h5>
        <button type="button" class="btn-close text-reset" data-bs-dismiss="offcanvas" aria-label="Close"></button>
    </div>

    <div class="offcanvas-body">
        <form id="addProformaForm">

            <input type="hidden" id="pfFormSoId" name="sales_order_id" value="" />
            <input type="hidden" id="pfNumberSuggested" name="proforma_number_suggested" value="" />

            <div class="form-glob-feedback"></div>

            <div class="mb-5">

                <!-- Row 1: Proforma Number | Proforma Date | Payment Terms | Place of Supply -->
                <div class="row g-12">
                    <div class="col-md-8">
                        <div class="row gy-2 gx-5">
                            <div class="col-md-4">
                                <label class="form-label required">Proforma Number</label>
                                <input type="text" class="form-control" name="proforma_number" id="pfNumberPreview" placeholder="Proforma Number" />
                            </div>
                            <div class="col-md-4">
                                <label class="form-label required">Proforma Date</label>
                                <input type="text" class="form-control" name="proforma_date" id="pfProformaDate" placeholder="Proforma Date" />
                            </div>
                            <div class="col-md-4">
                                <label class="form-label">Valid Until</label>
                                <input type="text" class="form-control" name="valid_until" id="pfValidUntilDate" placeholder="Select date" />
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Payment Terms</label>
                                <input type="text" class="form-control bg-lighter" id="pfPaymentTermsDisplay" readonly placeholder="—" />
                            </div>
                            <div class="col-md-6">
                                <label class="form-label">Place of Supply</label>
                                <div id="pfPlaceOfSupply" class="form-control bg-lighter">—</div>
                            </div>
                            <div class="col-md-12">
                                <label class="form-label">Notes</label>
                                <textarea class="form-control" name="notes" id="pfNotes" rows="3" placeholder="Optional notes for customer"></textarea>
                            </div>
                        </div>
                    </div>
                    <div class="col-md-4">
                        <div class="mb-5">
                            <label class="form-label">Billing Address</label>
                            <div id="pfBillAddrDisplayWrap" class="d-none border rounded p-2 bg-lighter" style="min-height:2.5rem;">
                                <div id="pfBillAddrText" class="small" style="line-height:1.7;"></div>
                            </div>
                            <div id="pfBillAddrSelectWrap">
                                <select class="form-select" id="pfBillingAddressId">
                                    <option value="">Select address...</option>
                                </select>
                            </div>
                            <div class="mt-1 d-flex gap-3">
                                <a href="javascript:void(0);" id="pfAddNewBillingAddressBtn" class="fs-13">+ Add New</a>
                                <a href="javascript:void(0);" id="pfChangeBillingAddressBtn" class="fs-13 d-none text-muted">Change</a>
                                <a href="javascript:void(0);" id="pfEditBillingAddressBtn" class="fs-13 d-none">Edit</a>
                                <a href="javascript:void(0);" id="pfCancelBillingAddressBtn" class="fs-13 d-none text-muted">Cancel</a>
                            </div>
                            <input type="hidden" name="billing_address_json" id="pfBillingAddressJson" />
                        </div>
                        <div>
                            <div class="form-check form-switch">
                                <input class="form-check-input" type="checkbox" id="pfReverseCharge" name="reverse_charge" value="1">
                                <label class="form-check-label" for="pfReverseCharge">
                                    Reverse Charge Applicable
                                    <small class="text-muted d-block">GST amounts shown on document but payable by recipient directly to government</small>
                                </label>
                            </div>
                        </div>
                    </div>
                </div>

                <div class="row mt-4">
                    <div class="col-md-12">
                        <div class="d-flex align-items-center gap-2">
                            <label class="form-label mb-0">Terms &amp; Conditions</label>
                            <a href="javascript:void(0);" class="fs-13" id="pfTermsToggle" onclick="togglePfTermsEditor()">Show</a>
                        </div>
                        <div class="d-none mt-2" id="pfTermsEditorWrap">
                            <textarea id="pfTermsInput" name="invoice_terms"></textarea>
                        </div>
                    </div>
                </div>
            </div>

            <!-- Items table -->
            <div class="mb-4">
                <div class="d-flex align-items-center gap-2 mb-3">
                    <span class="fw-semibold text-uppercase text-muted" style="font-size:0.7rem;letter-spacing:0.06em;white-space:nowrap">Items</span>
                    <hr class="flex-grow-1 my-0">
                    <button type="button" class="btn btn-sm btn-outline-secondary flex-shrink-0" id="addPfChargeBtn" style="display:none;">
                        <i class="bx bx-plus icon-sm"></i> Add Charge
                    </button>
                </div>
                <div class="items-section-feedback form-section-feedback"></div>
                <div class="table-responsive">
                    <table class="table table-bordered align-middle mb-0" id="pfDrawerItemsTable">
                        <thead class="table-light">
                            <tr>
                                <th class="p-2" style="width:4%">#</th>
                                <th class="p-2" style="width:28%">Items &amp; Description</th>
                                <th class="p-2" style="width:9%">HSN/SAC</th>
                                <th class="p-2 text-end" style="width:9%">Qty</th>
                                <th class="p-2 text-end" style="width:11%">Unit Price</th>
                                <th class="p-2 text-end" style="width:9%">Discount</th>
                                <th class="p-2" style="width:17%">Tax</th>
                                <th class="p-2 text-end" style="width:9%">Amount</th>
                            </tr>
                        </thead>
                        <tbody id="pfDrawerItemsBody">
                            <tr><td colspan="8" class="text-center text-muted py-3">Loading items…</td></tr>
                        </tbody>
                        <tbody id="pfChargesTbody" style="display:none;">
                            <tr class="border-0">
                                <td colspan="8" class="pt-6 pb-3 px-0">
                                    <div class="d-flex align-items-center gap-2">
                                        <span class="fw-semibold text-uppercase text-muted" style="font-size:0.7rem;letter-spacing:0.06em;white-space:nowrap">Extra Charges</span>
                                        <hr class="flex-grow-1 my-0">
                                    </div>
                                </td>
                            </tr>
                        </tbody>
                    </table>
                </div>
            </div>
            <div id="pfChargeInputsContainer"></div>

            <!-- Totals -->
            <div class="row justify-content-end">
                <div class="col-md-5">
                    <table class="table table-sm table-borderless mb-0" id="pfDrawerTotals">
                        <tr>
                            <th class="ps-0 text-muted fw-normal">Subtotal</th>
                            <td class="text-end" id="pfDSubtotal">-</td>
                        </tr>
                        <tr class="d-none" id="pfDItemDiscRow">
                            <th class="ps-0 text-muted fw-normal">Item Discounts</th>
                            <td class="text-end text-danger" id="pfDItemDisc">-</td>
                        </tr>
                        <tr class="d-none" id="pfDOrderDiscRow">
                            <th class="ps-0 text-muted fw-normal">Order Discount</th>
                            <td class="text-end text-danger" id="pfDOrderDisc">-</td>
                        </tr>
                        <tbody id="pfDChargesGroup"></tbody>
                        <tbody id="pfDGstRowsGroup">
                            <tr>
                                <th class="ps-0 text-muted fw-normal">Tax</th>
                                <td class="text-end" id="pfDTax">-</td>
                            </tr>
                        </tbody>
                        <tr class="d-none" id="pfDRoundOffRow">
                            <th class="ps-0 text-muted fw-normal">Round Off</th>
                            <td class="text-end" id="pfDRoundOff">-</td>
                        </tr>
                        <tr class="border-top">
                            <th class="ps-0">Grand Total</th>
                            <td class="text-end fw-bold" id="pfDGrandTotal">-</td>
                        </tr>
                    </table>
                    <div class="d-flex justify-content-end mt-1 d-none" id="pfRoundOffBtnWrap">
                        <button type="button" class="btn btn-sm btn-outline-secondary" id="togglePfRoundOffBtn">
                            <i class="bx bx-rotate-right me-1"></i><span id="togglePfRoundOffLabel">Apply Round Off</span>
                        </button>
                    </div>
                    <div class="alert alert-info py-2 px-3 small mt-2 d-none" id="pfRcmNotice" role="alert">
                        <strong>Reverse Charge Enabled:</strong> The recipient pays GST directly to the government. Grand Total reflects the pre-tax amount only.
                    </div>
                </div>
            </div>

        </form>
    </div>

    <div class="offcanvas-footer">
        <div class="d-flex gap-3">
            <button type="button" class="btn btn-primary btn-sm min-w-px-140" id="pfSaveBtn">Create Proforma Invoice</button>
            <button type="button" class="btn btn-label-secondary btn-sm w-px-100" data-bs-dismiss="offcanvas">Cancel</button>
        </div>
    </div>

</div>

{{-- Extra Charge Add/Edit Modal --}}
<div class="modal fade stacked-modal" id="pfChargeModal" tabindex="-1" aria-hidden="true" data-bs-backdrop="static">
    <div class="modal-dialog modal-md modal-dialog-centered">
        <div class="modal-content">
            <div class="modal-header py-3">
                <h6 class="modal-title mb-0" id="pfChargeModalTitle">Add Charge</h6>
                <button type="button" class="btn-close" data-bs-dismiss="modal" aria-label="Close"></button>
            </div>
            <div class="modal-body">
                <input type="hidden" id="pfChargeEditIdx" value="">
                <div class="mb-3">
                    <label class="form-label form-label-sm fw-semibold">Charge Type</label>
                    <select id="pfChargeModalType" class="form-select form-select-sm">
                        <option value="">Custom / Other Charge</option>
                    </select>
                </div>
                <div class="mb-3">
                    <label class="form-label form-label-sm fw-semibold">Label <span class="text-danger">*</span></label>
                    <input type="text" id="pfChargeModalLabel" class="form-control form-control-sm" maxlength="150" placeholder="e.g. Freight / Shipping">
                </div>
                <div class="row g-3">
                    <div class="col-6">
                        <label class="form-label form-label-sm fw-semibold">Amount <span class="text-danger">*</span></label>
                        <input type="number" id="pfChargeModalAmount" class="form-control form-control-sm" min="0" step="0.01" placeholder="0.00">
                    </div>
                    <div class="col-6">
                        <label class="form-label form-label-sm fw-semibold">Tax</label>
                        <select id="pfChargeModalTax" class="form-select form-select-sm">
                            <option value="">No Tax</option>
                        </select>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-sm btn-label-secondary" data-bs-dismiss="modal">Cancel</button>
                <button type="button" class="btn btn-sm btn-primary" id="pfChargeModalSaveBtn" onclick="savePfChargeFromModal()">Add Charge</button>
            </div>
        </div>
    </div>
</div>

@push('scripts')
<script>
/* ===================================================
   PROFORMA INVOICE DRAWER — SHARED JS
   Context: {{ $pfContext }} (so = Sales Order page, pi = PI Detail page)
   Wrapped in IIFE — internal state is not accessible from the browser console.
   Public API exposed via window: openEditProforma, openRefreshProforma,
   pfDrawerOpenCreate, savePfChargeFromModal, togglePfTermsEditor.
=================================================== */
(function() {

let _pfMode  = 'create'; // 'create' | 'edit' | 'refresh'
let _pfEditId = null;

let _pfBillAddrSource            = null;
let _pfBillAddrData              = {};
let _pfBillAddrCustomerAddresses = [];
let _pfGstStates                 = {};
let pfRoundOffEnabled            = false;
let _pfCtx                       = null;
let _pfComputeTimer              = null;
let pfApplicableCharges          = [];
let pfApplicableTaxes            = [];
let _pfChargeIdx                 = 0;
let pfChargesData                = [];
let _pfModalCurrentSacCode       = '';

const _recalcPfTotals = function() {
    clearTimeout(_pfComputeTimer);
    _pfComputeTimer = setTimeout(_fetchPfComputedTotals, 300);
};

const _fetchPfComputedTotals = async function() {
    const ctx = _pfCtx;
    if (!ctx) return;
    const totalsEl = document.getElementById('pfDrawerTotals');
    if (totalsEl) totalsEl.style.opacity = '0.4';
    const items = [];
    let subtotal = 0;

    (ctx.items || []).forEach(item => {
        const qty   = parseFloat(item.quantity) || 0;
        const price = parseFloat(item.unit_price) || 0;
        const disc  = parseFloat(item.discount_amount) || 0;
        if (qty <= 0) return;
        subtotal += price * qty;
        const ti = Array.isArray(item.tax_info) ? item.tax_info : [];
        items.push({
            product_id:              parseInt(item.product_id),
            quantity:                qty,
            unit_price:              price,
            item_discount_type:      'flat',
            item_discount:           disc,
            tax_info:                ti.map(t => ({ id: t.id, name: t.name, rate: parseFloat(t.rate || 0), type: t.type || 'percentage', gst_component: t.gst_component || 'none' })),
            tax_classification_code: item.tax_classification_code || '',
        });
    });

    if (items.length === 0) {
        if (totalsEl) totalsEl.style.opacity = '';
        document.getElementById('pfDSubtotal').textContent   = formatCurrency(0);
        document.getElementById('pfDGrandTotal').textContent = formatCurrency(0);
        document.getElementById('pfDItemDiscRow').classList.add('d-none');
        document.getElementById('pfDOrderDiscRow').classList.add('d-none');
        document.getElementById('pfDRoundOffRow').classList.add('d-none');
        document.getElementById('pfDGstRowsGroup').innerHTML =
            '<tr><th class="ps-0 text-muted fw-normal">Tax</th><td class="text-end">-</td></tr>';
        const pfDCG = document.getElementById('pfDChargesGroup');
        if (pfDCG) pfDCG.innerHTML = '';
        return;
    }

    const pfChargesPayload = [];
    const pfChargeTaxRates = {};
    pfChargesData.forEach(c => {
        const amount = parseFloat(c.amount) || 0;
        if (amount <= 0) return;
        const taxId = c.tax_id ? parseInt(c.tax_id) : null;
        if (taxId) {
            const taxObj = pfApplicableTaxes.find(t => Number(t.id) === taxId);
            if (taxObj) pfChargeTaxRates[taxId] = parseFloat(taxObj.rate);
        }
        pfChargesPayload.push({
            charge_type_id: c.extra_charge_id ? parseInt(c.extra_charge_id) : null,
            label:  c.label || '',
            amount: amount,
            tax_id: taxId,
        });
    });

    const ro = window.sysDefaultConfig?.roundOff || {};

    try {
        const resp = await api.post('/compute/document-totals', {
            document_type:       'pi',
            items:               items,
            ...(function() {
                const _pfDiscInfo = ctx.discount_info || {};
                const _pfSoBase   = parseFloat(ctx.subtotal_after_item_discount || 0);
                const _pfSoFlat   = parseFloat(ctx.order_discount_amount || 0);
                let   _pfDiscRate = 0;
                if (_pfDiscInfo.type === 'percent' && parseFloat(_pfDiscInfo.value || 0) > 0) {
                    _pfDiscRate = parseFloat(_pfDiscInfo.value);
                } else if (_pfSoBase > 0 && _pfSoFlat > 0) {
                    _pfDiscRate = (_pfSoFlat / _pfSoBase) * 100;
                }
                return { order_discount: _pfDiscRate, order_discount_type: 'percentage' };
            })(),
            adjustment_amount:   parseFloat(ctx.adjustment_amount || 0),
            adjustment_label:    ctx.adjustment_label || '',
            round_off_requested: (ro.mode || 'off') === 'manual' && pfRoundOffEnabled,
            round_off_config:    { mode: ro.mode || 'off', round_to: ro.roundTo || 1, method: ro.method || 'nearest' },
            charges:             pfChargesPayload,
            charge_tax_rates:    pfChargeTaxRates,
            gst_config:          {
                company_gstin:          window.sysDefaultConfig?.company?.gstin || '',
                company_state:          window.sysDefaultConfig?.company?.state || '',
                billing_address_gstin:  _pfBillAddrData?.gstin || '',
                billing_address_state:  _pfBillAddrData?.state || '',
                customer_gstin:         ctx.customer_gstin || '',
                customer_gst_treatment: ctx.customer_gst_treatment,
                reverse_charge:         document.getElementById('pfReverseCharge')?.checked || false,
            },
        });
        const computed       = resp.data.data;
        const gstSummary     = computed.gst_summary || {};
        const roundOff       = parseFloat(computed.round_off)            || 0;
        const grandTotal     = parseFloat(computed.grand_total)          || 0;
        const itemDiscTotal  = parseFloat(computed.item_discount_total   || 0);
        const orderDiscTotal = parseFloat(computed.order_discount_amount || 0);

        const pfChargesSubtotalDisplay = parseFloat(computed.charges_subtotal || 0);
        document.getElementById('pfDSubtotal').textContent   = formatCurrency(subtotal, { maximumFractionDigits: 2 });
        document.getElementById('pfDGrandTotal').textContent = formatCurrency(grandTotal, { maximumFractionDigits: 2 });

        document.getElementById('pfDItemDiscRow').classList.toggle('d-none', itemDiscTotal < 0.001);
        if (itemDiscTotal >= 0.001)  document.getElementById('pfDItemDisc').textContent  = '- ' + formatCurrency(itemDiscTotal,  { maximumFractionDigits: 2 });
        document.getElementById('pfDOrderDiscRow').classList.toggle('d-none', orderDiscTotal < 0.001);
        if (orderDiscTotal >= 0.001) document.getElementById('pfDOrderDisc').textContent = '- ' + formatCurrency(orderDiscTotal, { maximumFractionDigits: 2 });

        const isRcm   = document.getElementById('pfReverseCharge')?.checked || false;
        const rcmLbl  = isRcm ? ' <small class="text-muted">(RCM)</small>' : '';
        const rcmCls  = isRcm ? 'text-muted' : '';
        let gstHtml = '';
        if (gstSummary.is_intra_state) {
            const cgst = parseFloat(computed.cgst_amount || 0);
            const sgst = parseFloat(computed.sgst_amount || 0);
            gstHtml += `<tr><th class="ps-0 text-muted fw-normal">CGST${rcmLbl}</th><td class="text-end ${rcmCls}">${formatCurrency(cgst)}</td></tr>`;
            gstHtml += `<tr><th class="ps-0 text-muted fw-normal">SGST / UTGST${rcmLbl}</th><td class="text-end ${rcmCls}">${formatCurrency(sgst)}</td></tr>`;
        } else {
            const igst = parseFloat(computed.igst_amount || 0);
            gstHtml += `<tr><th class="ps-0 text-muted fw-normal">IGST${rcmLbl}</th><td class="text-end ${rcmCls}">${formatCurrency(igst)}</td></tr>`;
        }
        const cess = parseFloat(computed.cess_amount || 0);
        if (cess > 0) {
            gstHtml += `<tr><th class="ps-0 text-muted fw-normal">Cess${rcmLbl}</th><td class="text-end ${rcmCls}">${formatCurrency(cess)}</td></tr>`;
        }
        document.getElementById('pfDGstRowsGroup').innerHTML = gstHtml;
        document.getElementById('pfRcmNotice')?.classList.toggle('d-none', !isRcm);

        const pfDChargesGroup = document.getElementById('pfDChargesGroup');
        if (pfDChargesGroup) {
            pfDChargesGroup.innerHTML = pfChargesSubtotalDisplay > 0
                ? `<tr><th class="ps-0 text-muted fw-normal">Extra Charges</th><td class="text-end">${formatCurrency(pfChargesSubtotalDisplay)}</td></tr>`
                : '';
        }

        document.getElementById('pfDRoundOffRow').classList.toggle('d-none', roundOff === 0);
        if (roundOff !== 0) document.getElementById('pfDRoundOff').textContent = (roundOff < 0 ? '− ' : '+ ') + formatCurrency(Math.abs(roundOff));
    } catch(e) {
        // silently leave totals as-is on network error
    } finally {
        if (totalsEl) totalsEl.style.opacity = '';
    }
};


const _populatePfDrawer = function(ctx, titleText, saveBtnText, numberReadonly) {
    document.getElementById('addProformaInvoiceTitle').textContent = titleText;
    document.getElementById('pfSaveBtn').textContent = saveBtnText;

    document.getElementById('pfFormSoId').value = ctx.so_id || '';

    const numField = document.getElementById('pfNumberPreview');
    numField.value    = ctx.proforma_number_preview || '';
    numField.readOnly = numberReadonly;
    document.getElementById('pfNumberSuggested').value = ctx.proforma_number_preview || '';

    initDatePicker('#pfProformaDate');
    datePickerSetDate('#pfProformaDate', ctx.proforma_date);

    initDatePicker('#pfValidUntilDate');
    datePickerSetDate('#pfValidUntilDate', ctx.default_valid_until || '');

    document.getElementById('pfNotes').value = ctx.notes || '';
    document.getElementById('pfPaymentTermsDisplay').value = ctx.payment_terms_text || '';

    const tbody = document.getElementById('pfDrawerItemsBody');
    if (!ctx.items || !ctx.items.length) {
        tbody.innerHTML = `<tr><td colspan="8" class="text-center text-muted py-3">No items</td></tr>`;
    } else {
        let html = '';
        ctx.items.forEach((item, i) => {
            const discInfo  = item.discount_info || {};
            const discAmt   = parseFloat(item.discount_amount || 0);
            const discLabel = discInfo.type === 'percent' && parseFloat(discInfo.value || 0) > 0
                ? parseFloat(discInfo.value) + '%'
                : (discAmt > 0 ? formatCurrency(discAmt) : '—');
            const taxArr   = Array.isArray(item.tax_info) ? item.tax_info : [];
            const taxLabel = taxArr.map(t => t.name).filter(Boolean).join(', ') || '—';
            const hsnCode  = item.tax_classification_code || '—';
            html += `<tr>
                <td class="p-2">${i + 1}</td>
                <td class="p-2">
                    <div class="fw-medium">${item.product_name || ''}</div>
                    ${item.sku ? `<div class="text-muted small">${item.sku}</div>` : ''}
                </td>
                <td class="p-2">${hsnCode}</td>
                <td class="p-2 text-end">
                    ${formatQty(item.quantity)}
                    ${item.uom_code ? `<span class="fs-tiny mt-1 d-block text-primary fw-semibold">${item.uom_code}</span>` : ''}
                </td>
                <td class="p-2 text-end">${formatCurrency(item.unit_price)}</td>
                <td class="p-2 text-end text-muted small">${discLabel}</td>
                <td class="p-2">${taxLabel}</td>
                <td class="p-2 text-end fw-semibold">${formatCurrency(item.line_total)}</td>
            </tr>`;
        });
        tbody.innerHTML = html;
    }

    _pfCtx = ctx;
    pfRoundOffEnabled = parseFloat(ctx.round_off_amount || 0) !== 0;
    initPfRoundOffToggle();

    pfApplicableTaxes = ctx.applicable_taxes || [];
    resetPfCharges();
    initPfChargesSection(ctx.extra_charges || []);

    _recalcPfTotals();

    _pfBillAddrSource            = null;
    _pfBillAddrData              = {};
    _pfBillAddrCustomerAddresses = ctx.customer_billing_addresses || [];
    _pfGstStates                 = ctx.gst_states || {};
    const pfBillSelect = jQuery('#pfBillingAddressId');
    pfBillSelect.empty().append('<option value="">Select address...</option>');
    _pfBillAddrCustomerAddresses.forEach(addr => pfBillSelect.append(new Option(addr.label, addr.id)));
    initSelect2('#pfBillingAddressId', {
        dropdownParent: jQuery('#addProformaInvoice'),
        placeholder: 'Select address...',
        allowClear: true,
        onChange: _pfBillingAddressChanged,
    });

    const snapBill = ctx.billing_address_snapshot || {};
    const matchedBillAddr = snapBill.id
        ? _pfBillAddrCustomerAddresses.find(a => String(a.id) === String(snapBill.id))
        : null;
    if (matchedBillAddr) {
        pfBillSelect.val(matchedBillAddr.id).trigger('change');
    } else if (_pfBillAddrCustomerAddresses.length === 1) {
        pfBillSelect.val(_pfBillAddrCustomerAddresses[0].id).trigger('change');
    } else if (snapBill && Object.keys(snapBill).length > 0) {
        _pfBillAddrData = snapBill;
        const parts = [snapBill.address_line1, snapBill.address_line2, snapBill.city, snapBill.state].filter(Boolean);
        const label = parts.length > 0 ? ('Saved — ' + parts.join(', ')) : 'Saved address';
        pfBillSelect.append(new Option(label, '_snapshot'));
        pfBillSelect.val('_snapshot').trigger('change');
    } else {
        pfBillSelect.trigger('change');
    }

    const rcEl = document.getElementById('pfReverseCharge');
    if (rcEl) {
        rcEl.checked = !!(ctx.reverse_charge);
        document.getElementById('pfRcmNotice')?.classList.toggle('d-none', !rcEl.checked);
        rcEl.addEventListener('change', _recalcPfTotals);
        rcEl.addEventListener('change', function() {
            document.getElementById('pfRcmNotice')?.classList.toggle('d-none', !this.checked);
        });
    }

    resetPfTermsEditor();
    _pfTermsValue = ctx.default_terms_conditions || '';

    document.getElementById('addProformaForm').dataset.ctx = JSON.stringify(ctx);
    cleanFormInputFeedback(document.getElementById('addProformaForm'));
};


const openEditProforma = async function(pfId, soId) {
    if (!pfId) return;
    try {
        const res = await api.get(`/sales/proforma-invoices/${pfId}/edit-context`);
        const ctx = res.data.data;

        _pfMode   = 'edit';
        _pfEditId = pfId;

        // Use PI stored items for display — items are read-only in edit mode
        ctx.items = ctx.pf_items || [];

        _populatePfDrawer(ctx, 'Edit Proforma Invoice', 'Save Changes', true);

        (ctx.pf_charges || []).forEach(c => {
            pfChargesData.push({ idx: _pfChargeIdx++, extra_charge_id: c.extra_charge_id || '', label: c.label || '', amount: c.amount || 0, tax_id: c.tax_id || '', sac_code: c.sac_code || '' });
        });
        renderPfChargeRows();
        syncPfChargeInputs();

        const offcanvas = new bootstrap.Offcanvas(document.getElementById('addProformaInvoice'));
        offcanvas.show();

    } catch (err) {
        handleApiError(err);
    }
};


const openRefreshProforma = async function(pfId, soId) {
    if (!pfId) return;
    try {
        const res = await api.get(`/sales/proforma-invoices/${pfId}/edit-context`);
        const ctx = res.data.data;

        _pfMode   = 'refresh';
        _pfEditId = pfId;

        // ctx.items has current SO items; header fields already pre-filled from PI

        _populatePfDrawer(ctx, 'Refresh Proforma Invoice', 'Update Proforma', true);

        // Pre-fill PI's existing charges — charges are PI-independent after save
        (ctx.pf_charges || []).forEach(c => {
            pfChargesData.push({ idx: _pfChargeIdx++, extra_charge_id: c.extra_charge_id || '', label: c.label || '', amount: c.amount || 0, tax_id: c.tax_id || '', sac_code: c.sac_code || '' });
        });
        renderPfChargeRows();
        syncPfChargeInputs();

        const offcanvas = new bootstrap.Offcanvas(document.getElementById('addProformaInvoice'));
        offcanvas.show();

    } catch (err) {
        handleApiError(err);
    }
};


/* ===================================================
   PROFORMA INVOICE — TERMS & CONDITIONS EDITOR
=================================================== */
let _pfTermsJodit = null;
let _pfTermsValue = '';

const resetPfTermsEditor = function() {
    if (_pfTermsJodit) { _pfTermsJodit.destruct(); _pfTermsJodit = null; }
    _pfTermsValue = '';
    document.getElementById('pfTermsEditorWrap').classList.add('d-none');
    document.getElementById('pfTermsToggle').textContent = 'Show';
};

const togglePfTermsEditor = function() {
    const wrap = document.getElementById('pfTermsEditorWrap');
    const isHidden = wrap.classList.toggle('d-none');
    document.getElementById('pfTermsToggle').textContent = isHidden ? 'Show' : 'Hide';
    if (!isHidden && !_pfTermsJodit) {
        _pfTermsJodit = Jodit.make('#pfTermsInput', {
            height: 200,
            buttons: 'bold,italic,underline,strikethrough,|,ul,ol,|,left,center,right,|,hr,|,undo,redo',
            toolbarAdaptive: false,
            showCharsCounter: false,
            showWordsCounter: false,
            showXPathInStatusbar: false,
            addNewLine: false,
            askBeforePasteHTML: false,
            defaultActionOnPaste: 'insert_clear_html',
        });
        _pfTermsJodit.value = _pfTermsValue;
    }
};

const getPfTermsValue = function() {
    const html = _pfTermsJodit ? _pfTermsJodit.value : _pfTermsValue;
    return isHtmlEmpty(html) ? '' : html;
};


/* ===================================================
   PROFORMA INVOICE — EXTRA CHARGES
=================================================== */

const resetPfCharges = function() {
    pfChargesData = [];
    _pfChargeIdx = 0;
    renderPfChargeRows();
};

const initPfChargesSection = function(applicableCharges) {
    pfApplicableCharges = applicableCharges || [];
    const btn = document.getElementById('addPfChargeBtn');
    if (btn) btn.style.display = pfApplicableCharges.length > 0 ? '' : 'none';
};

const renderPfChargeRows = function() {
    const tbody = document.getElementById('pfChargesTbody');
    if (!tbody) return;
    const taxNameById = {};
    pfApplicableTaxes.forEach(t => { if (t.id) taxNameById[String(t.id)] = t.name; });
    while (tbody.children.length > 1) tbody.removeChild(tbody.lastChild);
    tbody.style.display = pfChargesData.length > 0 ? '' : 'none';
    pfChargesData.forEach(c => {
        const taxName = c.tax_id ? (taxNameById[String(c.tax_id)] || '—') : '—';
        const tr = document.createElement('tr');
        tr.innerHTML = `
            <td class="p-2"></td>
            <td class="p-2 fw-medium">${c.label || ''}</td>
            <td class="p-2 text-muted small">${c.sac_code || '—'}</td>
            <td class="p-2" colspan="3"></td>
            <td class="p-2 text-muted small">${taxName}</td>
            <td class="p-2 text-end fw-semibold">
                <div class="d-flex align-items-center justify-content-end gap-1">
                    <button type="button" class="btn btn-sm btn-icon pf-charge-edit-btn" title="Edit"><i class="bx bx-edit-alt"></i></button>
                    <button type="button" class="btn btn-sm btn-icon text-danger pf-charge-del-btn" title="Remove"><i class="bx bx-trash"></i></button>
                    <span>${formatCurrency(c.amount)}</span>
                </div>
            </td>`;
        tr.querySelector('.pf-charge-edit-btn').addEventListener('click', () => openPfChargeModal(c.idx));
        tr.querySelector('.pf-charge-del-btn').addEventListener('click', () => {
            pfChargesData = pfChargesData.filter(x => x.idx !== c.idx);
            renderPfChargeRows();
            syncPfChargeInputs();
            _recalcPfTotals();
        });
        tbody.appendChild(tr);
    });
};

const syncPfChargeInputs = function() {
    const container = document.getElementById('pfChargeInputsContainer');
    if (!container) return;
    container.innerHTML = '';
    pfChargesData.forEach((c, i) => {
        container.innerHTML += `
            <input type="hidden" name="pi_charges[${i}][extra_charge_id]" value="${c.extra_charge_id || ''}">
            <input type="hidden" name="pi_charges[${i}][label]" value="${(c.label || '').replace(/"/g, '&quot;')}">
            <input type="hidden" name="pi_charges[${i}][amount]" value="${c.amount || 0}">
            <input type="hidden" name="pi_charges[${i}][tax_id]" value="${c.tax_id || ''}">
        `;
    });
};

const openPfChargeModal = function(editIdx = null) {
    const isEdit = editIdx !== null;
    const c = isEdit ? pfChargesData.find(x => x.idx === editIdx) : null;

    const modalEl = document.getElementById('pfChargeModal');
    cleanFormInputFeedback(modalEl);

    document.getElementById('pfChargeModalTitle').textContent = isEdit ? 'Edit Charge' : 'Add Charge';
    document.getElementById('pfChargeEditIdx').value = isEdit ? editIdx : '';
    document.getElementById('pfChargeModalSaveBtn').textContent = isEdit ? 'Save Charge' : 'Add Charge';

    const typeSelect = document.getElementById('pfChargeModalType');
    typeSelect.innerHTML = '<option value="">Custom / Other Charge</option>' +
        pfApplicableCharges.map(ec =>
            `<option value="${ec.id}" data-default-tax="${ec.default_tax_id || ''}">${ec.name}</option>`
        ).join('');

    const taxSelect = document.getElementById('pfChargeModalTax');
    taxSelect.innerHTML = '<option value="">No Tax</option>' +
        pfApplicableTaxes.map(t => `<option value="${t.id}">${t.name}</option>`).join('');

    document.getElementById('pfChargeModalLabel').value  = c ? (c.label || '') : '';
    document.getElementById('pfChargeModalAmount').value = c ? (c.amount || '') : '';

    const initialTypeVal = c ? (String(c.extra_charge_id || '')) : '';
    const initialTaxVal  = c ? (String(c.tax_id || '')) : '';

    initSelect2('#pfChargeModalType', {
        dropdownParent: jQuery('#pfChargeModal'),
        allowClear: false,
        placeholder: 'Custom / Other Charge',
    });
    initSelect2('#pfChargeModalTax', { dropdownParent: jQuery('#pfChargeModal'), placeholder: 'No Tax' });

    jQuery('#pfChargeModalType').val(initialTypeVal).trigger('change');
    jQuery('#pfChargeModalTax').val(initialTaxVal).trigger('change');

    _pfModalCurrentSacCode = c ? (c.sac_code || '') : '';

    jQuery('#pfChargeModalType').off('change.pfcharge').on('change.pfcharge', function() {
        const selectedId = jQuery(this).val();
        _pfModalCurrentSacCode = '';
        if (!selectedId) return;
        const ec = pfApplicableCharges.find(x => String(x.id) === String(selectedId));
        if (!ec) return;
        _pfModalCurrentSacCode = ec.sac_code || '';
        const labelEl = document.getElementById('pfChargeModalLabel');
        const isAutoLabel = !labelEl.value.trim() || pfApplicableCharges.some(x => x.name === labelEl.value.trim());
        if (isAutoLabel) labelEl.value = ec.name;
        if (ec.default_tax_id && !jQuery('#pfChargeModalTax').val()) {
            jQuery('#pfChargeModalTax').val(ec.default_tax_id).trigger('change');
        }
    });

    setButtonLoading(document.getElementById('pfChargeModalSaveBtn'), false);
    new bootstrap.Modal(modalEl).show();
};

const savePfChargeFromModal = function() {
    const label  = document.getElementById('pfChargeModalLabel').value.trim();
    const amount = parseFloat(document.getElementById('pfChargeModalAmount').value) || 0;
    if (!label) {
        showFormInputFeedback(document.getElementById('pfChargeModalLabel'), 'Label is required.');
        return;
    }
    if (amount <= 0) {
        showFormInputFeedback(document.getElementById('pfChargeModalAmount'), 'Enter a valid amount.');
        return;
    }

    const editIdx       = document.getElementById('pfChargeEditIdx').value;
    const extraChargeId = jQuery('#pfChargeModalType').val() || '';
    const taxId         = jQuery('#pfChargeModalTax').val() || '';

    if (editIdx !== '') {
        const existing = pfChargesData.find(x => x.idx === parseInt(editIdx));
        if (existing) {
            existing.extra_charge_id = extraChargeId;
            existing.label    = label;
            existing.amount   = amount;
            existing.tax_id   = taxId;
            existing.sac_code = _pfModalCurrentSacCode || '';
        }
    } else {
        pfChargesData.push({ idx: _pfChargeIdx++, extra_charge_id: extraChargeId, label, amount, tax_id: taxId, sac_code: _pfModalCurrentSacCode || '' });
    }

    bootstrap.Modal.getInstance(document.getElementById('pfChargeModal')).hide();
    renderPfChargeRows();
    syncPfChargeInputs();
    _recalcPfTotals();
};

document.getElementById('addPfChargeBtn')?.addEventListener('click', () => openPfChargeModal());


/* ===================================================
   PROFORMA INVOICE — ROUND-OFF TOGGLE
=================================================== */

const initPfRoundOffToggle = function() {
    const wrap   = document.getElementById('pfRoundOffBtnWrap');
    const btn    = document.getElementById('togglePfRoundOffBtn');
    const label  = document.getElementById('togglePfRoundOffLabel');
    const roMode = window.sysDefaultConfig?.roundOff?.mode || 'off';
    if (!wrap || roMode !== 'manual') return;
    wrap.classList.remove('d-none');
    if (pfRoundOffEnabled) {
        label.textContent = 'Remove Round Off';
        btn.classList.remove('btn-outline-secondary');
        btn.classList.add('btn-secondary');
    } else {
        label.textContent = 'Apply Round Off';
        btn.classList.remove('btn-secondary');
        btn.classList.add('btn-outline-secondary');
    }
};

document.getElementById('togglePfRoundOffBtn')?.addEventListener('click', function() {
    pfRoundOffEnabled = !pfRoundOffEnabled;
    const label = document.getElementById('togglePfRoundOffLabel');
    label.textContent = pfRoundOffEnabled ? 'Remove Round Off' : 'Apply Round Off';
    this.classList.toggle('btn-outline-secondary', !pfRoundOffEnabled);
    this.classList.toggle('btn-secondary', pfRoundOffEnabled);
    _recalcPfTotals();
});


/* ===================================================
   PROFORMA INVOICE — BILLING ADDRESS
=================================================== */

const _pfResolvePosDisplay = function(gstin, state, ctx) {
    const posEl = document.getElementById('pfPlaceOfSupply');
    if (!posEl) return;
    const g = (gstin || '').trim();
    if (g.length === 15) {
        const code = g.substring(0, 2);
        const name = _pfGstStates[code];
        if (name) { posEl.textContent = `${name} (${code})`; return; }
    }
    if (state) { posEl.textContent = state; return; }
    const posName = (ctx || {}).place_of_supply_name || '';
    const posCode = (ctx || {}).place_of_supply_code || '';
    posEl.textContent = posName
        ? (posCode ? `${posName} (${posCode})` : posName)
        : '— unknown, will default to IGST —';
};

const _pfSyncBillingAddressJson = function() {
    document.getElementById('pfBillingAddressJson').value =
        (_pfBillAddrData && Object.keys(_pfBillAddrData).length > 0) ? JSON.stringify(_pfBillAddrData) : '';
};

const _pfFormatAddrDisplay = function(addr) {
    if (!addr || !Object.keys(addr).length) return '—';
    const lines = [];
    if (addr.attention) lines.push(`<strong>${addr.attention}</strong>`);
    const street = [addr.address_line1, addr.address_line2].filter(Boolean).join(', ');
    if (street) lines.push(street);
    const cityState = [addr.city, addr.state].filter(Boolean).join(', ');
    if (cityState || addr.postal_code) lines.push([cityState, addr.postal_code].filter(Boolean).join(' – '));
    if (addr.gstin) lines.push(`<span class="text-muted">GSTIN: ${addr.gstin}</span>`);
    return lines.join('<br>');
};

const _pfHideBillDisplay = function() {
    document.getElementById('pfBillAddrDisplayWrap').classList.add('d-none');
    document.getElementById('pfBillAddrSelectWrap').classList.remove('d-none');
    document.getElementById('pfAddNewBillingAddressBtn').classList.remove('d-none');
    document.getElementById('pfChangeBillingAddressBtn').classList.add('d-none');
    document.getElementById('pfEditBillingAddressBtn').classList.add('d-none');
    document.getElementById('pfCancelBillingAddressBtn').classList.add('d-none');
};

const _pfShowBillDisplay = function(addr) {
    document.getElementById('pfBillAddrText').innerHTML = _pfFormatAddrDisplay(addr);
    document.getElementById('pfBillAddrDisplayWrap').classList.remove('d-none');
    document.getElementById('pfBillAddrSelectWrap').classList.add('d-none');
    document.getElementById('pfAddNewBillingAddressBtn').classList.add('d-none');
    document.getElementById('pfChangeBillingAddressBtn').classList.remove('d-none');
    document.getElementById('pfEditBillingAddressBtn').classList.remove('d-none');
    document.getElementById('pfCancelBillingAddressBtn').classList.add('d-none');
};

const _pfShowBillSelectForChange = function() {
    document.getElementById('pfBillAddrDisplayWrap').classList.add('d-none');
    document.getElementById('pfBillAddrSelectWrap').classList.remove('d-none');
    document.getElementById('pfAddNewBillingAddressBtn').classList.remove('d-none');
    document.getElementById('pfChangeBillingAddressBtn').classList.add('d-none');
    document.getElementById('pfEditBillingAddressBtn').classList.add('d-none');
    document.getElementById('pfCancelBillingAddressBtn').classList.remove('d-none');
};

const _pfBillingAddressChanged = function(_this) {
    const val = _this.value;
    const ctx = JSON.parse(document.getElementById('addProformaForm').dataset.ctx || '{}');
    if (!val) {
        _pfBillAddrSource = null;
        _pfBillAddrData   = {};
        _pfHideBillDisplay();
        document.getElementById('pfBillingAddressJson').value = '';
        _pfResolvePosDisplay(ctx.customer_gstin || '', '', ctx);
        return;
    }
    if (val === '_snapshot') {
        _pfBillAddrSource = 'snapshot';
    } else {
        _pfBillAddrSource = 'customer';
        _pfBillAddrData   = _pfBillAddrCustomerAddresses.find(a => String(a.id) === String(val)) || {};
    }
    _pfSyncBillingAddressJson();
    _pfShowBillDisplay(_pfBillAddrData);
    _pfResolvePosDisplay(_pfBillAddrData.gstin || ctx.customer_gstin || '', _pfBillAddrData.state || '', ctx);
    _recalcPfTotals();
};

document.getElementById('pfAddNewBillingAddressBtn')?.addEventListener('click', function() {
    const ctx = JSON.parse(document.getElementById('addProformaForm').dataset.ctx || '{}');
    const customerId = ctx.customer_id;
    if (!customerId) return;
    openCustomerAddressModal(customerId, 'billing', {
        onSaved: function(addr) {
            _pfBillAddrCustomerAddresses.push(addr);
            const billSelect = jQuery('#pfBillingAddressId');
            billSelect.append(new Option(addr.label, addr.id));
            billSelect.val(addr.id).trigger('change');
        },
    });
});

document.getElementById('pfChangeBillingAddressBtn')?.addEventListener('click', () => _pfShowBillSelectForChange());

document.getElementById('pfEditBillingAddressBtn')?.addEventListener('click', function() {
    const ctx = JSON.parse(document.getElementById('addProformaForm').dataset.ctx || '{}');
    const customerId = ctx.customer_id;
    if (!customerId) return;
    if (_pfBillAddrSource === 'customer') {
        const addrId = jQuery('#pfBillingAddressId').val();
        openCustomerAddressModal(customerId, 'billing', {
            editId:      addrId,
            prefillData: _pfBillAddrData,
            onSaved: function(addr) {
                _pfBillAddrData = addr;
                jQuery('#pfBillingAddressId').find(`option[value="${addrId}"]`).text(addr.label);
                const idx = _pfBillAddrCustomerAddresses.findIndex(a => String(a.id) === String(addrId));
                if (idx !== -1) _pfBillAddrCustomerAddresses[idx] = addr;
                _pfSyncBillingAddressJson();
                _pfShowBillDisplay(addr);
                _pfResolvePosDisplay(addr.gstin || ctx.customer_gstin || '', addr.state || '', ctx);
            },
        });
    } else {
        openCustomerAddressModal(null, 'billing', {
            mode:        'so_local',
            prefillData: _pfBillAddrData,
            onSaved: function(addr) {
                const pfCtx = JSON.parse(document.getElementById('addProformaForm').dataset.ctx || '{}');
                _pfBillAddrData = addr;
                _pfSyncBillingAddressJson();
                _pfShowBillDisplay(addr);
                _pfResolvePosDisplay(addr.gstin || pfCtx.customer_gstin || '', addr.state || '', pfCtx);
            },
        });
    }
});

document.getElementById('pfCancelBillingAddressBtn')?.addEventListener('click', function() {
    if (_pfBillAddrData && Object.keys(_pfBillAddrData).length > 0) {
        _pfShowBillDisplay(_pfBillAddrData);
    } else {
        _pfHideBillDisplay();
    }
});


/* ===================================================
   PROFORMA INVOICE — SAVE HANDLER
=================================================== */

document.getElementById('pfSaveBtn')?.addEventListener('click', async function() {
    const form = document.getElementById('addProformaForm');
    const ctx  = _pfCtx;
    if (!ctx) return;

    const roMode   = window.sysDefaultConfig?.roundOff?.mode || 'off';
    const roundOff = (roMode === 'auto' || (roMode === 'manual' && pfRoundOffEnabled)) ? 1 : 0;

    const _pfDiscInfoS = ctx.discount_info || {};
    const _pfSoBaseS   = parseFloat(ctx.subtotal_after_item_discount || 0);
    const _pfSoFlatS   = parseFloat(ctx.order_discount_amount || 0);
    let   _pfDiscRateS = 0;
    if (_pfDiscInfoS.type === 'percent' && parseFloat(_pfDiscInfoS.value || 0) > 0) {
        _pfDiscRateS = parseFloat(_pfDiscInfoS.value);
    } else if (_pfSoBaseS > 0 && _pfSoFlatS > 0) {
        _pfDiscRateS = (_pfSoFlatS / _pfSoBaseS) * 100;
    }

    const payload = {
        sales_order_id:            parseInt(document.getElementById('pfFormSoId').value),
        proforma_number:           document.getElementById('pfNumberPreview').value.trim(),
        proforma_number_suggested: document.getElementById('pfNumberSuggested').value,
        proforma_date:             document.getElementById('pfProformaDate').value,
        valid_until:               document.getElementById('pfValidUntilDate').value.trim() || null,
        payment_terms:             document.getElementById('pfPaymentTermsDisplay').value.trim() || null,
        notes:                     document.getElementById('pfNotes').value.trim() || null,
        order_discount_rate:       _pfDiscRateS,
        discount_info:             ctx.discount_info,
        round_off_amount:          roundOff,
        adjustment_label:          ctx.adjustment_label || null,
        adjustment_amount:         parseFloat(ctx.adjustment_amount || 0),
        billing_address_snapshot:  JSON.parse(document.getElementById('pfBillingAddressJson').value || 'null') || ctx.billing_address_snapshot,
        customer_gstin:            (_pfBillAddrData.gstin || ctx.customer_gstin || '').trim().toUpperCase() || null,
        shipping_address_snapshot: ctx.shipping_address_snapshot,
        reverse_charge:            document.getElementById('pfReverseCharge')?.checked ? 1 : 0,
        invoice_terms:             getPfTermsValue(),
        mode:                      _pfMode,
        pi_charges:                pfChargesData.filter(c => (parseFloat(c.amount) || 0) > 0).map(c => ({
            extra_charge_id: c.extra_charge_id ? parseInt(c.extra_charge_id) : null,
            label:           c.label || '',
            amount:          parseFloat(c.amount) || 0,
            tax_id:          c.tax_id ? parseInt(c.tax_id) : null,
        })),
    };

    cleanFormInputFeedback(form);

    try {
        const isEditMode = (_pfMode === 'edit' || _pfMode === 'refresh');
        const endpoint   = isEditMode ? `/sales/proforma-invoices/${_pfEditId}` : '/sales/proforma-invoices';
@if($pfContext === 'pi')
        const wasSent    = isEditMode && _pfData?.status === 'sent';
@else
        const wasSent    = isEditMode && (_pfList || []).find(p => p.id === _pfEditId)?.status === 'sent';
@endif
        const savedPfId  = _pfEditId;

        await api.post(endpoint, payload);
        bootstrap.Offcanvas.getInstance(document.getElementById('addProformaInvoice'))?.hide();

        _pfMode   = 'create';
        _pfEditId = null;
        document.getElementById('addProformaInvoiceTitle').textContent = 'New Proforma Invoice';
        document.getElementById('pfSaveBtn').textContent = 'Create Proforma Invoice';
        document.getElementById('pfNumberPreview').readOnly = false;

@if($pfContext === 'pi')
        if (isEditMode) {
            notyf.success("Proforma invoice updated");
            if (wasSent) {
                showConfirmation(
                    'Proforma invoice updated. Would you like to resend it to the customer?',
                    'info',
                    { text: 'Yes, Resend', class: 'btn-primary', callback: () => openEmailModal() },
                    { text: 'Skip' }
                );
            }
        } else {
            notyf.success("Proforma invoice created");
        }
        loadPf();
@else
        if (isEditMode) {
            notyf.success("Proforma invoice updated");
            if (_pfReturnToPiDetail) {
                _pfReturnToPiDetail = false;
                window.location.href = `/sales/proforma-invoices/${savedPfId}/`;
                return;
            }
            if (wasSent) {
                showConfirmation(
                    'Proforma invoice updated. Would you like to resend it to the customer?',
                    'info',
                    { text: 'Yes, Resend', class: 'btn-primary', callback: () => openPfEmailComposer(savedPfId) },
                    { text: 'Skip' }
                );
            }
        } else {
            notyf.success("Proforma invoice created");
        }
        refreshSalesOrderProformas(_soDetails.id, _soDetails.status);
        refreshSalesOrderHistory(_soDetails.id);
@endif
    } catch (err) {
        handleApiError(err, form);
    }
});


/* ===================================================
   PUBLIC API — called by page-level scripts
=================================================== */

// Opens the drawer in create mode. The caller fetches form context, then passes it here.
const pfDrawerOpenCreate = function(ctx) {
    _pfMode   = 'create';
    _pfEditId = null;
    _populatePfDrawer(ctx, 'New Proforma Invoice', 'Create Proforma Invoice', false);
    // Prefill SO charges (ctx.so_charges is only present on SO pages)
    (ctx.so_charges || []).forEach(c => {
        pfChargesData.push({ idx: _pfChargeIdx++, extra_charge_id: c.extra_charge_id || '', label: c.label || '', amount: c.amount || 0, tax_id: c.tax_id || '', sac_code: c.sac_code || '' });
    });
    renderPfChargeRows();
    syncPfChargeInputs();
    new bootstrap.Offcanvas(document.getElementById('addProformaInvoice')).show();
};

window.openEditProforma      = openEditProforma;
window.openRefreshProforma   = openRefreshProforma;
window.pfDrawerOpenCreate    = pfDrawerOpenCreate;
window.savePfChargeFromModal = savePfChargeFromModal;
window.togglePfTermsEditor   = togglePfTermsEditor;

})(); // end IIFE
</script>
@endpush
