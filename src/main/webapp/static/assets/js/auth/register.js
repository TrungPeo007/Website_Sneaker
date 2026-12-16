// register.js - kiểm tra form đăng ký phía trình duyệt

// Đặt true khi đã làm xong @PostMapping("/register") để form gửi lên server thật
var BACKEND_READY = true;

var form = document.getElementById('regForm');

var fields = {
    username: document.getElementById('username'),
    email: document.getElementById('email'),
    password: document.getElementById('password'),
    confirm: document.getElementById('confirm')
};


/* ===== Hiện thông báo đúng / sai cho từng ô ===== */

function setState(key, ok, text) {
    var group = document.getElementById('g-' + key);
    var message = document.getElementById('m-' + key);
    group.classList.toggle('bad', !ok);
    group.classList.toggle('good', ok && fields[key].value !== '');
    message.textContent = ok ? '' : text;
    return ok;
}


/* ===== Kiểm tra từng ô ===== */

function checkUsername() {
    var value = fields.username.value.trim();
    if (value === '') return setState('username', false, 'Vui lòng nhập tên đăng nhập.');
    if (value.length > 50) return setState('username', false, 'Tên đăng nhập tối đa 50 ký tự.');
    return setState('username', true, '');
}

function checkEmail() {
    var value = fields.email.value.trim();
    if (value === '') return setState('email', false, 'Vui lòng nhập email.');
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]{2,}$/.test(value)) {
        return setState('email', false, 'Email chưa đúng định dạng (ví dụ: ten@email.com).');
    }
    return setState('email', true, '');
}

function checkPassword() {
    var value = fields.password.value;
    updateMeter();
    if (value === '') return setState('password', false, 'Vui lòng nhập mật khẩu.');
    if (value.length < 6) return setState('password', false, 'Mật khẩu cần có ít nhất 6 ký tự.');
    return setState('password', true, '');
}

function checkConfirm() {
    var value = fields.confirm.value;
    if (value === '') return setState('confirm', false, 'Vui lòng nhập lại mật khẩu.');
    if (value !== fields.password.value) return setState('confirm', false, 'Mật khẩu xác nhận chưa trùng khớp.');
    return setState('confirm', true, '');
}


/* ===== Thanh đo độ mạnh mật khẩu ===== */

function getStrength(password) {
    var score = 0;
    if (password.length >= 6) score++;
    if (password.length >= 10) score++;
    if (/[a-z]/.test(password) && /[A-Z]/.test(password)) score++;
    if (/\d/.test(password) && /[^A-Za-z0-9]/.test(password)) score++;
    return password.length === 0 ? 0 : Math.max(1, score);
}

function updateMeter() {
    var score = getStrength(fields.password.value);
    var names = ['', 'Yếu', 'Trung bình', 'Khá', 'Mạnh'];
    document.getElementById('meter').setAttribute('data-s', score);
    document.getElementById('lvl').textContent = names[score];
}


/* ===== Gắn sự kiện kiểm tra cho từng ô ===== */

// Kiểm tra ngay khi rời ô; ô nào đã báo lỗi thì kiểm tra lại liên tục khi gõ
function bindCheck(input, checkFunction, key) {
    input.addEventListener('blur', checkFunction);
    input.addEventListener('input', function () {
        var hasError = document.getElementById('g-' + key).classList.contains('bad');
        if (hasError || key === 'password') checkFunction();
    });
}

function setupChecks() {
    bindCheck(fields.username, checkUsername, 'username');
    bindCheck(fields.email, checkEmail, 'email');
    bindCheck(fields.password, checkPassword, 'password');
    bindCheck(fields.confirm, checkConfirm, 'confirm');

    // Gõ lại mật khẩu thì kiểm tra lại ô xác nhận
    fields.password.addEventListener('input', function () {
        if (fields.confirm.value !== '') checkConfirm();
    });
}


/* ===== Hiện / ẩn mật khẩu (có gạch chéo con mắt khi đang hiện chữ) ===== */

function setupShowHidePassword() {
    document.querySelectorAll('.eye').forEach(function (button) {
        button.addEventListener('click', function () {
            var input = document.getElementById(button.getAttribute('data-target'));
            var slash = button.querySelector('.slash');
            var isHidden = input.type === 'password';
            input.type = isHidden ? 'text' : 'password';
            slash.style.display = isHidden ? 'block' : 'none';
        });
    });
}


/* ===== Bấm nút Tạo Tài Khoản ===== */

function setupSubmit() {
    form.addEventListener('submit', function (event) {
        var results = [checkUsername(), checkEmail(), checkPassword(), checkConfirm()];
        var allOk = results.every(function (result) { return result; });

        if (!allOk) {
            event.preventDefault();
            var firstBad = form.querySelector('.group.bad input');
            if (firstBad) firstBad.focus();
            return;
        }

        if (!BACKEND_READY) {
            event.preventDefault();
            alert('Thông tin hợp lệ! (Bản giao diện: chưa có xử lý đăng ký phía server)');
        }
    });
}


/* ===== Chạy ===== */

setupChecks();
setupShowHidePassword();
setupSubmit();