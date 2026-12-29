<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="_header.jsp" %>
<h1>Ứng viên</h1>
<c:if test="${empty apps}"><div class="card">Chưa có yêu cầu nào.</div></c:if>
<c:forEach var="a" items="${apps}">
    <c:set var="base" value="${ctx}/bod/applications/${a.ApplicationId}" />
    <div class="card gap-top">
        <p><strong><c:out value="${a.Email}" /></strong> ·
            ${a.Status == 'PENDING' ? 'Chờ duyệt' : a.Status == 'APPROVED' ? 'Đã duyệt, chờ tạo tài khoản' : a.Status == 'CREATED' ? 'Đã tạo tài khoản' : 'Đã từ chối'}
            · <fmt:formatDate value="${a.CreatedAt}" pattern="dd/MM/yyyy HH:mm" /></p>
        <p><c:out value="${a.Note}" /></p>

        <c:if test="${a.Status == 'PENDING'}">
            <form method="post" action="${base}/approve" style="display:inline"><button class="btn">Duyệt</button></form>
            <form method="post" action="${base}/reject" style="display:inline"><button class="btn gray">Từ chối</button></form>
        </c:if>

        <c:if test="${a.Status == 'APPROVED'}">
            <form method="post" action="${base}/account" class="row">
                <input name="username" value="<c:out value='${a.Suggest}'/>" minlength="4" maxlength="50" placeholder="Tên đăng nhập" required>
                <select name="role" required>
                    <option value="WAREHOUSE">Nhân viên kho</option>
                    <option value="WAREHOUSE_MANAGER">Trưởng kho</option>
                    <option value="CENTER_MANAGER">Quản lý chi nhánh</option>
                    <option value="SALES">Nhân viên bán hàng</option>
                </select>
                <select name="branchId">
                    <option value="">-- Chi nhánh (nếu cần) --</option>
                    <c:forEach var="b" items="${branches}">
                        <option value="${b.BranchId}"><c:out value="${b.BranchName}" /></option>
                    </c:forEach>
                </select>
                <button class="btn">Tạo tài khoản</button>
            </form>
            <form method="post" action="${base}/reject"><button class="btn gray">Từ chối</button></form>
        </c:if>

        <c:if test="${a.Status == 'CREATED' and a.MustChangePassword}">
            <form method="post" action="${base}/resend">
                <span><c:out value="${a.Username}" /> chưa đổi mật khẩu.</span>
                <button class="btn gray">Gửi lại (mật khẩu mới)</button>
            </form>
        </c:if>
    </div>
</c:forEach>
</div></main></body></html>
