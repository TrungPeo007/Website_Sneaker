/* =========================================================
   LOOKBOOK - TRANG CHI TIẾT
   Đặt tại: /static/assets/js/lookbook-detail.js
   ========================================================= */
(function () {
    'use strict';

    var root = document.getElementById('lbdRoot');
    var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    /* 1. Hiệu ứng xuất hiện khi cuộn tới */
    if (root && !reduce && 'IntersectionObserver' in window) {
        var items = root.querySelectorAll('[data-reveal]');
        if (items.length) {
            root.classList.add('is-js');
            var io = new IntersectionObserver(function (entries) {
                entries.forEach(function (e) {
                    if (e.isIntersecting) {
                        e.target.classList.add('is-in');
                        io.unobserve(e.target);
                    }
                });
            }, { threshold: 0.12, rootMargin: '0px 0px -30px 0px' });
            items.forEach(function (el) { io.observe(el); });
        }
    }

    /* 2. Thanh tab dính: tô sáng tab theo phần đang xem */
    var tabs = Array.prototype.slice.call(document.querySelectorAll('.lbd-tab'));
    if (tabs.length && 'IntersectionObserver' in window) {
        var map = {};
        tabs.forEach(function (t) {
            var id = (t.getAttribute('href') || '').replace('#', '');
            var sec = id && document.getElementById(id);
            if (sec) map[id] = { tab: t, sec: sec };
        });

        var setActive = function (id) {
            tabs.forEach(function (t) { t.classList.toggle('is-active', map[id] && map[id].tab === t); });
        };

        var visible = {};
        var spy = new IntersectionObserver(function (entries) {
            entries.forEach(function (e) { visible[e.target.id] = e.isIntersecting ? e.intersectionRatio : 0; });
            var best = null, bestRatio = 0;
            Object.keys(visible).forEach(function (id) {
                if (visible[id] > bestRatio) { best = id; bestRatio = visible[id]; }
            });
            if (best) setActive(best);
        }, { rootMargin: '-25% 0px -45% 0px', threshold: [0, 0.1, 0.3, 0.6, 1] });

        Object.keys(map).forEach(function (id) { spy.observe(map[id].sec); });

        var first = Object.keys(map)[0];
        if (first) setActive(first);
    }

    /* 3. Xem ảnh lớn */
    var pics = Array.prototype.slice.call(document.querySelectorAll('.lbd-pic'));
    var box = document.getElementById('lbdBox');
    if (!pics.length || !box) return;

    var img = document.getElementById('lbdImg');
    var cap = document.getElementById('lbdCap');
    var cur = document.getElementById('lbdCur');
    var tot = document.getElementById('lbdTot');
    var prev = document.getElementById('lbdPrev');
    var next = document.getElementById('lbdNext');
    var closeBtn = document.getElementById('lbdClose');
    var idx = 0;
    var lastFocus = null;

    if (tot) tot.textContent = pics.length;

    function preload(i) {
        var n = (i + pics.length) % pics.length;
        var im = new Image();
        im.src = pics[n].getAttribute('data-src');
    }

    function show(i) {
        idx = (i + pics.length) % pics.length;
        img.src = pics[idx].getAttribute('data-src');
        img.alt = pics[idx].getAttribute('data-cap') || '';
        cap.textContent = pics[idx].getAttribute('data-cap') || '';
        if (cur) cur.textContent = idx + 1;
        preload(idx + 1);
        preload(idx - 1);
    }

    function open(i) {
        lastFocus = document.activeElement;
        show(i);
        box.classList.add('open');
        document.body.style.overflow = 'hidden';
        closeBtn.focus();
    }

    function close() {
        box.classList.remove('open');
        document.body.style.overflow = '';
        if (lastFocus && lastFocus.focus) lastFocus.focus();
    }

    pics.forEach(function (p, i) { p.addEventListener('click', function () { open(i); }); });
    closeBtn.addEventListener('click', close);
    prev.addEventListener('click', function () { show(idx - 1); });
    next.addEventListener('click', function () { show(idx + 1); });
    box.addEventListener('click', function (e) { if (e.target === box) close(); });

    if (pics.length < 2) {
        prev.style.display = 'none';
        next.style.display = 'none';
    }

    document.addEventListener('keydown', function (e) {
        if (!box.classList.contains('open')) return;
        if (e.key === 'Escape') close();
        else if (e.key === 'ArrowLeft') show(idx - 1);
        else if (e.key === 'ArrowRight') show(idx + 1);
        else if (e.key === 'Tab') {
            // giữ focus trong hộp xem ảnh
            var f = [closeBtn, prev, next].filter(function (b) { return b.style.display !== 'none'; });
            var i = f.indexOf(document.activeElement);
            e.preventDefault();
            f[(i + (e.shiftKey ? -1 : 1) + f.length) % f.length].focus();
        }
    });

    /* vuốt trái/phải trên điện thoại */
    var sx = 0, sy = 0;
    box.addEventListener('touchstart', function (e) {
        sx = e.changedTouches[0].clientX;
        sy = e.changedTouches[0].clientY;
    }, { passive: true });

    box.addEventListener('touchend', function (e) {
        var dx = e.changedTouches[0].clientX - sx;
        var dy = e.changedTouches[0].clientY - sy;
        if (Math.abs(dx) > 50 && Math.abs(dx) > Math.abs(dy) * 1.5) show(idx + (dx < 0 ? 1 : -1));
    }, { passive: true });
})();