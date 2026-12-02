<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%--
  Khung mã giảm giá kiểu Shopee. Nhúng vào checkout.jsp BÊN TRONG form đặt hàng:

      <jsp:include page="/WEB-INF/views/discount-box.jsp">
          <jsp:param name="subtotal" value="${subtotal}" />
          <jsp:param name="coupon" value="${f.couponCode}" />
          <jsp:param name="voucher" value="${f.voucherCode}" />
      </jsp:include>

  - Khách KHÔNG gõ mã: chọn coupon của shop và voucher của mình ngay trên thẻ.
  - Mã đã chọn nằm trong 2 input ẩn couponCode / voucherCode, form đặt hàng gửi đi như cũ.
  - Số tiền hiện ở đây chỉ để xem trước; lúc đặt hàng server tính lại.
--%>
<link rel="stylesheet" href="${pageContext.request.contextPath}/static/assets/css/discount-box.css">

<div class="dbox" id="discountBox" data-subtotal="${param.subtotal}">
    <input type="hidden" id="dbCoupon" name="couponCode" value="<c:out value='${param.coupon}'/>">
    <input type="hidden" id="dbVoucher" name="voucherCode" value="<c:out value='${param.voucher}'/>">

    <div class="dbox-title">Mã giảm giá</div>

    <div class="dbox-sec">Coupon của shop</div>
    <div class="dbox-shelf" id="dbCoupons" aria-live="polite">
        <div class="dbox-empty">Đang tải mã giảm giá...</div>
    </div>

    <div class="dbox-sec">Voucher của bạn</div>
    <div class="dbox-shelf" id="dbVouchers" aria-live="polite">
        <div class="dbox-empty">Đang tải voucher...</div>
    </div>

    <div class="dbox-result" id="dbResult" role="status"></div>
    <div class="dbox-link"><a href="${pageContext.request.contextPath}/my/vouchers" target="_blank">Xem tất cả voucher của tôi</a></div>
</div>

<script>
(function () {
    var box = document.getElementById('discountBox');
    var subtotal = parseInt(box.dataset.subtotal || '0', 10);
    var coupon = document.getElementById('dbCoupon');    // input ẩn: mã coupon đang chọn
    var voucher = document.getElementById('dbVoucher');  // input ẩn: mã voucher đang chọn
    var shelfCoupons = document.getElementById('dbCoupons');
    var shelfVouchers = document.getElementById('dbVouchers');
    var result = document.getElementById('dbResult');
    var ctx = '${pageContext.request.contextPath}';
    var money = function (n) { return Number(n).toLocaleString('vi-VN') + 'đ'; };
    var pad = function (n) { return n < 10 ? '0' + n : '' + n; };

    function show(ok, text) {
        result.className = 'dbox-result ' + (ok ? 'ok' : 'err');
        result.textContent = text;
    }

    function clearResult() {
        result.className = 'dbox-result';
        result.textContent = '';
    }

    /* ---------- Xem trước số tiền giảm ---------- */
    function apply() {
        if (!coupon.value.trim() && !voucher.value.trim()) { clearResult(); return; }

        var body = new URLSearchParams();
        body.append('subtotal', subtotal);
        body.append('coupon', coupon.value.trim());
        body.append('voucher', voucher.value.trim());
        var csrf = document.querySelector('input[name="_csrf"]');
        if (csrf) body.append('_csrf', csrf.value);

        fetch(ctx + '/api/discount/preview', { method: 'POST', body: body })
            .then(function (r) { return r.json(); })
            .then(function (d) {
                if (!d.ok) { show(false, d.message); return; }
                show(true, d.totalDiscount > 0
                    ? 'Giảm ' + money(d.totalDiscount) + ', tạm tính còn ' + money(d.finalAmount)
                    : d.message);
            })
            .catch(function () { show(false, 'Không kiểm tra được mã, thử lại sau'); });
    }

    /* ---------- Đánh dấu thẻ đang chọn ---------- */
    function markSelected(shelf, input) {
        var cur = input.value.trim().toUpperCase();
        var cards = shelf.querySelectorAll('.dbox-card');
        for (var i = 0; i < cards.length; i++) {
            var on = cur !== '' && cards[i].getAttribute('data-code') === cur;
            cards[i].classList.toggle('sel', on);
            var pick = cards[i].querySelector('.dbox-pick');
            if (pick && !pick.disabled) pick.textContent = on ? 'Bỏ chọn' : 'Chọn';
        }
    }

    function toggle(shelf, input, code) {
        input.value = input.value.trim().toUpperCase() === code ? '' : code;
        markSelected(shelf, input);
        apply();
    }

    /* ---------- Vẽ thẻ ---------- */
    function el(tag, cls, text) {
        var n = document.createElement(tag);
        if (cls) n.className = cls;
        if (text != null) n.textContent = text;
        return n;
    }

    function fmtDate(v) {
        if (!v) return '';
        var d = new Date(v);
        if (isNaN(d.getTime())) return '';
        return pad(d.getDate()) + '/' + pad(d.getMonth() + 1) + '/' + d.getFullYear();
    }

    function buildCard(c, kind, shelf, input) {
        var code = String(c.code).toUpperCase();
        var card = el('div', 'dbox-card ' + kind + (c.usable ? '' : ' off'));
        card.setAttribute('data-code', code);

        // Tem bên trái: mức giảm
        var stub = el('div', 'dbox-stub');
        if (c.type === 'PERCENT') {
            stub.appendChild(el('b', null, 'Giảm ' + c.value + '%'));
            if (c.maxDiscount) stub.appendChild(el('small', null, 'tối đa ' + money(c.maxDiscount)));
        } else {
            stub.appendChild(el('b', null, 'Giảm ' + money(c.value)));
        }
        card.appendChild(stub);

        // Thông tin
        var info = el('div', 'dbox-info');
        info.appendChild(el('div', 'dbox-name', c.title || code));
        var cond = c.minOrder > 0 ? 'Đơn từ ' + money(c.minOrder) : 'Mọi đơn hàng';
        var exp = fmtDate(c.expiresAt);
        if (exp) cond += ' · HSD ' + exp;
        info.appendChild(el('div', 'dbox-cond', cond));
        if (c.usable && c.discount > 0) {
            info.appendChild(el('div', 'dbox-save', 'Giỏ này được giảm ' + money(c.discount)));
        } else if (c.reason) {
            info.appendChild(el('div', 'dbox-reason', c.reason));
        }
        card.appendChild(info);

        // Nút chọn
        var pick = el('button', 'dbox-pick', 'Chọn');
        pick.type = 'button';
        if (c.usable) {
            pick.addEventListener('click', function () { toggle(shelf, input, code); });
        } else {
            pick.disabled = true;
        }
        card.appendChild(pick);
        return card;
    }

    function fill(shelf, input, list, kind, emptyText) {
        shelf.innerHTML = '';
        if (!list || !list.length) { shelf.appendChild(el('div', 'dbox-empty', emptyText)); return; }
        list.forEach(function (c) { shelf.appendChild(buildCard(c, kind, shelf, input)); });
        markSelected(shelf, input);
    }

    function fail(shelf, text) {
        shelf.innerHTML = '';
        shelf.appendChild(el('div', 'dbox-empty', text));
    }

    /* ---------- Tải danh sách ---------- */
    fetch(ctx + '/api/discount/available?subtotal=' + encodeURIComponent(subtotal))
        .then(function (r) { return r.json(); })
        .then(function (d) {
            if (!d.ok) {
                fail(shelfCoupons, d.message || 'Không tải được mã giảm giá');
                fail(shelfVouchers, d.message || 'Không tải được voucher');
                return;
            }
            fill(shelfCoupons, coupon, d.coupons, 'coupon', 'Hiện chưa có coupon nào của shop');
            fill(shelfVouchers, voucher, d.vouchers, 'voucher', 'Bạn chưa có voucher nào dùng được');
        })
        .catch(function () {
            fail(shelfCoupons, 'Không tải được mã giảm giá, thử lại sau');
            fail(shelfVouchers, 'Không tải được voucher, thử lại sau');
        });

    // Đặt hàng lỗi rồi trang tải lại: tự tính lại giảm cho mã đã chọn trước đó
    if (coupon.value.trim() || voucher.value.trim()) apply();
})();
</script>
