// custom-select.js
// Thay dropdown mặc định của trình duyệt bằng dropdown tự thiết kế.
// Select gốc vẫn nằm trong form (được ẩn đi), nên form vẫn gửi đúng giá trị
// và code cũ đọc select.value / lắng nghe sự kiện "change" vẫn chạy bình thường.
//
// Dùng: tự áp dụng cho mọi <select> trong .lb-form hoặc select có class "js-select".
// Tuỳ chọn: thêm data-tone="on" | "warn" | "off" vào <option> để hiện chấm màu trạng thái.
// Tuỳ chọn: chữ dạng "Xuất bản (khách thấy)" sẽ tự tách thành tên đậm + ghi chú mờ.

(function () {
    var SELECTOR = '.lb-form select, select.js-select';

    var CHEVRON_SVG =
        '<svg class="cs-chev" viewBox="0 0 24 24" fill="none" stroke="currentColor" ' +
        'stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round"><path d="M6 9l6 6 6-6"/></svg>';
    var CHECK_SVG =
        '<svg class="cs-check" viewBox="0 0 24 24" fill="none" stroke="currentColor" ' +
        'stroke-width="3" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12.5l4.5 4.5L19 7.5"/></svg>';

    var counter = 0;
    var current = null; // dropdown đang mở (chỉ cho phép 1 cái mở cùng lúc)


    /* ===== Hàm nhỏ dùng chung ===== */

    function make(tag, className) {
        var node = document.createElement(tag);
        if (className) node.className = className;
        return node;
    }

    // "Xuất bản (khách thấy)" -> { name: "Xuất bản", sub: "khách thấy" }
    function splitText(text) {
        var match = /^(.*?)\s*\((.+)\)\s*$/.exec(text);
        return match ? { name: match[1], sub: match[2] } : { name: text, sub: '' };
    }

    function makeDot(tone) {
        var dot = make('span', 'cs-dot');
        if (tone) dot.setAttribute('data-tone', tone);
        return dot;
    }


    /* ===== Biến 1 <select> thành dropdown tự thiết kế ===== */

    function enhance(select) {
        if (select.multiple || select.getAttribute('data-cs-ready')) return;
        select.setAttribute('data-cs-ready', '1');

        var id = 'cs' + (++counter);
        var box = make('div', 'cs');
        var trigger = make('button', 'cs-trigger');
        var panel = make('div', 'cs-panel');
        var list = make('ul', 'cs-list');
        var items = [];          // <li> của từng option, đúng thứ tự select.options
        var activeIndex = -1;    // option đang được tô sáng bằng bàn phím / chuột
        var typed = '';
        var typedTimer = null;
        var ready = false;       // false = đang dựng lần đầu, chưa chạy hiệu ứng đổi chữ

        // Khung bên ngoài
        trigger.type = 'button';
        trigger.setAttribute('role', 'combobox');
        trigger.setAttribute('aria-haspopup', 'listbox');
        trigger.setAttribute('aria-expanded', 'false');
        trigger.setAttribute('aria-controls', id + '-list');
        trigger.innerHTML =
            '<span class="cs-dot"></span>' +
            '<span class="cs-text"><b class="cs-main"></b><small class="cs-hint"></small></span>' +
            CHEVRON_SVG;

        list.id = id + '-list';
        list.setAttribute('role', 'listbox');
        panel.appendChild(list);

        select.parentNode.insertBefore(box, select);
        box.appendChild(select);
        box.appendChild(trigger);
        box.appendChild(panel);

        select.classList.add('cs-native');
        select.tabIndex = -1;
        select.setAttribute('aria-hidden', 'true');

        // Nối nhãn <label for="..."> với nút để đọc màn hình hiểu đúng
        if (select.id) {
            var label = document.querySelector('label[for="' + select.id + '"]');
            if (label) {
                if (!label.id) label.id = id + '-label';
                trigger.setAttribute('aria-labelledby', label.id);
            }
        }


        /* ----- Dựng danh sách lựa chọn ----- */

        function addOption(option) {
            var parts = splitText(option.text);
            var tone = option.getAttribute('data-tone');
            var li = make('li', 'cs-opt');
            var textBox = make('span', 'cs-opt-text');
            var nameNode = make('span', 'cs-name');
            var subNode = make('span', 'cs-sub');

            li.id = id + '-o' + option.index;
            li.setAttribute('role', 'option');
            li.setAttribute('data-index', option.index);
            li.style.setProperty('--i', Math.min(option.index, 8));
            if (option.disabled) li.setAttribute('aria-disabled', 'true');

            nameNode.textContent = parts.name;
            subNode.textContent = parts.sub;
            textBox.appendChild(nameNode);
            if (parts.sub) textBox.appendChild(subNode);

            if (tone) li.appendChild(makeDot(tone));
            li.appendChild(textBox);
            li.insertAdjacentHTML('beforeend', CHECK_SVG);

            list.appendChild(li);
            items[option.index] = li;
            return !!tone;
        }

        function addGroup(group) {
            var title = make('li', 'cs-group');
            title.setAttribute('role', 'presentation');
            title.textContent = group.label;
            list.appendChild(title);
        }

        function build() {
            var hasTone = false;
            list.innerHTML = '';
            items = [];

            Array.prototype.forEach.call(select.children, function (child) {
                if (child.tagName === 'OPTGROUP') {
                    addGroup(child);
                    Array.prototype.forEach.call(child.children, function (option) {
                        if (addOption(option)) hasTone = true;
                    });
                } else if (addOption(child)) {
                    hasTone = true;
                }
            });

            box.classList.toggle('has-tone', hasTone);
            refresh();
        }


        /* ----- Cập nhật chữ trên nút theo giá trị đang chọn ----- */

        function refresh() {
            var option = select.options[select.selectedIndex];
            var parts = option ? splitText(option.text) : { name: '', sub: '' };
            var tone = option ? option.getAttribute('data-tone') : null;
            var textBox = trigger.querySelector('.cs-text');
            var main = trigger.querySelector('.cs-main');
            var hint = trigger.querySelector('.cs-hint');
            var dot = trigger.querySelector('.cs-dot');
            var changed = main.textContent !== parts.name || hint.textContent !== parts.sub;

            main.textContent = parts.name;
            hint.textContent = parts.sub;
            if (tone) dot.setAttribute('data-tone', tone); else dot.removeAttribute('data-tone');

            items.forEach(function (li, index) {
                if (li) li.setAttribute('aria-selected', index === select.selectedIndex ? 'true' : 'false');
            });

            box.classList.toggle('is-disabled', select.disabled);
            trigger.disabled = select.disabled;

            // Chữ mới trượt nhẹ lên để người dùng thấy giá trị vừa đổi
            if (ready && changed) {
                textBox.classList.remove('is-swap');
                void textBox.offsetWidth;
                textBox.classList.add('is-swap');
            }
        }


        /* ----- Tô sáng một lựa chọn ----- */

        function scrollToItem(li) {
            var top = li.offsetTop;
            var bottom = top + li.offsetHeight;
            if (top < list.scrollTop) list.scrollTop = top;
            else if (bottom > list.scrollTop + list.clientHeight) list.scrollTop = bottom - list.clientHeight;
        }

        function setActive(index, skipScroll) {
            if (items[activeIndex]) items[activeIndex].classList.remove('is-active');
            activeIndex = index;
            var li = items[index];
            if (!li) {
                trigger.removeAttribute('aria-activedescendant');
                return;
            }
            li.classList.add('is-active');
            trigger.setAttribute('aria-activedescendant', li.id);
            if (!skipScroll) scrollToItem(li);
        }

        function move(step) {
            var total = select.options.length;
            var index = activeIndex;
            do { index += step; } while (index >= 0 && index < total && select.options[index].disabled);
            if (index >= 0 && index < total) setActive(index);
        }

        function jump(toStart) {
            var total = select.options.length;
            var index = toStart ? 0 : total - 1;
            var step = toStart ? 1 : -1;
            while (index >= 0 && index < total && select.options[index].disabled) index += step;
            if (index >= 0 && index < total) setActive(index);
        }


        /* ----- Mở / đóng ----- */

        function isOpen() {
            return box.classList.contains('is-open');
        }

        function open() {
            if (select.disabled || isOpen()) return;
            if (current && current !== api) current.close();

            // Không đủ chỗ phía dưới thì mở lên phía trên
            var rect = trigger.getBoundingClientRect();
            var spaceBelow = window.innerHeight - rect.bottom;
            var need = panel.offsetHeight + 16;
            box.classList.toggle('is-up', spaceBelow < need && rect.top > spaceBelow);

            box.classList.add('is-open');
            trigger.setAttribute('aria-expanded', 'true');
            setActive(select.selectedIndex);
            current = api;
        }

        function close() {
            if (!isOpen()) return;
            box.classList.remove('is-open');
            trigger.setAttribute('aria-expanded', 'false');
            setActive(-1);
            if (current === api) current = null;
        }


        /* ----- Chọn giá trị ----- */

        function commit(index) {
            var option = select.options[index];
            if (!option || option.disabled || select.selectedIndex === index) return;
            select.selectedIndex = index;
            select.dispatchEvent(new Event('input', { bubbles: true }));
            select.dispatchEvent(new Event('change', { bubbles: true }));
        }

        function choose(index) {
            commit(index);
            close();
            trigger.focus();
        }

        // Gõ chữ cái để nhảy tới lựa chọn bắt đầu bằng chữ đó
        function typeAhead(char) {
            var total = select.options.length;
            var start = isOpen() ? activeIndex : select.selectedIndex;
            var from;

            typed += char.toLowerCase();
            clearTimeout(typedTimer);
            typedTimer = setTimeout(function () { typed = ''; }, 600);

            from = typed.length > 1 ? start : start + 1;
            for (var n = 0; n < total; n++) {
                var index = (from + n + total) % total;
                var option = select.options[index];
                if (!option.disabled && option.text.toLowerCase().indexOf(typed) === 0) {
                    if (isOpen()) setActive(index); else commit(index);
                    return;
                }
            }
        }


        /* ----- Sự kiện ----- */

        // detail = 0 nghĩa là "click" do bàn phím sinh ra, bàn phím đã có xử lý riêng
        trigger.addEventListener('click', function (event) {
            if (event.detail === 0) return;
            if (isOpen()) close(); else open();
        });

        trigger.addEventListener('keydown', function (event) {
            var key = event.key;

            if (key === 'ArrowDown' || key === 'ArrowUp') {
                event.preventDefault();
                if (!isOpen()) open(); else move(key === 'ArrowDown' ? 1 : -1);
            } else if (key === 'Home' || key === 'End') {
                if (isOpen()) { event.preventDefault(); jump(key === 'Home'); }
            } else if (key === 'Enter' || key === ' ') {
                event.preventDefault();
                if (!isOpen()) open(); else choose(activeIndex);
            } else if (key === 'Escape') {
                if (isOpen()) { event.preventDefault(); event.stopPropagation(); close(); }
            } else if (key === 'Tab') {
                close();
            } else if (key.length === 1 && !event.ctrlKey && !event.metaKey && !event.altKey) {
                typeAhead(key);
            }
        });

        list.addEventListener('click', function (event) {
            var li = event.target.closest('.cs-opt');
            if (li && !li.hasAttribute('aria-disabled')) choose(Number(li.getAttribute('data-index')));
        });

        list.addEventListener('mousemove', function (event) {
            var li = event.target.closest('.cs-opt');
            if (!li || li.hasAttribute('aria-disabled')) return;
            var index = Number(li.getAttribute('data-index'));
            if (index !== activeIndex) setActive(index, true);
        });

        // Bấm vào bảng chọn không làm nút mất focus
        panel.addEventListener('mousedown', function (event) {
            event.preventDefault();
        });

        // Click vào <label> sẽ focus select gốc -> chuyển focus sang nút mới
        select.addEventListener('focus', function () { trigger.focus(); });

        // Code khác đổi giá trị select rồi bắn "change" -> nút tự cập nhật theo
        select.addEventListener('change', refresh);

        if (select.form) {
            select.form.addEventListener('reset', function () { setTimeout(refresh, 0); });
        }

        // Danh sách option / trạng thái disabled đổi -> dựng lại
        new MutationObserver(build).observe(select, {
            childList: true,
            subtree: true,
            characterData: true,
            attributes: true,
            attributeFilter: ['disabled', 'label', 'data-tone']
        });


        /* ----- Chạy lần đầu ----- */

        var api = { box: box, close: close, refresh: refresh };
        select.csRefresh = refresh;   // code khác có thể gọi select.csRefresh() sau khi đổi .value
        build();
        ready = true;
    }


    /* ===== Khởi động ===== */

    function init(root) {
        Array.prototype.forEach.call((root || document).querySelectorAll(SELECTOR), enhance);
    }

    // Bấm ra ngoài / đổi kích thước cửa sổ thì đóng
    document.addEventListener('mousedown', function (event) {
        if (current && !current.box.contains(event.target)) current.close();
    });
    window.addEventListener('resize', function () {
        if (current) current.close();
    });

    // Select được thêm động (ví dụ dòng ảnh mới trong form) cũng tự được áp dụng
    new MutationObserver(function (records) {
        records.forEach(function (record) {
            Array.prototype.forEach.call(record.addedNodes, function (node) {
                if (node.nodeType !== 1) return;
                if (node.matches && node.matches(SELECTOR)) enhance(node);
                else init(node);
            });
        });
    }).observe(document.documentElement, { childList: true, subtree: true });

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', function () { init(); });
    } else {
        init();
    }

    window.CustomSelect = { init: init };
})();