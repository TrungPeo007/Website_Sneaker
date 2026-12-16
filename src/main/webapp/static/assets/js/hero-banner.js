/*
    HERO SLIDESHOW POLYSNEAKER - JS
    File: src/main/webapp/static/assets/js/hero-banner.js
    Dùng cho: /WEB-INF/views/layouts/hero-banner.jsp (nạp ở cuối file JSP, sau thẻ <section id="hbn">)
    Chỉnh tốc độ: DURATION, SWAP_AT, UNLOCK_AT ngay bên dưới.
*/
(function () {
    var root = document.getElementById('hbn');
    if (!root) return;

    var slides = [].slice.call(root.querySelectorAll('.hbn-slide'));
    var tabs   = [].slice.call(root.querySelectorAll('.hbn-tab'));
    var wipes  = [].slice.call(root.querySelectorAll('.hbn-wipe'));
    var numCol = root.querySelector('.hbn-num-col');
    var N = slides.length;

    // Màu, ảnh nền, góc nghiêng được JSP đặt trong data-*; gán thành biến CSS ở đây
    slides.forEach(function (s) {
        var d = s.dataset;
        if (d.c1)   s.style.setProperty('--c1', d.c1);
        if (d.c2)   s.style.setProperty('--c2', d.c2);
        if (d.acc)  s.style.setProperty('--acc', d.acc);
        if (d.glow) s.style.setProperty('--glow', d.glow);
        if (d.bg)   s.style.setProperty('--bg', 'url("' + d.bg + '")');
    });
    [].slice.call(root.querySelectorAll('.hbn-shoe')).forEach(function (m) {
        m.style.setProperty('--rot', (parseInt(m.dataset.rot, 10) || 0) + 'deg');
        m.style.setProperty('--sx', m.dataset.flip === 'true' ? -1 : 1);
    });
    tabs.forEach(function (t) {
        if (t.dataset.acc) t.style.setProperty('--tabc', t.dataset.acc);
    });

    // ====== CHỈNH Ở ĐÂY ======
    var DURATION  = 6500;   // thời gian mỗi slide (mili giây)
    var SWAP_AT   = 650;    // lúc đổi slide: khi tấm màn đã che kín màn hình
    var UNLOCK_AT = 1250;   // sau thời gian này mới cho chuyển slide tiếp
    // =========================

    var reduce = window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches;
    var fine   = window.matchMedia && matchMedia('(hover: hover) and (pointer: fine)').matches;

    var cur = -1, busy = false, elapsed = 0, last = 0;
    var hovering = false, inView = true, focused = false;
    var tx = 0, ty = 0, mx = 0, my = 0, px = 0, py = 0;

    // Video tự chạy (muted + loop). Chỉ phát video của slide đang hiện, khi hero đang nằm trong màn hình.
    // Người dùng bật "giảm chuyển động" thì không tự phát (hiện khung hình đầu tiên).
    function syncVideo(active) {
        slides.forEach(function (s, k) {
            [].slice.call(s.querySelectorAll('video')).forEach(function (v) {
                v.muted = true;
                if (k === active && inView && !reduce && !document.hidden) {
                    var p = v.play();
                    if (p && p.catch) p.catch(function () { /* trình duyệt chặn thì bỏ qua */ });
                } else {
                    v.pause();
                    if (k !== active) { try { v.currentTime = 0; } catch (e) {} }
                }
            });
        });
    }

    // Chỉ có 1 slide: bật luôn, không cần tự chạy hay chuyển
    if (N < 2) {
        cur = 0;
        requestAnimationFrame(function () {
            requestAnimationFrame(function () {
                if (slides[0]) slides[0].classList.add('on');
                syncVideo(0);
            });
        });
        return;
    }

    function mod(i) { return (i + N) % N; }

    function activate(i) {
        slides.forEach(function (s, k) {
            var on = (k === i);
            s.classList.toggle('on', on);
            s.setAttribute('aria-hidden', on ? 'false' : 'true');
        });
        tabs.forEach(function (t, k) {
            t.classList.toggle('on', k === i);
            t.setAttribute('aria-selected', k === i ? 'true' : 'false');
            t.style.setProperty('--p', 0);
        });
        numCol.style.transform = 'translateY(' + (-i) + 'em)';
        root.style.setProperty('--wipe-a', slides[i].getAttribute('data-acc') || '#F7941D');
        cur = i;
        elapsed = 0;
        syncVideo(i);
    }

    function go(i, dir) {
        i = mod(i);
        if (busy || i === cur) return;
        dir = dir || (i > cur ? 1 : -1);
        elapsed = 0;

        if (reduce) { activate(i); return; }

        busy = true;
        root.classList.toggle('rev', dir < 0);
        root.style.setProperty('--wipe-a', slides[i].getAttribute('data-acc') || '#F7941D');

        wipes.forEach(function (w) {
            w.classList.remove('run');
            void w.offsetWidth;          // khởi động lại animation
            w.classList.add('run');
        });

        setTimeout(function () { activate(i); }, SWAP_AT);
        setTimeout(function () { busy = false; }, UNLOCK_AT);
    }

    function next() { go(cur + 1, 1); }
    function prev() { go(cur - 1, -1); }

    // ---------- Nút ----------
    root.querySelector('.hbn-next').addEventListener('click', next);
    root.querySelector('.hbn-prev').addEventListener('click', prev);
    tabs.forEach(function (t, k) {
        t.addEventListener('click', function () { go(k); });
    });

    // ---------- Bàn phím ----------
    root.addEventListener('keydown', function (e) {
        if (e.key === 'ArrowRight') { next(); }
        else if (e.key === 'ArrowLeft') { prev(); }
    });

    // ---------- Dừng khi rê chuột / focus / ra khỏi màn hình ----------
    root.addEventListener('mouseenter', function () { if (fine) hovering = true; });
    root.addEventListener('mouseleave', function () { hovering = false; tx = 0; ty = 0; });
    root.addEventListener('focusin',  function () { focused = true; });
    root.addEventListener('focusout', function () { focused = false; });

    if ('IntersectionObserver' in window) {
        new IntersectionObserver(function (entries) {
            inView = entries[0].isIntersecting;
            if (cur >= 0) syncVideo(cur);
        }, { threshold: .25 }).observe(root);
    }

    // ---------- Nghiêng theo chuột (parallax) ----------
    if (fine && !reduce) {
        root.addEventListener('mousemove', function (e) {
            var r = root.getBoundingClientRect();
            tx = ((e.clientX - r.left) / r.width) * 2 - 1;
            ty = ((e.clientY - r.top) / r.height) * 2 - 1;
        });
    }

    // ---------- Vuốt trên điện thoại ----------
    var sx = null, sy = null;
    root.addEventListener('pointerdown', function (e) {
        if (e.pointerType === 'mouse') return;
        sx = e.clientX; sy = e.clientY;
    });
    root.addEventListener('pointerup', function (e) {
        if (sx === null) return;
        var dx = e.clientX - sx, dy = e.clientY - sy;
        sx = null;
        if (Math.abs(dx) > 50 && Math.abs(dx) > Math.abs(dy) * 1.3) {
            if (dx < 0) next(); else prev();
        }
    });
    root.addEventListener('pointercancel', function () { sx = null; });

    // ---------- Vòng lặp: tiến trình + parallax ----------
    function tick(t) {
        var dt = last ? Math.min(t - last, 80) : 0;
        last = t;

        if (cur >= 0) {
            if (!hovering && !focused && inView && !document.hidden && !busy) {
                elapsed += dt;
                if (elapsed >= DURATION) next();
            }
            tabs[cur].style.setProperty('--p', Math.min(elapsed / DURATION, 1).toFixed(4));
        }

        mx += (tx - mx) * .07;
        my += (ty - my) * .07;
        if (Math.abs(mx - px) > .0005 || Math.abs(my - py) > .0005) {
            root.style.setProperty('--mx', mx.toFixed(4));
            root.style.setProperty('--my', my.toFixed(4));
            px = mx; py = my;
        }

        requestAnimationFrame(tick);
    }

    // Vào trang: chờ 2 khung hình rồi mới bật slide 1 để hiệu ứng vào chạy đủ
    requestAnimationFrame(function () {
        requestAnimationFrame(function () { activate(0); });
    });
    requestAnimationFrame(tick);
})();