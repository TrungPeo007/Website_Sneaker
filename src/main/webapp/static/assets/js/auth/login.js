function setupShowHidePassword() {
    var password = document.getElementById('password');
    var eyeButton = document.getElementById('togglePw');
    var slash = eyeButton.querySelector('.slash');

    eyeButton.addEventListener('click', function () {
        var isHidden = password.type === 'password';
        password.type = isHidden ? 'text' : 'password';
        slash.style.display = isHidden ? 'block' : 'none';
    });
}

setupShowHidePassword();