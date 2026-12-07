/*
=====================================================
product-review.js - Đánh giá sản phẩm (sao + bình luận)
PolySneaker  |  đặt tại: static/assets/js/
- Ai cũng xem được đánh giá.
- Chưa đăng nhập mà bấm đánh giá -> hiện popup "Bạn cần đăng nhập" có nút sang trang login.
- 1 tài khoản đánh giá bao nhiêu lần cũng được: mỗi lần gửi là 1 đánh giá mới.
- Đánh giá của chính mình có nút "Xóa".
- Dữ liệu lấy từ /api/reviews (ReviewApiController).
=====================================================
*/
(function () {
    'use strict';

    var root = document.getElementById('pdReviews');
    if (!root) return;

    var ctx = root.getAttribute('data-ctx') || '';
    var productId = root.getAttribute('data-product');
    var API = ctx + '/api/reviews';
    var LABELS = ['Chọn số sao', 'Rất tệ', 'Tệ', 'Bình thường', 'Tốt', 'Tuyệt vời'];

    function $(id) { return document.getElementById(id); }

    var el = {
        heading: $('rvHeading'),
        avg: $('rvAvg'),
        avgStars: $('rvAvgStars'),
        total: $('rvTotal'),
        dist: $('rvDist'),
        note: $('rvFilterNote'),
        list: $('rvList'),
        more: $('rvMore'),
        form: $('rvForm'),
        formTitle: $('rvFormTitle'),
        pick: $('rvPick'),
        pickText: $('rvPickText'),
        comment: $('rvComment'),
        count: $('rvCount'),
        msg: $('rvFormMsg'),
        submit: $('rvSubmit'),
        notice: $('rvNotice'),
        modal: $('rvModal')
    };

    var state = {
        star: 0,          // 0 = tất cả, 1..5 = đang lọc theo số sao
        page: 0,
        loggedIn: false,
        canReview: false,
        picked: 0,
        busy: false
    };

    /* ---------- Thông báo nhỏ: dùng lại khung #pdToast của trang ---------- */
    var toastTimer;
    function toast(text, isErr) {
        var t = $('pdToast');
        if (!t) return;
        t.textContent = text;
        t.className = 'pd-toast show' + (isErr ? ' err' : '');
        clearTimeout(toastTimer);
        toastTimer = setTimeout(function () { t.className = 'pd-toast'; }, 2400);
    }

    /* ---------- Gọi server ---------- */
    function request(path, options) {
        var opt = options || {};
        var headers = { 'Accept': 'application/json', 'X-Requested-With': 'XMLHttpRequest' };
        if (opt.body) headers['Content-Type'] = 'application/x-www-form-urlencoded; charset=UTF-8';
        return fetch(path, {
            method: opt.method || 'GET',
            credentials: 'same-origin',
            headers: headers,
            body: opt.body || undefined
        }).then(function (res) {
            if (res.status === 401) return { ok: false, login: true };
            if (!res.ok) throw new Error('HTTP ' + res.status);
            return res.json();
        });
    }

    function setRate(node, value) {
        node.style.setProperty('--rate', (value * 20) + '%');
    }

    /* ---------- Vẽ phần tổng quan (điểm + thanh phân bố) ---------- */
    function renderSummary(s) {
        var total = s.total || 0;
        el.avg.textContent = (total ? s.average : 0).toFixed(1);
        setRate(el.avgStars, total ? s.average : 0);
        el.total.textContent = total ? total + ' đánh giá' : 'Chưa có đánh giá';

        el.dist.textContent = '';
        for (var i = 0; i < 5; i++) {
            var star = 5 - i;
            var n = (s.counts && s.counts[i]) || 0;
            var pct = total ? Math.round(n * 100 / total) : 0;

            var row = document.createElement('button');
            row.type = 'button';
            row.className = 'rv-dist-row' + (state.star === star ? ' on' : '');
            row.setAttribute('data-star', String(star));
            row.setAttribute('aria-pressed', state.star === star ? 'true' : 'false');

            var label = document.createElement('span');
            label.textContent = star + ' sao';
            var bar = document.createElement('span');
            bar.className = 'rv-bar';
            var fill = document.createElement('i');
            fill.style.width = pct + '%';
            bar.appendChild(fill);
            var num = document.createElement('span');
            num.className = 'rv-dist-n';
            num.textContent = String(n);

            row.appendChild(label);
            row.appendChild(bar);
            row.appendChild(num);
            el.dist.appendChild(row);
        }
    }

    function renderNote() {
        el.note.textContent = '';
        if (!state.star) { el.note.hidden = true; return; }
        el.note.hidden = false;
        var text = document.createElement('span');
        text.textContent = 'Đang xem đánh giá ' + state.star + ' sao';
        var clear = document.createElement('button');
        clear.type = 'button';
        clear.textContent = 'Xem tất cả';
        clear.addEventListener('click', function () { setFilter(0); });
        el.note.appendChild(text);
        el.note.appendChild(clear);
    }

    /* ---------- Vẽ một đánh giá (dùng textContent nên an toàn với nội dung khách nhập) ---------- */
    function renderItem(r) {
        var item = document.createElement('article');
        item.className = 'rv-item' + (r.mine ? ' rv-item--mine' : '');

        var head = document.createElement('div');
        head.className = 'rv-item-head';

        var name = document.createElement('span');
        name.className = 'rv-name';
        name.textContent = r.name + (r.mine ? ' (Bạn)' : '');

        var stars = document.createElement('span');
        stars.className = 'rv-stars';
        stars.textContent = '★★★★★';
        stars.setAttribute('aria-label', r.rating + ' sao');
        setRate(stars, r.rating);

        var date = document.createElement('span');
        date.className = 'rv-date';
        date.textContent = (r.createdAt || '') + (r.edited ? ' · Đã chỉnh sửa' : '');

        head.appendChild(name);
        head.appendChild(stars);
        head.appendChild(date);

        // Đánh giá của chính mình: có nút Xóa
        if (r.mine) {
            var del = document.createElement('button');
            del.type = 'button';
            del.className = 'rv-del';
            del.setAttribute('data-id', String(r.id));
            del.textContent = 'Xóa';
            head.appendChild(del);
        }
        item.appendChild(head);

        if (r.comment) {
            var text = document.createElement('p');
            text.className = 'rv-text';
            text.textContent = r.comment;
            item.appendChild(text);
        }

        if (r.reply) {
            var reply = document.createElement('div');
            reply.className = 'rv-reply';
            var who = document.createElement('b');
            who.textContent = 'Phản hồi từ PolySneaker';
            var body = document.createElement('p');
            body.textContent = r.reply;
            reply.appendChild(who);
            reply.appendChild(body);
            if (r.replyAt) {
                var when = document.createElement('small');
                when.textContent = r.replyAt;
                reply.appendChild(when);
            }
            item.appendChild(reply);
        }
        return item;
    }

    function showEmpty() {
        var p = document.createElement('p');
        p.className = 'rv-empty';
        p.textContent = state.star
            ? 'Chưa có đánh giá ' + state.star + ' sao nào.'
            : 'Chưa có đánh giá nào. Hãy là người đầu tiên đánh giá sản phẩm này!';
        el.list.appendChild(p);
    }

    /* ---------- Tải đánh giá ----------
       reset    = true: xóa danh sách, tải lại từ trang đầu
       withForm = true: nạp lại form theo trạng thái đăng nhập (và xóa trắng form) */
    function load(reset, withForm) {
        if (reset) state.page = 0;
        var url = API + '?productId=' + encodeURIComponent(productId)
            + '&star=' + state.star + '&page=' + state.page;
        el.more.disabled = true;

        return request(url).then(function (data) {
            if (!data || !data.ok) throw new Error('bad response');

            state.loggedIn = !!data.loggedIn;
            state.canReview = !!data.canReview;

            renderSummary(data.summary);
            renderNote();

            if (reset) el.list.textContent = '';
            var reviews = data.reviews || [];
            reviews.forEach(function (r) { el.list.appendChild(renderItem(r)); });
            if (reset && !reviews.length) showEmpty();

            el.more.hidden = !data.hasMore;
            el.more.disabled = false;
            if (withForm) setupForm();
        }).catch(function () {
            el.more.disabled = false;
            if (reset) {
                el.list.textContent = '';
                var p = document.createElement('p');
                p.className = 'rv-empty';
                p.textContent = 'Không tải được đánh giá. Vui lòng tải lại trang.';
                el.list.appendChild(p);
            }
            throw new Error('load failed');
        });
    }

    function setFilter(star) {
        state.star = star;
        load(true, false).catch(function () { });
    }

    /* ---------- Form ---------- */
    function showMsg(text, type) {
        el.msg.textContent = text || '';
        el.msg.className = 'rv-form-msg' + (type ? ' ' + type : '');
    }

    function highlight(n) {
        var stars = el.pick.querySelectorAll('.rv-pick-star');
        for (var i = 0; i < stars.length; i++) {
            var on = i < n;
            stars[i].classList.toggle('on', on);
            stars[i].setAttribute('aria-checked', (i + 1 === state.picked) ? 'true' : 'false');
        }
        el.pickText.textContent = LABELS[n] || LABELS[0];
    }

    function setPicked(n) {
        state.picked = n;
        highlight(n);
    }

    function updateCount() {
        el.count.textContent = el.comment.value.length + '/1000';
    }

    /* Form luôn là "viết đánh giá mới": gửi xong thì xóa trắng để viết tiếp được */
    function setupForm() {
        if (!state.loggedIn) root.setAttribute('data-guest', '1');
        else root.removeAttribute('data-guest');

        var blocked = state.loggedIn && !state.canReview;   // đăng nhập nhưng không phải tài khoản khách hàng
        el.form.hidden = blocked;
        el.notice.hidden = !blocked;

        setPicked(0);
        el.comment.value = '';
        el.formTitle.textContent = 'Viết đánh giá của bạn';
        el.submit.textContent = 'Gửi đánh giá';
        showMsg('', '');
        updateCount();
    }

    /* ---------- Popup "Bạn cần đăng nhập" ---------- */
    var modalOpen = false;

    function focusables() {
        return el.modal.querySelectorAll('a[href], button:not([disabled])');
    }

    function openModal() {
        if (modalOpen) return;
        modalOpen = true;
        el.modal.hidden = false;
        document.body.classList.add('rv-lock');
        var first = $('rvLoginLink');
        if (first) first.focus();
    }

    function closeModal() {
        if (!modalOpen) return;
        modalOpen = false;
        el.modal.hidden = true;
        document.body.classList.remove('rv-lock');
        if (el.heading) el.heading.focus({ preventScroll: true });
    }

    el.modal.addEventListener('click', function (e) {
        if (e.target === el.modal || e.target.closest('[data-rv-close]')) closeModal();
    });

    document.addEventListener('keydown', function (e) {
        if (!modalOpen) return;
        if (e.key === 'Escape') { closeModal(); return; }
        if (e.key !== 'Tab') return;
        var items = focusables();
        if (!items.length) return;
        var first = items[0];
        var last = items[items.length - 1];
        if (e.shiftKey && document.activeElement === first) { e.preventDefault(); last.focus(); }
        else if (!e.shiftKey && document.activeElement === last) { e.preventDefault(); first.focus(); }
    });

    /* Khách chưa đăng nhập: bấm sao / bấm vào ô bình luận / bấm gửi -> hiện popup */
    function guestBlock(e) {
        if (!root.hasAttribute('data-guest')) return;
        e.preventDefault();
        e.stopPropagation();
        if (e.target && e.target.blur) e.target.blur();
        openModal();
    }
    el.form.addEventListener('click', guestBlock, true);
    el.form.addEventListener('focusin', guestBlock, true);

    /* ---------- Chọn sao ---------- */
    el.pick.addEventListener('click', function (e) {
        var btn = e.target.closest('.rv-pick-star');
        if (!btn) return;
        setPicked(parseInt(btn.getAttribute('data-v'), 10));
        showMsg('', '');
    });
    el.pick.addEventListener('mouseover', function (e) {
        var btn = e.target.closest('.rv-pick-star');
        if (btn) highlight(parseInt(btn.getAttribute('data-v'), 10));
    });
    el.pick.addEventListener('mouseleave', function () { highlight(state.picked); });

    el.comment.addEventListener('input', updateCount);

    /* ---------- Gửi / xóa đánh giá ----------
       resetForm = true: sau khi xong thì nạp lại form (xóa trắng) */
    function afterAction(data, okText, resetForm) {
        if (data && data.login) {
            state.loggedIn = false;
            root.setAttribute('data-guest', '1');
            openModal();
            return;
        }
        if (data && data.ok) {
            toast(data.message || okText, false);
            load(true, resetForm).catch(function () { });
            return;
        }
        var text = (data && data.message) || 'Có lỗi xảy ra, vui lòng thử lại.';
        showMsg(text, 'err');
        toast(text, true);
    }

    function setBusy(on) {
        state.busy = on;
        el.submit.disabled = on;
        var dels = el.list.querySelectorAll('.rv-del');
        for (var i = 0; i < dels.length; i++) dels[i].disabled = on;
    }

    el.form.addEventListener('submit', function (e) {
        e.preventDefault();
        if (root.hasAttribute('data-guest')) { openModal(); return; }
        if (state.busy) return;
        if (!state.picked) {
            showMsg('Vui lòng chọn số sao trước khi gửi.', 'err');
            return;
        }
        setBusy(true);
        showMsg('Đang gửi...', '');

        var body = new URLSearchParams();
        body.append('productId', productId);
        body.append('rating', String(state.picked));
        body.append('comment', el.comment.value);

        request(API + '/save', { method: 'POST', body: body.toString() })
            .then(function (data) { afterAction(data, 'Cảm ơn bạn đã đánh giá!', true); })
            .catch(function () { showMsg('Không gửi được đánh giá, vui lòng thử lại.', 'err'); })
            .then(function () { setBusy(false); });
    });

    /* Nút Xóa trên từng đánh giá của mình (dùng event delegation vì danh sách vẽ lại liên tục) */
    el.list.addEventListener('click', function (e) {
        var btn = e.target.closest('.rv-del');
        if (!btn || state.busy) return;
        if (!window.confirm('Bạn muốn xóa đánh giá này?')) return;
        setBusy(true);

        var body = new URLSearchParams();
        body.append('reviewId', btn.getAttribute('data-id'));

        request(API + '/delete', { method: 'POST', body: body.toString() })
            .then(function (data) { afterAction(data, 'Đã xóa đánh giá của bạn.', false); })
            .catch(function () { toast('Không xóa được đánh giá, vui lòng thử lại.', true); })
            .then(function () { setBusy(false); });
    });

    /* ---------- Lọc theo sao + xem thêm ---------- */
    el.dist.addEventListener('click', function (e) {
        var row = e.target.closest('.rv-dist-row');
        if (!row) return;
        var star = parseInt(row.getAttribute('data-star'), 10);
        setFilter(state.star === star ? 0 : star);
    });

    el.more.addEventListener('click', function () {
        state.page++;
        load(false, false).catch(function () { state.page--; });
    });

    /* ---------- Hiệu ứng xuất hiện nhẹ khi cuộn tới ---------- */
    if ('IntersectionObserver' in window) {
        root.classList.add('rv-anim');
        var io = new IntersectionObserver(function (entries) {
            entries.forEach(function (en) {
                if (en.isIntersecting) { root.classList.add('in'); io.disconnect(); }
            });
        }, { threshold: 0.08 });
        io.observe(root);
    }

    /* ---------- Khởi động ---------- */
    load(true, true).then(function () {
        // Đăng nhập xong được đưa về /products/{id}#pdReviews -> cuộn tới phần đánh giá
        if (location.hash === '#pdReviews') root.scrollIntoView();
    }).catch(function () { });
})();