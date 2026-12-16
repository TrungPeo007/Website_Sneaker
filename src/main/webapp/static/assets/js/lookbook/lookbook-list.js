/* =========================================================
   LOOKBOOK - TRANG DANH SÁCH
   Đặt tại: /static/assets/js/lookbook-list.js
   ========================================================= */
(function () {
    'use strict';

    var root = document.getElementById('lkRoot');
    if (!root) return;

    var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    /* 1. Thanh tiến độ cuộn */
    var bar = document.getElementById('lkProgress');

    function updateBar() {
        var h = document.documentElement.scrollHeight - window.innerHeight;
        var p = h > 0 ? Math.min(1, Math.max(0, window.scrollY / h)) : 0;
        if (bar) bar.style.transform = 'scaleX(' + p + ')';
    }

    /* 2. Parallax nhẹ cho ảnh */
    var imgs = root.querySelectorAll('.lk-clip img');

    function updateParallax() {
        var vh = window.innerHeight;
        imgs.forEach(function (img) {
            var r = img.parentNode.getBoundingClientRect();
            if (r.bottom < 0 || r.top > vh) return;
            var k = ((r.top + r.height / 2) - vh / 2) / vh;      // -0.5 … 0.5
            img.style.setProperty('--py', (-k * 34).toFixed(1) + 'px');
        });
    }

    var ticking = false;

    function onScroll() {
        if (ticking) return;
        ticking = true;
        requestAnimationFrame(function () {
            updateBar();
            if (!reduce) updateParallax();
            ticking = false;
        });
    }

    window.addEventListener('scroll', onScroll, { passive: true });
    window.addEventListener('resize', onScroll);
    onScroll();

    if (reduce) return;

    /* 3. Ảnh và số trôi nhẹ theo con trỏ (chỉ thiết bị có chuột) */
    if (window.matchMedia && window.matchMedia('(hover: hover) and (pointer: fine)').matches) {
        root.querySelectorAll('.lk-row').forEach(function (row) {
            var raf = 0;

            row.addEventListener('pointermove', function (e) {
                if (raf) return;
                raf = requestAnimationFrame(function () {
                    raf = 0;
                    var r = row.getBoundingClientRect();
                    var mx = ((e.clientX - r.left) / r.width - 0.5) * 2;     // -1 … 1
                    var my = ((e.clientY - r.top) / r.height - 0.5) * 2;
                    row.style.setProperty('--mx', mx.toFixed(3));
                    row.style.setProperty('--my', my.toFixed(3));
                });
            });

            row.addEventListener('pointerleave', function () {
                row.style.setProperty('--mx', 0);
                row.style.setProperty('--my', 0);
            });
        });
    }

    /* 4. Hiệu ứng xuất hiện khi cuộn tới.
          Quan sát CẢ HÀNG (không quan sát ảnh) vì ảnh đang bị clip-path che nên trình duyệt coi là "không nhìn thấy". */
    if (!('IntersectionObserver' in window)) return;

    var items = root.querySelectorAll('.lk-row');
    if (!items.length) return;

    root.classList.add('is-js');

    var io = new IntersectionObserver(function (entries) {
        entries.forEach(function (e) {
            if (!e.isIntersecting) return;
            var t = e.target;
            t.classList.add('is-in');
            t.querySelectorAll('[data-reveal]').forEach(function (el) { el.classList.add('is-in'); });
            io.unobserve(t);
        });
    }, { threshold: 0.12, rootMargin: '0px 0px -40px 0px' });

    items.forEach(function (el) { io.observe(el); });

    // Phòng hờ: sau 3 giây mà chưa hàng nào hiện thì hiện hết, tránh trang bị trống
    setTimeout(function () {
        if (root.querySelector('.lk-media.is-in')) return;
        root.querySelectorAll('[data-reveal]').forEach(function (el) { el.classList.add('is-in'); });
    }, 3000);
})();