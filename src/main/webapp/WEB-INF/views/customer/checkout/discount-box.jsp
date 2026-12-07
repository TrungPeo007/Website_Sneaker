<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%--
  Khung voucher kiểu Shopee cho trang thanh toán. Nhúng vào checkout.jsp BÊN TRONG form đặt hàng:

      <jsp:include page="/WEB-INF/views/discount-box.jsp">
          <jsp:param name="subtotal" value="${subtotal}" />
          <jsp:param name="coupon" value="${f.couponCode}" />
          <jsp:param name="voucher" value="${f.voucherCode}" />
      </jsp:include>

  - Ở cột tóm tắt chỉ có 1 dòng "Voucher ........ Áp voucher" (chữ gạch chân). Bấm vào mở bảng chọn.
  - Bảng chọn: Coupon của shop + Voucher, mỗi mã là 1 tấm vé, bấm vào để chọn (mỗi loại chọn tối đa 1).
      * Mã đủ điều kiện              -> hiện, chọn được
      * Mã chưa đủ giá trị đơn tối thiểu -> ẨN (không hiện)
      * Mã hết lượt / đã dùng        -> hiện mờ xám + nhãn vàng "Hết lượt" / "Đã sử dụng"
      * Mã hết hạn                   -> hiện mờ xám + nhãn "Hết hạn"
  - Mã đã chọn nằm trong 2 input ẩn couponCode / voucherCode, form đặt hàng gửi đi như cũ.
  - Sau khi chọn, file phát sự kiện document "discount:change" và tự cập nhật các phần tử có
    data-co-discount (dòng "Giảm giá") và data-co-total (dòng "Tổng thanh toán") nếu trang có.
  - CSS nằm ngay trong file này, không cần file .css riêng.
--%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/assets/css/customer/discount-box.css">
<div class="dx" id="discountBox" data-subtotal="${param.subtotal}">
    <input type="hidden" id="dbCoupon" name="couponCode" value="<c:out value='${param.coupon}'/>">
    <input type="hidden" id="dbVoucher" name="voucherCode" value="<c:out value='${param.voucher}'/>">

    <div class="dx-row">
        <div class="dx-row-l">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5v2"/><path d="M15 11v2"/><path d="M15 17v2"/><path d="M5 5h14a2 2 0 0 1 2 2v3a2 2 0 0 0 0 4v3a2 2 0 0 1-2 2h-14a2 2 0 0 1-2-2v-3a2 2 0 0 0 0-4v-3a2 2 0 0 1 2-2"/></svg>
            <span>Voucher</span>
        </div>
        <button type="button" class="dx-link" id="dxOpen" aria-haspopup="dialog">Áp voucher</button>
    </div>
    <div class="dx-chips" id="dxChips"></div>
    <div class="dx-hint" id="dxHint" role="status"></div>

    <div class="dx-modal" id="dxModal" hidden>
        <div class="dx-overlay" data-dx-close></div>
        <div class="dx-sheet" role="dialog" aria-modal="true" aria-labelledby="dxTitle">
            <div class="dx-head">
                <h3 id="dxTitle">Chọn voucher</h3>
                <button type="button" class="dx-x" id="dxClose" data-dx-close aria-label="Đóng">
                    <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M18 6l-12 12"/><path d="M6 6l12 12"/></svg>
                </button>
            </div>
            <div class="dx-body" id="dxBody"></div>
            <div class="dx-foot">
                <div class="dx-sum" id="dxSum"></div>
                <button type="button" class="dx-ok" id="dxOk">Đồng ý</button>
            </div>
        </div>
    </div>
</div>

<script>
(function () {
    var box = document.getElementById('discountBox');
    var subtotal = parseInt(box.dataset.subtotal || '0', 10);
    var ctx = '${pageContext.request.contextPath}';
    var inC = document.getElementById('dbCoupon');
    var inV = document.getElementById('dbVoucher');
    var openBtn = document.getElementById('dxOpen');
    var chips = document.getElementById('dxChips');
    var hint = document.getElementById('dxHint');
    var modal = document.getElementById('dxModal');
    var bodyEl = document.getElementById('dxBody');
    var sumEl = document.getElementById('dxSum');
    var okBtn = document.getElementById('dxOk');
    // Đưa bảng chọn ra ngoài cột tóm tắt để không bị cắt bởi overflow/transform của trang
    document.body.appendChild(modal);

    var data = { coupons: [], vouchers: [], loaded: false, failed: false };
    var sel = { c: (inC.value || '').trim().toUpperCase(), v: (inV.value || '').trim().toUpperCase() };
    var tmp = { c: '', v: '' };

    var SECTIONS = [
        { key: 'c', title: 'Coupon của shop', label: 'COUPON', cls: 'cp' },
        { key: 'v', title: 'Voucher', label: 'VOUCHER', cls: 'vc' }
    ];

    /* ---------- tiện ích ---------- */
    function money(n) { return Math.round(n).toLocaleString('vi-VN') + '₫'; }
    function short(n) {
        if (n >= 1000000) return (Math.round(n / 100000) / 10).toString().replace('.', ',') + 'Tr';
        if (n >= 1000) return Math.round(n / 1000) + 'K';
        return String(n);
    }
    function pad(n) { return n < 10 ? '0' + n : '' + n; }
    function el(tag, cls, text) {
        var n = document.createElement(tag);
        if (cls) n.className = cls;
        if (text != null) n.textContent = text;
        return n;
    }
    function parseDate(v) {
        if (!v) return null;
        var d = new Date(v);
        return isNaN(d.getTime()) ? null : d;
    }
    function fmtDate(d) { return pad(d.getDate()) + '/' + pad(d.getMonth() + 1) + '/' + d.getFullYear(); }
    function calc(it, base) {
        var d = it.type === 'PERCENT' ? Math.floor(base * it.value / 100) : it.value;
        if (it.type === 'PERCENT' && it.maxDiscount && d > it.maxDiscount) d = it.maxDiscount;
        return Math.max(0, Math.min(d, base));
    }
    function find(list, code) {
        for (var i = 0; i < list.length; i++) if (String(list[i].code).toUpperCase() === code) return list[i];
        return null;
    }
    function listOf(key) { return key === 'c' ? data.coupons : data.vouchers; }

    // ok = chọn được | hide = chưa đủ giá trị đơn tối thiểu (ẩn) | off = hết lượt / đã dùng / hết hạn (mờ xám)
    function kindOf(it) {
        if (it.usable) return 'ok';
        if (it.status === 'ACTIVE' && it.minOrder > subtotal) return 'hide';
        return 'off';
    }
    function badgeOf(it) {
        if (it.status === 'EXPIRED') return { t: 'Hết hạn', cls: 'grey' };
        if (it.status === 'USED_UP') return { t: 'Hết lượt', cls: '' };
        return { t: 'Đã sử dụng', cls: '' };
    }
    function usableCount() {
        var n = 0;
        data.coupons.concat(data.vouchers).forEach(function (it) { if (it.usable) n++; });
        return n;
    }

    /* ---------- cập nhật dòng tổng ở trang thanh toán ---------- */
    function setText(selector, text) {
        var nodes = document.querySelectorAll(selector);
        for (var i = 0; i < nodes.length; i++) nodes[i].textContent = text;
    }
    function bindTotals(d) {
        var disc = d.totalDiscount || 0;
        var fin = d.finalAmount != null ? d.finalAmount : subtotal - disc;
        setText('[data-co-discount], #coDiscount, #co-discount', disc > 0 ? '-' + money(disc) : '0₫');
        setText('[data-co-total], #coTotal, #co-total', money(fin));
        document.dispatchEvent(new CustomEvent('discount:change', {
            detail: {
                subtotal: subtotal, couponCode: sel.c, voucherCode: sel.v,
                couponDiscount: d.couponDiscount || 0, voucherDiscount: d.voucherDiscount || 0,
                totalDiscount: disc, finalAmount: fin
            }
        }));
    }

    /* ---------- dòng tóm tắt ngoài trang ---------- */
    function setHint(text, err) {
        hint.className = 'dx-hint' + (err ? ' err' : '');
        hint.textContent = text || '';
    }

    function renderChips(cDisc, vDisc) {
        chips.innerHTML = '';
        SECTIONS.forEach(function (s) {
            var code = sel[s.key];
            if (!code) return;
            var amount = s.key === 'c' ? cDisc : vDisc;
            var chip = el('span', 'dx-chip ' + s.cls);
            chip.appendChild(el('i'));
            chip.appendChild(el('b', null, code));
            if (amount > 0) chip.appendChild(el('em', null, '-' + money(amount)));
            var x = el('button');
            x.type = 'button';
            x.setAttribute('aria-label', 'Bỏ ' + code);
            x.innerHTML = '<svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M18 6l-12 12"/><path d="M6 6l12 12"/></svg>';
            x.addEventListener('click', function () {
                sel[s.key] = '';
                (s.key === 'c' ? inC : inV).value = '';
                apply();
            });
            chip.appendChild(x);
            chips.appendChild(chip);
        });
    }

    function localEstimate() {
        var ci = sel.c ? find(data.coupons, sel.c) : null;
        var vi = sel.v ? find(data.vouchers, sel.v) : null;
        var c = ci ? calc(ci, subtotal) : 0;
        var v = vi ? calc(vi, subtotal - c) : 0;
        return { c: c, v: v };
    }

    function refreshRow() {
        var has = !!(sel.c || sel.v);
        openBtn.textContent = has ? 'Đổi voucher' : 'Áp voucher';
        if (!has) {
            if (data.failed) setHint('Không tải được voucher, thử lại sau.', true);
            else if (data.loaded && usableCount() > 0) setHint('Có ' + usableCount() + ' voucher dùng được cho đơn này.');
            else setHint('');
        }
    }

    // Hỏi server số tiền giảm chính xác rồi cập nhật chip + tổng
    function apply() {
        var est = localEstimate();
        renderChips(est.c, est.v);
        refreshRow();
        if (!sel.c && !sel.v) {
            bindTotals({ totalDiscount: 0, finalAmount: subtotal });
            return;
        }
        var body = new URLSearchParams();
        body.append('subtotal', subtotal);
        body.append('coupon', sel.c);
        body.append('voucher', sel.v);
        var csrf = document.querySelector('input[name="_csrf"]');
        if (csrf) body.append('_csrf', csrf.value);

        fetch(ctx + '/api/discount/preview', { method: 'POST', body: body })
            .then(function (r) { return r.json(); })
            .then(function (d) {
                if (!d.ok) {
                    setHint(d.message, true);
                    bindTotals({ totalDiscount: 0, finalAmount: subtotal });
                    return;
                }
                setHint('');
                renderChips(d.couponDiscount || 0, d.voucherDiscount || 0);
                bindTotals(d);
            })
            .catch(function () { setHint('Không kiểm tra được voucher, thử lại sau.', true); });
    }

    /* ---------- bảng chọn ---------- */
    function buildCard(it, s, kind) {
        var code = String(it.code).toUpperCase();
        var off = kind === 'off';
        var card = el('div', 'dx-card ' + s.cls + (off ? ' off' : ''));
        card.setAttribute('data-key', s.key);
        card.setAttribute('data-code', code);
        card.setAttribute('role', 'checkbox');
        card.setAttribute('aria-checked', 'false');
        if (off) card.setAttribute('aria-disabled', 'true'); else card.tabIndex = 0;

        var stub = el('div', 'dx-stub');
        stub.appendChild(el('span', 'k', s.label));
        stub.appendChild(el('b', null, it.type === 'PERCENT' ? 'Giảm ' + it.value + '%' : 'Giảm ' + short(it.value)));
        if (it.type === 'PERCENT' && it.maxDiscount) stub.appendChild(el('span', 'm', 'tối đa ' + short(it.maxDiscount)));
        card.appendChild(stub);

        var info = el('div', 'dx-info');
        info.appendChild(el('div', 'dx-name', it.title || code));
        info.appendChild(el('div', 'dx-cond', it.minOrder > 0 ? 'Đơn tối thiểu ' + money(it.minOrder) : 'Áp dụng mọi đơn hàng'));
        var exp = parseDate(it.expiresAt);
        if (exp) {
            var line = el('div', 'dx-exp', (it.status === 'EXPIRED' ? 'Hết hạn: ' : 'HSD: ') + fmtDate(exp));
            if (it.status === 'ACTIVE') {
                var left = Math.ceil((exp.getTime() - Date.now()) / 86400000);
                if (left >= 0 && left <= 3) line.appendChild(el('span', 'dx-soon', left === 0 ? 'Hết hạn hôm nay' : 'Còn ' + left + ' ngày'));
            }
            info.appendChild(line);
        }
        if (!off && it.discount > 0) info.appendChild(el('div', 'dx-save', 'Đơn này được giảm ' + money(it.discount)));
        card.appendChild(info);

        var pick = el('div', 'dx-pick');
        if (off) {
            var b = badgeOf(it);
            pick.appendChild(el('span', 'dx-badge' + (b.cls ? ' ' + b.cls : ''), b.t));
        } else {
            var r = el('span', 'dx-radio');
            r.innerHTML = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="3" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12l5 5l10-10"/></svg>';
            pick.appendChild(r);
            card.addEventListener('click', function () { toggleTmp(s.key, code); });
            card.addEventListener('keydown', function (e) {
                if (e.key === ' ' || e.key === 'Enter') { e.preventDefault(); toggleTmp(s.key, code); }
            });
        }
        card.appendChild(pick);
        return card;
    }

    function renderBody() {
        bodyEl.innerHTML = '';
        if (!data.loaded && !data.failed) { bodyEl.appendChild(el('div', 'dx-empty', 'Đang tải voucher...')); return; }
        if (data.failed) { bodyEl.appendChild(el('div', 'dx-empty', 'Không tải được voucher, thử lại sau.')); return; }

        var any = false;
        SECTIONS.forEach(function (s) {
            var items = listOf(s.key).map(function (it) { return { it: it, kind: kindOf(it) }; })
                .filter(function (x) { return x.kind !== 'hide'; });
            if (!items.length) return;
            any = true;
            var head = el('div', 'dx-sec-h');
            head.appendChild(el('span', null, s.title));
            head.appendChild(el('small', null, 'Chọn tối đa 1'));
            bodyEl.appendChild(head);

            var okItems = items.filter(function (x) { return x.kind === 'ok'; });
            var offItems = items.filter(function (x) { return x.kind === 'off'; });
            okItems.forEach(function (x) { bodyEl.appendChild(buildCard(x.it, s, 'ok')); });
            if (offItems.length) {
                if (okItems.length) bodyEl.appendChild(el('div', 'dx-sep', 'Không khả dụng'));
                offItems.forEach(function (x) { bodyEl.appendChild(buildCard(x.it, s, 'off')); });
            }
        });
        if (!any) {
            var e = el('div', 'dx-empty');
            e.innerHTML = '<svg width="44" height="44" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M15 5v2"/><path d="M15 11v2"/><path d="M15 17v2"/><path d="M5 5h14a2 2 0 0 1 2 2v3a2 2 0 0 0 0 4v3a2 2 0 0 1-2 2h-14a2 2 0 0 1-2-2v-3a2 2 0 0 0 0-4v-3a2 2 0 0 1 2-2"/></svg>';
            e.appendChild(document.createTextNode('Chưa có voucher phù hợp với đơn hàng này.'));
            bodyEl.appendChild(e);
        }
        refreshSel();
    }

    function refreshSel() {
        var cards = bodyEl.querySelectorAll('.dx-card');
        for (var i = 0; i < cards.length; i++) {
            var on = tmp[cards[i].getAttribute('data-key')] === cards[i].getAttribute('data-code');
            cards[i].classList.toggle('sel', on);
            cards[i].setAttribute('aria-checked', on ? 'true' : 'false');
        }
        var ci = tmp.c ? find(data.coupons, tmp.c) : null;
        var vi = tmp.v ? find(data.vouchers, tmp.v) : null;
        var c = ci ? calc(ci, subtotal) : 0;
        var v = vi ? calc(vi, subtotal - c) : 0;
        var n = (ci ? 1 : 0) + (vi ? 1 : 0);
        sumEl.innerHTML = '';
        if (!n) { sumEl.textContent = 'Chưa chọn voucher'; return; }
        sumEl.appendChild(document.createTextNode('Đã chọn ' + n + ' · Tiết kiệm '));
        sumEl.appendChild(el('strong', null, money(c + v)));
    }

    function toggleTmp(key, code) {
        tmp[key] = tmp[key] === code ? '' : code;
        refreshSel();
    }

    function openModal() {
        tmp.c = sel.c; tmp.v = sel.v;
        renderBody();
        modal.hidden = false;
        document.documentElement.classList.add('dx-lock');
        requestAnimationFrame(function () { modal.classList.add('open'); });
        document.getElementById('dxClose').focus();
    }
    function closeModal() {
        modal.classList.remove('open');
        document.documentElement.classList.remove('dx-lock');
        setTimeout(function () { modal.hidden = true; }, 220);
        openBtn.focus();
    }

    openBtn.addEventListener('click', openModal);
    okBtn.addEventListener('click', function () {
        sel.c = tmp.c; sel.v = tmp.v;
        inC.value = sel.c; inV.value = sel.v;
        closeModal();
        apply();
    });
    modal.addEventListener('click', function (e) {
        if (e.target.closest('[data-dx-close]')) closeModal();
    });
    document.addEventListener('keydown', function (e) {
        if (e.key === 'Escape' && !modal.hidden) closeModal();
    });

    /* ---------- tải danh sách voucher ---------- */
    fetch(ctx + '/api/discount/available?subtotal=' + encodeURIComponent(subtotal))
        .then(function (r) { return r.json(); })
        .then(function (d) {
            if (!d.ok) { data.failed = true; }
            else { data.coupons = d.coupons || []; data.vouchers = d.vouchers || []; data.loaded = true; }
            if (!modal.hidden) renderBody();
            if (sel.c || sel.v) apply(); else refreshRow();
        })
        .catch(function () {
            data.failed = true;
            if (!modal.hidden) renderBody();
            refreshRow();
        });

    // Đặt hàng lỗi rồi trang tải lại: hiện lại chip cho mã đã chọn trước đó
    if (sel.c || sel.v) renderChips(0, 0);
    refreshRow();
})();
</script>
