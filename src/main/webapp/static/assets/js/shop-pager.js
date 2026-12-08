/* shop-pager.js - Phân trang cho trang danh sách sản phẩm (mỗi trang tối đa 12 sản phẩm).
   Chạy SAU shop.js: chỉ chia trang những thẻ đang hiển thị (chưa bị bộ lọc ẩn).
   Thẻ ngoài trang hiện tại được thêm class "pg-off" (không đụng tới thuộc tính hidden của shop.js). */
(function () {
    var PAGE_SIZE = 12;

    var grid = document.getElementById('shopGrid');
    var nav = document.getElementById('shopPager');
    if (!grid || !nav) return;

    var page = 1;
    var lastSig = '';
    var queued = false;

    function visibleCards() {
        return Array.prototype.filter.call(grid.querySelectorAll('.p-card'), function (c) {
            return !c.hidden;
        });
    }

    // Danh sách số trang có dấu "…", ví dụ: 1 … 4 5 6 … 12
    function items(cur, total) {
        var out = [], last = 0;
        for (var i = 1; i <= total; i++) {
            if (i === 1 || i === total || Math.abs(i - cur) <= 1) {
                if (i - last > 1) out.push('…');
                out.push(i);
                last = i;
            }
        }
        return out;
    }

    function btn(label, go, opts) {
        var b = document.createElement('button');
        b.type = 'button';
        b.className = 'pg-btn' + (opts && opts.cls ? ' ' + opts.cls : '');
        b.textContent = label;
        b.setAttribute('data-go', go);
        if (opts && opts.label) b.setAttribute('aria-label', opts.label);
        if (opts && opts.disabled) b.disabled = true;
        if (opts && opts.current) b.setAttribute('aria-current', 'page');
        return b;
    }

    function render() {
        var list = visibleCards();

        // Bộ lọc hoặc sắp xếp vừa đổi (danh sách hiển thị khác trước) -> về trang 1
        var sig = list.map(function (c) { return c.getAttribute('data-id'); }).join(',');
        if (sig !== lastSig) { page = 1; lastSig = sig; }

        var pages = Math.max(1, Math.ceil(list.length / PAGE_SIZE));
        if (page > pages) page = pages;

        var from = (page - 1) * PAGE_SIZE;
        var to = from + PAGE_SIZE;
        list.forEach(function (c, i) {
            c.classList.toggle('pg-off', i < from || i >= to);
        });

        // Dựng thanh số trang
        nav.innerHTML = '';
        nav.hidden = pages <= 1;
        if (pages <= 1) return;

        nav.appendChild(btn('‹', 'prev', { cls: 'pg-nav', label: 'Trang trước', disabled: page === 1 }));
        items(page, pages).forEach(function (it) {
            if (it === '…') {
                var s = document.createElement('span');
                s.className = 'pg-gap';
                s.textContent = '…';
                nav.appendChild(s);
            } else {
                nav.appendChild(btn(it, it, { cls: it === page ? 'on' : '', current: it === page, label: 'Trang ' + it }));
            }
        });
        nav.appendChild(btn('›', 'next', { cls: 'pg-nav', label: 'Trang sau', disabled: page === pages }));
    }

    function schedule() {
        if (queued) return;
        queued = true;
        requestAnimationFrame(function () { queued = false; render(); });
    }

    nav.addEventListener('click', function (e) {
        var b = e.target.closest('.pg-btn');
        if (!b || b.disabled) return;
        var go = b.getAttribute('data-go');
        if (go === 'prev') page--;
        else if (go === 'next') page++;
        else page = parseInt(go, 10);
        render();

        // Cuộn lên đầu danh sách sản phẩm
        var main = document.querySelector('.shop-main');
        if (main) window.scrollTo({ top: main.getBoundingClientRect().top + window.pageYOffset - 130, behavior: 'smooth' });
    });

    // shop.js lọc (đổi thuộc tính hidden) hoặc sắp xếp (đổi thứ tự thẻ) -> chia trang lại
    new MutationObserver(schedule).observe(grid, {
        attributes: true, attributeFilter: ['hidden'], childList: true, subtree: true
    });

    render();
})();