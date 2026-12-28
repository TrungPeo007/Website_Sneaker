/* Sáng / tối cho kho và BOD. Nạp trong <head> (không defer) để không bị chớp màu. */
(function () {
    var root = document.documentElement;
    var KEY = 'ps-theme';
    var saved = null;
    try { saved = localStorage.getItem(KEY); } catch (e) { }

    // Chưa chọn lần nào: kho tối, BOD sáng
    root.setAttribute('data-theme', saved || (root.getAttribute('data-area') === 'bod' ? 'light' : 'dark'));

    document.addEventListener('DOMContentLoaded', function () {
        var foot = document.querySelector('.side-foot');
        if (!foot) return;
        var btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'theme-switch';
        btn.setAttribute('role', 'switch');
        btn.innerHTML = '<span>Chế độ tối</span><span class="ts-track"><span class="ts-knob"></span></span>';
        foot.insertBefore(btn, foot.firstChild);

        function draw() {
            btn.setAttribute('aria-checked', root.getAttribute('data-theme') === 'dark' ? 'true' : 'false');
        }
        btn.onclick = function () {
            var next = root.getAttribute('data-theme') === 'dark' ? 'light' : 'dark';
            root.setAttribute('data-theme', next);
            try { localStorage.setItem(KEY, next); } catch (e) { }
            draw();
        };
        draw();
    });
})();