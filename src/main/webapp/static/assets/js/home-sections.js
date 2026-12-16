/*
    HAI MỤC TRANG CHỦ (Cách Bảo Quản Giày + Không Gian Sáng Tạo) - JS
    File: src/main/webapp/static/assets/js/home-sections.js
    Dùng cho: /WEB-INF/views/home/story-sections.jsp (nạp ở cuối file JSP)
    Làm 3 việc nhẹ:
      1. Bước đang ở giữa màn hình thì sáng lên (class "on").
      2. Ảnh trôi xuống dần trong khung theo vị trí cuộn (biến --p của .hs-media).
      3. Lần đầu mục hiện vào màn hình thì khung ảnh được kéo lên (class "seen").
*/
(function () {
    var secs = [].slice.call(document.querySelectorAll('.hs-sec'));
    if (!secs.length) return;

    var reduce = window.matchMedia && matchMedia('(prefers-reduced-motion: reduce)').matches;
    var hasIO = 'IntersectionObserver' in window;

    // ---------- 1 + 3: bước đang đọc, hiện khung ảnh ----------
    secs.forEach(function (sec) {
        var steps = [].slice.call(sec.querySelectorAll('.hs-step'));
        var media = sec.querySelector('.hs-media');

        sec.classList.add('is-ready');
        if (steps[0]) steps[0].classList.add('on');

        if (!hasIO) {                       // trình duyệt cũ: hiện hết, khỏi hiệu ứng
            sec.classList.add('seen');
            steps.forEach(function (s) { s.classList.add('on'); });
            return;
        }

        // Một dải hẹp ở giữa màn hình: bước nào chạm vào dải này là bước đang đọc
        var stepIO = new IntersectionObserver(function (entries) {
            entries.forEach(function (e) {
                if (!e.isIntersecting) return;
                steps.forEach(function (s) { s.classList.remove('on'); });
                e.target.classList.add('on');
            });
        }, { rootMargin: '-42% 0px -42% 0px', threshold: 0 });
        steps.forEach(function (s) { stepIO.observe(s); });

        if (media) {
            var seenIO = new IntersectionObserver(function (entries) {
                if (entries[0].isIntersecting) {
                    sec.classList.add('seen');
                    seenIO.disconnect();
                }
            }, { threshold: .12 });
            seenIO.observe(media);
        }
    });

    // ---------- 2: ảnh trôi xuống dần theo lúc cuộn ----------
    if (reduce) return;

    var items = secs.map(function (sec) {
        return { sec: sec, media: sec.querySelector('.hs-media') };
    }).filter(function (i) { return i.media; });

    var ticking = false;

    function update() {
        ticking = false;
        var vh = window.innerHeight;
        items.forEach(function (it) {
            var r = it.sec.getBoundingClientRect();
            if (r.bottom < -120 || r.top > vh + 120) return;       // ngoài màn hình thì bỏ qua
            // 0 khi mục vừa lộ ở mép dưới màn hình, 1 khi mục vừa trôi khỏi mép trên
            var p = (vh - r.top) / (vh + r.height);
            p = Math.max(0, Math.min(1, p));
            it.media.style.setProperty('--p', p.toFixed(4));
        });
    }

    function onScroll() {
        if (!ticking) {
            ticking = true;
            requestAnimationFrame(update);
        }
    }

    window.addEventListener('scroll', onScroll, { passive: true });
    window.addEventListener('resize', onScroll);
    update();
})();