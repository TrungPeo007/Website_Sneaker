<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="_header.jsp" %>
<%@ include file="applicant-picker.jsp" %>
<h1>Tài khoản nội bộ</h1>
<form class="card" method="post" action="${ctx}/bod/accounts" autocomplete="off">
    <div class="row">
        <input name="username" maxlength="50" placeholder="Tên đăng nhập" required>
        <input type="password" name="password" minlength="8" maxlength="72" placeholder="Mật khẩu (từ 8 ký tự)" autocomplete="new-password" required>
        <input type="email" name="email" maxlength="100" placeholder="Email" required>
        <input name="fullName" maxlength="100" placeholder="Họ tên">
    </div>
    <div class="row">
        <select name="role" id="role">
            <option value="CENTER_MANAGER">Quản lý chi nhánh</option>
            <option value="WAREHOUSE">Nhân viên kho</option>
            <option value="WAREHOUSE_MANAGER">Trưởng kho</option>
        </select>
        <select name="branchId" id="branch">
            <option value="">-- Chi nhánh (cho quản lý chi nhánh) --</option>
            <c:forEach var="b" items="${branches}">
                <option value="${b.BranchId}"><c:out value="${b.BranchName}" /></option>
            </c:forEach>
        </select>
        <button class="btn">Tạo tài khoản</button>
    </div>
</form>
<h3>Danh sách</h3>
<div class="card">
    <table>
        <tr><th>Tên đăng nhập</th><th>Họ tên</th><th>Email</th><th>Vai trò</th><th>Chi nhánh</th><th>Trạng thái</th><th>Đặt lại mật khẩu</th><th></th></tr>
        <c:forEach var="a" items="${accounts}">
            <tr>
                <td><c:out value="${a.Username}" /></td>
                <td><c:out value="${a.FullName}" /></td>
                <td><c:out value="${a.Email}" /></td>
                <td>${a.Role == 'CENTER_MANAGER' ? 'Quản lý chi nhánh' : a.Role == 'WAREHOUSE' ? 'Nhân viên kho' : a.Role == 'WAREHOUSE_MANAGER' ? 'Trưởng kho' : 'Bán hàng'}</td>
                <td><c:out value="${a.BranchName}" /></td>
                <td>${a.IsActive ? 'Hoạt động' : 'Đã khóa'}</td>
                <td><form method="post" action="${ctx}/bod/accounts/${a.AccountId}/password" class="row">
                    <input type="password" name="password" minlength="8" maxlength="72" placeholder="Mật khẩu mới" autocomplete="new-password" required>
                    <button class="btn gray">Lưu</button></form></td>
                <td><form method="post" action="${ctx}/bod/accounts/${a.AccountId}/toggle">
                    <button class="btn gray">${a.IsActive ? 'Khóa' : 'Mở'}</button></form></td>
            </tr>
        </c:forEach>
    </table>
</div>
<script>
(function () {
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
        function draw() {
            var shown = input.type === 'text';
            btn.innerHTML = eye + (shown ? '<path d="M3 3l18 18"/>' : '') + '</svg>';
            btn.setAttribute('aria-label', shown ? 'Ẩn mật khẩu' : 'Hiện mật khẩu');
        }
        btn.onclick = function () {
            input.type = input.type === 'password' ? 'text' : 'password';
            draw();
        };
        draw();
    });

    // Chỉ quản lý chi nhánh mới chọn được chi nhánh
    var role = document.getElementById('role');
    var branch = document.getElementById('branch');
    function sync() {
        var manager = role.value === 'CENTER_MANAGER';
        branch.disabled = !manager;
        branch.required = manager;
        if (!manager) branch.value = '';
    }
    role.onchange = sync;
    sync();
})();
</script>
</div></main></body></html>
