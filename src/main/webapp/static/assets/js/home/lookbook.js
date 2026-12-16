// LookBook: Prev / Next lật trang ảnh, mô tả bên phải đi theo
(function () {
    var root = document.querySelector('[data-lbf]');
    if (!root) return;

    var pages = [].slice.call(root.querySelectorAll('.lbf-page'));
    var panels = [].slice.call(root.querySelectorAll('.lbf-panel'));
    var segs = [].slice.call(root.querySelectorAll('.lbf-seg'));
    var now = root.querySelector('.lbf-now');
    var n = pages.length;
    if (n < 2 || panels.length !== n) return;

    var FLIP = 1200;                 // khớp --lbf-flip trong CSS (ms)
    var cur = 0, walking = null, settleTimer = null, zTop = 200;

    function pad(v) { return (v < 10 ? '0' : '') + v; }

    // Sắp xếp lại class + thứ tự chồng; trang đang chuyển động được nâng lên trên cùng cho tới khi lật xong
    function layout(moving) {
        pages.forEach(function (p, k) {
            p.classList.toggle('is-flipped', k < cur);
            p.classList.toggle('is-active', k === cur);
            p.classList.toggle('is-next', k > cur);
            if (k === cur) p.removeAttribute('tabindex'); else p.tabIndex = -1;
            if (moving && moving.indexOf(k) > -1) p.style.zIndex = ++zTop;
        });

        panels.forEach(function (p, k) {
            p.classList.toggle('is-before', k < cur);
            p.classList.toggle('is-active', k === cur);
            p.classList.toggle('is-after', k > cur);
            var a = p.querySelector('.lbf-go');
            if (a) { if (k === cur) a.removeAttribute('tabindex'); else a.tabIndex = -1; }
        });

        segs.forEach(function (s, k) {
            s.classList.toggle('is-on', k === cur);
            s.classList.toggle('is-done', k < cur);
        });

        if (now) now.textContent = pad(cur + 1);
    }

    function settle() {
        clearTimeout(settleTimer);
        settleTimer = setTimeout(function () {
            zTop = 200;
            pages.forEach(function (p, k) {
                p.style.zIndex = k < cur ? 10 + k : (k === cur ? 100 : 50 - k);
            });
        }, FLIP + 80);
    }
    // Bóng ma: nhân bản trang đang lật, các bản sao lật trễ hơn và mờ dần
    var reduceMotion = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    function ghostTrail(src, flipping) {
        if (reduceMotion) return;
        var from = flipping ? 'is-active' : 'is-flipped';
        var to = flipping ? 'is-flipped' : 'is-active';

        [1, 2].forEach(function (i) {
            var g = src.cloneNode(true);
            g.className = 'lbf-page lbf-echo ' + from;
            g.removeAttribute('href');
            g.setAttribute('aria-hidden', 'true');
            g.tabIndex = -1;
            g.style.zIndex = 150 + i;
            g.style.setProperty('--ed', (i * 0.09) + 's');
            src.parentNode.appendChild(g);

            void g.offsetWidth;                       // ép trình duyệt vẽ trạng thái đầu rồi mới chạy
            g.classList.remove(from);
            g.classList.add(to, 'is-go');

            setTimeout(function () { if (g.parentNode) g.parentNode.removeChild(g); }, FLIP + 600);
        });
    }
    // Đi 1 bước: dir = +1 lật tới, -1 lật lại
    function step(dir) {
        var to = cur + dir;
        if (to < 0 || to > n - 1) return false;
        // trang chuyển động: khi lật tới là trang hiện tại, khi lật lại là trang sắp quay về
        var moving = dir > 0 ? [cur] : [to];
        cur = to;
        layout(moving);
        settle();
        return true;
    }

    // Đi liên tiếp tới trang đích (dùng cho dải gạch và vòng về đầu/cuối)
    function walk(target, gap) {
        clearInterval(walking);
        if (target === cur) return;
        var dir = target > cur ? 1 : -1;
        step(dir);
        if (cur === target) return;
        walking = setInterval(function () {
            step(dir);
            if (cur === target) clearInterval(walking);
        }, gap);
    }

    function next() { if (cur < n - 1) { clearInterval(walking); step(1); } else walk(0, 150); }
    function prev() { if (cur > 0) { clearInterval(walking); step(-1); } else walk(n - 1, 150); }

    root.querySelector('.lbf-next').addEventListener('click', next);
    root.querySelector('.lbf-prev').addEventListener('click', prev);
    segs.forEach(function (s, k) {
        s.addEventListener('click', function () { walk(k, 260); });
    });

    // Phím mũi tên khi đang focus trong khối LookBook
    root.addEventListener('keydown', function (e) {
        if (e.key === 'ArrowRight') { next(); }
        else if (e.key === 'ArrowLeft') { prev(); }
    });

    // Vuốt trên điện thoại
    var stage = root.querySelector('.lbf-stage');
    var sx = null;
    stage.addEventListener('touchstart', function (e) { sx = e.touches[0].clientX; }, { passive: true });
    stage.addEventListener('touchend', function (e) {
        if (sx === null) return;
        var dx = e.changedTouches[0].clientX - sx;
        sx = null;
        if (Math.abs(dx) < 40) return;
        if (dx < 0) next(); else prev();
    });

    layout();
    settle();
})();