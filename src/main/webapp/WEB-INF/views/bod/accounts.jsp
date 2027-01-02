<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="_header.jsp" %>
<link rel="stylesheet" href="${ctx}/static/assets/css/bod/accounts.css">

<h1>Tài khoản nội bộ</h1>

<c:if test="${not empty applicants}">
    <div class="acc-head"><h3>Chờ cấp tài khoản</h3><span class="acc-count">${applicants.size()} ứng viên</span></div>
    <div class="card acc-list">
        <c:forEach var="p" items="${applicants}">
            <div class="acc-item">
                <span class="acc-avatar"><c:out value="${p.Email.substring(0, 1)}" /></span>
                <div class="acc-who"><strong><c:out value="${p.Email}" /></strong><small><c:out value="${p.Note}" /></small></div>
                <button type="button" class="btn gray pick" data-id="${p.ApplicationId}" data-email="<c:out value='${p.Email}'/>">Cấp tài khoản</button>
            </div>
        </c:forEach>
    </div>
</c:if>

<div class="acc-head"><h3>Cấp tài khoản cho ứng viên</h3></div>
<div class="card" id="emptyBox">
    ${empty applicants ? 'Chưa có ứng viên nào chờ cấp tài khoản.' : 'Bấm "Cấp tài khoản" ở một ứng viên phía trên để bắt đầu.'}
</div>
<form class="card" id="createForm" method="post" action="${ctx}/bod/applications/account" autocomplete="off" hidden>
    <input type="hidden" name="applicationId" id="applicationId">
    <div class="acc-grid">
        <div class="acc-field"><label for="email">Email ứng viên (cá nhân)</label>
            <input type="email" id="email" name="email" readonly></div>
        <div class="acc-field"><label for="companyEmail">Email công ty</label>
            <input type="email" id="companyEmail" name="companyEmail" maxlength="100" placeholder="ten@polysneaker.net.vn" required></div>
        <div class="acc-field"><label for="username">Tên đăng nhập</label>
            <input id="username" name="username" minlength="2" maxlength="50" placeholder="Ví dụ: Andy Nguyễn" required></div>
        <div class="acc-field"><label for="fullName">Họ tên</label>
            <input id="fullName" name="fullName" maxlength="100"></div>
        <div class="acc-field"><label for="role">Vai trò</label>
            <select name="role" id="role">
                <option value="CENTER_MANAGER">Quản lý chi nhánh</option>
                <option value="WAREHOUSE">Nhân viên kho</option>
                <option value="WAREHOUSE_MANAGER">Trưởng kho</option>
            </select></div>
        <div class="acc-field" id="branchBox"><label for="branch">Chi nhánh</label>
            <select name="branchId" id="branch">
                <option value="">-- Chọn chi nhánh --</option>
                <c:forEach var="b" items="${branches}">
                    <option value="${b.BranchId}"><c:out value="${b.BranchName}" /></option>
                </c:forEach>
            </select></div>
    </div>
    <div class="acc-actions">
        <span class="acc-hint" id="hint"></span>
        <button type="button" class="btn gray" id="unpick">Bỏ chọn</button>
        <button class="btn">Cấp tài khoản</button>
    </div>
</form>

<div class="acc-head"><h3>Danh sách</h3><span class="acc-count">${accounts.size()} tài khoản</span></div>
<div class="card acc-table">
    <table>
        <tr><th>Tài khoản</th><th>Email cá nhân</th><th>Email công ty</th><th>Vai trò</th><th>Chi nhánh</th><th>Trạng thái</th><th>Mật khẩu</th><th></th></tr>
        <c:forEach var="a" items="${accounts}">
            <tr>
                <td><div class="acc-user">
                    <span class="acc-avatar"><c:out value="${a.Username.substring(0, 1)}" /></span>
                    <div><strong><c:out value="${a.Username}" /></strong><small><c:out value="${a.FullName}" /></small></div>
                </div></td>
                <td><c:out value="${a.Email}" /></td>
                <td><c:out value="${a.CompanyEmail}" /></td>
                <td><span class="tag APPROVED">${a.Role == 'CENTER_MANAGER' ? 'Quản lý chi nhánh' : a.Role == 'WAREHOUSE' ? 'Nhân viên kho' : a.Role == 'WAREHOUSE_MANAGER' ? 'Trưởng kho' : 'Bán hàng'}</span></td>
                <td><c:out value="${a.BranchName}" /></td>
                <td><span class="tag ${a.IsActive ? 'COMPLETED' : 'REJECTED'}">${a.IsActive ? 'Hoạt động' : 'Đã khóa'}</span></td>
                <td><details class="acc-reset"><summary>Đặt lại</summary>
                    <form method="post" action="${ctx}/bod/accounts/${a.AccountId}/password">
                        <input type="password" name="password" minlength="8" maxlength="72" placeholder="Mật khẩu mới" autocomplete="new-password" required>
                        <button type="button" class="btn gray gen">Tạo</button>
                        <button class="btn">Lưu</button>
                    </form></details></td>
                <td><form method="post" action="${ctx}/bod/accounts/${a.AccountId}/toggle">
                    <button class="btn ${a.IsActive ? 'danger' : 'gray'}">${a.IsActive ? 'Khóa' : 'Mở'}</button></form></td>
            </tr>
        </c:forEach>
    </table>
</div>

<script>
(function () {
    function el(id) { return document.getElementById(id); }

    // Con mắt xem / ẩn cho mọi ô mật khẩu
    var eye = '<svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2">'
        + '<path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12z"/><circle cx="12" cy="12" r="3"/>';
    document.querySelectorAll('input[type="password"]').forEach(function (input) {
        var wrap = document.createElement('span');
        var btn = document.createElement('button');
        wrap.className = 'pw';
        btn.type = 'button';
        btn.className = 'pw-eye';
        input.parentNode.insertBefore(wrap, input);
        wrap.appendChild(input);
        wrap.appendChild(btn);
        input.draw = function () {
            var shown = input.type === 'text';
            btn.innerHTML = eye + (shown ? '<path d="M3 3l18 18"/>' : '') + '</svg>';
            btn.setAttribute('aria-label', shown ? 'Ẩn mật khẩu' : 'Hiện mật khẩu');
        };
        btn.onclick = function () {
            input.type = input.type === 'password' ? 'text' : 'password';
            input.draw();
        };
        input.draw();
    });

    // Sinh mật khẩu ngẫu nhiên 32 ký tự
    var chars = 'ABCDEFGHJKLMNPQRSTUVWXYZabcdefghijkmnpqrstuvwxyz23456789!@#$%*-_=+?';
    function randomPassword() {
        return Array.from(crypto.getRandomValues(new Uint32Array(32)), function (n) {
            return chars[n % chars.length];
        }).join('');
    }
    document.querySelectorAll('.gen').forEach(function (btn) {
        btn.onclick = function () {
            var input = btn.parentNode.querySelector('input[name="password"]');
            input.value = randomPassword();
            input.type = 'text';
            input.draw();
        };
    });
    // Chỉ quản lý chi nhánh mới chọn chi nhánh
    function sync() {
        var manager = el('role').value === 'CENTER_MANAGER';
        el('branchBox').hidden = !manager;
        el('branch').disabled = !manager;
        el('branch').required = manager;
    }
    el('role').onchange = sync;
    sync();

    // Chọn ứng viên thì mới hiện form, mật khẩu tự sinh và gửi qua email
    function pick(id, email, row) {
        var on = !!id;
        document.querySelectorAll('.acc-item').forEach(function (i) { i.classList.toggle('on', i === row); });
        el('createForm').reset();
        sync();
        el('applicationId').value = id;
        el('email').value = email;
        el('createForm').hidden = !on;
        el('emptyBox').hidden = on;
        el('hint').textContent = on ? 'Tên đăng nhập và mật khẩu sẽ được gửi tới ' + email + '.' : '';
    }
    document.querySelectorAll('.pick').forEach(function (btn) {
        btn.onclick = function () {
            pick(btn.dataset.id, btn.dataset.email, btn.parentNode);
            el('companyEmail').focus();
        };
    });
    el('unpick').onclick = function () { pick('', '', null); };
})();
</script>
</div></main></body></html>
