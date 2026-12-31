<%@ page pageEncoding="UTF-8" %>
<%-- Ứng viên đã duyệt, chờ tạo tài khoản. Bấm Chọn để điền vào form bên dưới --%>
<c:if test="${not empty applicants}">
    <div class="card" style="margin-bottom:16px">
        <strong>Ứng viên chờ tạo tài khoản</strong>
        <c:forEach var="a" items="${applicants}">
            <p>
                <c:out value="${a.Email}" /> · <c:out value="${a.Note}" />
                <button type="button" class="btn gray pick-applicant" data-id="${a.ApplicationId}"
                        data-email="<c:out value='${a.Email}'/>">Chọn</button>
            </p>
        </c:forEach>
        <small>Sau khi chọn: đặt tên đăng nhập, họ tên, vai trò rồi bấm Tạo tài khoản. Mật khẩu tự sinh và gửi qua email.</small>
    </div>
</c:if>
<script>
document.querySelectorAll('.pick-applicant').forEach(function (btn) {
    btn.onclick = function () {
        var email = document.querySelector('input[name="email"]');
        var form = email.form;
        email.value = btn.dataset.email;
        email.readOnly = true;

        var pass = form.querySelector('[name="password"]');
        pass.value = '';
        pass.required = false;
        pass.disabled = true;
        pass.placeholder = 'Tự sinh ngẫu nhiên';

        var hidden = form.querySelector('[name="applicationId"]');
        if (!hidden) {
            hidden = document.createElement('input');
            hidden.type = 'hidden';
            hidden.name = 'applicationId';
            form.appendChild(hidden);
        }
        hidden.value = btn.dataset.id;
        form.action = '${ctx}/bod/applications/account';
        form.querySelector('[name="username"]').focus();
    };
});
</script>
