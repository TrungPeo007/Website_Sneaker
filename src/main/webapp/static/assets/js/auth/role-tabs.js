// Trượt nền cam sang nút được bấm rồi mới chuyển trang
(function () {
    var tabs = document.querySelector('.role-tabs');
    if (!tabs) return;

    var links = tabs.querySelectorAll('a');
    var startIndex = tabs.classList.contains('is-candidate') ? 1 : 0;

    function select(index) {
        tabs.classList.toggle('is-candidate', index === 1);
        links.forEach(function (link, i) {
            link.classList.toggle('on', i === index);
        });
    }

    links.forEach(function (link, index) {
        link.addEventListener('click', function (event) {
            // Giữ nguyên Ctrl/Shift + click để mở tab mới
            if (event.ctrlKey || event.metaKey || event.shiftKey) return;

            event.preventDefault();
            if (link.classList.contains('on')) return;

            select(index);
            setTimeout(function () {
                window.location.href = link.href;
            }, 300);
        });
    });

    // Bấm nút Back thì trả nút về đúng trang
    window.addEventListener('pageshow', function () {
        select(startIndex);
    });
})();