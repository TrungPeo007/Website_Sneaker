/* Slideshow sản phẩm ở trang chủ. Một trang có thể có nhiều slideshow (mỗi cái là một .ns).
   - Số thẻ hiện cùng lúc: >1100px = 4, >800px = 3, >520px = 2, nhỏ hơn = 1.
   - Sản phẩm NHIỀU HƠN số thẻ hiện: tự chạy vòng tròn mỗi 3,5 giây, có nút ‹ › và vuốt trên điện thoại.
   - Sản phẩm ÍT hơn hoặc bằng số thẻ hiện: hiển thị cố định, ẩn nút, không chạy.
     (Muốn ép chạy cả khi ít sản phẩm: thêm data-fill="1" vào thẻ .ns, thẻ sẽ được lặp lại cho đủ khung.)
   - Rê chuột / chạm / đang focus thì dừng. */
(function () {
    var GAP = 22, DELAY = 3500, ANIM = 600;
    var reduce = window.matchMedia && window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    function perView(w) { return w > 1100 ? 4 : w > 800 ? 3 : w > 520 ? 2 : 1; }

    function initSlider(root) {
        var viewport = root.querySelector('.ns-viewport');
        var track = root.querySelector('.ns-track');
        var btnPrev = root.querySelector('.ns-btn.prev');
        var btnNext = root.querySelector('.ns-btn.next');
        if (!viewport || !track) return;

        var originals = Array.prototype.slice.call(track.children);
        var n = originals.length;
        if (!n) return;

        var fill = root.getAttribute('data-fill') === '1';
        var v = 1, m = n, idx = 0, step = 0, loop = false, busy = false, timer = null, lastW = 0;

        function innerWidth() {
            var cs = getComputedStyle(viewport);
            return viewport.clientWidth - parseFloat(cs.paddingLeft) - parseFloat(cs.paddingRight);
        }

        function makeClone(node) {
            var c = node.cloneNode(true);
            c.setAttribute('data-clone', '1');
            c.setAttribute('aria-hidden', 'true');
            Array.prototype.forEach.call(c.querySelectorAll('a, button'), function (el) { el.tabIndex = -1; });
            return c;
        }

        function setX(i, animate) {
            track.style.transition = animate ? 'transform ' + ANIM + 'ms cubic-bezier(.45,.05,.2,1)' : 'none';
            track.style.transform = 'translateX(' + (-i * step) + 'px)';
        }

        // Dựng lại đường ray: thẻ gốc (+ thẻ lặp nếu ép chạy) + v thẻ đuôi để nối vòng liền mạch
        function build() {
            Array.prototype.slice.call(track.querySelectorAll('[data-clone]')).forEach(function (el) { el.remove(); });

            var w = innerWidth();
            v = perView(viewport.clientWidth);
            var cardW = (w - GAP * (v - 1)) / v;
            track.style.setProperty('--ns-w', cardW + 'px');
            step = cardW + GAP;

            loop = n > v || fill;
            if (btnPrev) btnPrev.hidden = !loop;
            if (btnNext) btnNext.hidden = !loop;
            idx = 0;
            busy = false;

            if (!loop) { setX(0, false); return; }

            var reps = n > v ? 1 : Math.ceil((v + 1) / n);
            m = n * reps;

            var list = originals.slice();
            for (var r = 1; r < reps; r++) {
                originals.forEach(function (o) {
                    var c = makeClone(o);
                    track.appendChild(c);
                    list.push(c);
                });
            }
            for (var k = 0; k < v; k++) track.appendChild(makeClone(list[k]));

            setX(0, false);
        }

        function go(dir) {
            if (!loop || busy) return;
            busy = true;
            if (dir > 0) {
                idx++;
                setX(idx, true);
            } else {
                if (idx === 0) {            // đang ở đầu: nhảy ngầm sang cuối rồi mới lùi
                    idx = m;
                    setX(idx, false);
                    void track.offsetWidth; // ép trình duyệt áp vị trí mới trước khi chạy hiệu ứng
                }
                idx--;
                setX(idx, true);
            }
            setTimeout(function () {
                if (idx >= m) { idx = 0; setX(0, false); }   // tới đoạn nối thì quay về đầu, không giật
                busy = false;
            }, ANIM + 50);
        }

        function stop() { if (timer) { clearInterval(timer); timer = null; } }
        function start() {
            stop();
            if (reduce || !loop || document.hidden) return;
            timer = setInterval(function () { go(1); }, DELAY);
        }

        if (btnPrev) btnPrev.addEventListener('click', function () { go(-1); start(); });
        if (btnNext) btnNext.addEventListener('click', function () { go(1); start(); });

        root.addEventListener('mouseenter', stop);
        root.addEventListener('mouseleave', start);
        root.addEventListener('focusin', stop);
        root.addEventListener('focusout', start);
        document.addEventListener('visibilitychange', function () { if (document.hidden) stop(); else start(); });

        // Vuốt trái / phải trên điện thoại
        var touchX = null;
        root.addEventListener('touchstart', function (e) { stop(); touchX = e.touches[0].clientX; }, { passive: true });
        root.addEventListener('touchend', function (e) {
            if (touchX !== null) {
                var dx = e.changedTouches[0].clientX - touchX;
                if (Math.abs(dx) > 40) go(dx < 0 ? 1 : -1);
            }
            touchX = null;
            setTimeout(start, 4000);
        }, { passive: true });

        // Thẻ lặp (clone) không có sự kiện sẵn: xử lý bấm thẻ / bấm tim ở đây
        track.addEventListener('click', function (e) {
            var card = e.target.closest('.p-card[data-clone]');
            if (!card) return;
            var heart = e.target.closest('.heart');
            if (heart) { e.preventDefault(); heart.classList.toggle('on'); return; }
            if (e.target.closest('button, a')) return;
            var href = card.getAttribute('data-href');
            if (href) window.location.href = href;
        });

        var resizeTimer = null;
        window.addEventListener('resize', function () {
            clearTimeout(resizeTimer);
            resizeTimer = setTimeout(function () {
                var w = viewport.clientWidth;
                if (w === lastW) return;
                lastW = w;
                build();
                start();
            }, 200);
        });

        lastW = viewport.clientWidth;
        build();
        start();
    }

    // Dựng sau khi trang tải xong (để các script khác gắn sự kiện cho thẻ gốc trước)
    function initAll() {
        Array.prototype.forEach.call(document.querySelectorAll('.ns'), initSlider);
    }
    if (document.readyState === 'complete') initAll();
    else window.addEventListener('load', initAll);
})();
