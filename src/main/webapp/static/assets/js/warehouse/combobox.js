/* Combobox tự vẽ: thẻ <select> vẫn giữ nguyên bên dưới để gửi form như cũ */
(function () {
    function make(tag, cls, parent) {
        var el = document.createElement(tag);
        el.className = cls;
        if (tag === 'button') el.type = 'button';
        parent.appendChild(el);
        return el;
    }

    function closeAll(except) {
        document.querySelectorAll('.cb.open').forEach(function (box) {
            if (box !== except) box.classList.remove('open');
        });
    }

    function build(select) {
        var box = document.createElement('div');
        box.className = 'cb';
        select.before(box);
        box.appendChild(select);
        select.tabIndex = -1;

        var btn = make('button', 'cb-btn', box);
        var label = make('span', 'cb-label', btn);
        make('span', 'cb-key', btn);
        var panel = make('div', 'cb-panel', box);
        var search = null;
        if (select.options.length > 6) {
            search = make('input', 'cb-search', panel);
            search.placeholder = 'Gõ SKU hoặc tên để tìm...';
        }
        var list = make('div', 'cb-list', panel);

        Array.from(select.options).forEach(function (option, i) {
            var item = make('button', 'cb-item', list);
            item.textContent = option.text;
            item.dataset.no = String(i + 1).padStart(2, '0');
            item.onclick = function () {
                select.value = option.value;
                select.dispatchEvent(new Event('change', { bubbles: true }));
                closeAll();
                btn.focus();
            };
        });

        function show() {
            label.textContent = select.options[select.selectedIndex]?.text || '';
            Array.from(list.children).forEach(function (item, i) {
                item.classList.toggle('on', i === select.selectedIndex);
            });
        }

        btn.onclick = function () {
            closeAll(box);
            if (box.classList.toggle('open') && search) {
                search.value = '';
                search.oninput();
                search.focus();
            }
        };
        if (search) {
            search.oninput = function () {
                var key = search.value.toLowerCase();
                Array.from(list.children).forEach(function (item) {
                    item.hidden = !item.textContent.toLowerCase().includes(key);
                });
            };
            // Enter trong ô tìm: chọn dòng đầu tiên, không gửi form
            search.onkeydown = function (e) {
                if (e.key !== 'Enter') return;
                e.preventDefault();
                var first = list.querySelector('.cb-item:not([hidden])');
                if (first) first.click();
            };
        }
        box.onkeydown = function (e) {
            if (e.key === 'Escape') { closeAll(); btn.focus(); return; }
            if (e.key !== 'ArrowDown' && e.key !== 'ArrowUp') return;
            e.preventDefault();
            box.classList.add('open');
            var items = Array.from(list.querySelectorAll('.cb-item:not([hidden])'));
            var next = items.indexOf(document.activeElement) + (e.key === 'ArrowDown' ? 1 : -1);
            if (items.length) items[(next + items.length) % items.length].focus();
        };
        select.addEventListener('change', function () { box.classList.remove('bad'); show(); });
        select.addEventListener('invalid', function () { box.classList.add('bad'); });
        show();
    }

    document.addEventListener('DOMContentLoaded', function () {
        document.querySelectorAll('.content select').forEach(build);
        document.addEventListener('click', function (e) {
            if (!e.target.closest('.cb')) closeAll();
        });

        // Nút "+ Thêm dòng" sao chép cả combobox cũ, nên phải dựng lại cho dòng mới
        var lines = document.getElementById('lines');
        if (!lines) return;
        new MutationObserver(function (changes) {
            changes.forEach(function (change) {
                change.addedNodes.forEach(function (row) {
                    row.querySelectorAll('.cb').forEach(function (old) {
                        var select = old.querySelector('select');
                        old.replaceWith(select);
                        build(select);
                    });
                });
            });
        }).observe(lines, { childList: true });
    });
})();