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
            <a class="btn" href="${ctx}/bod/accounts">Sang trang Tài Khoản để tạo</a>
            <form method="post" action="${base}/reject" style="display:inline"><button class="btn gray">Từ chối</button></form>
        </c:if>

        <c:if test="${a.Status == 'CREATED'}">
            <p>Tài khoản: <strong><c:out value="${a.Username}" /></strong></p>
        </c:if>
    </div>
</c:forEach>
</div></main></body></html>
