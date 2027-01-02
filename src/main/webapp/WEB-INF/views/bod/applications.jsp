<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="_header.jsp" %>
<link rel="stylesheet" href="${ctx}/static/assets/css/bod/applications.css">

<h1>Ứng viên</h1>

<c:if test="${empty apps}"><div class="card app-empty">Chưa có yêu cầu nào.</div></c:if>

<div class="app-list">
    <c:forEach var="a" items="${apps}">
        <c:set var="base" value="${ctx}/bod/applications/${a.ApplicationId}" />
        <div class="card app-card">
            <div class="app-head">
                <span class="app-avatar"><c:out value="${a.Email.substring(0, 1)}" /></span>
                <div class="app-who">
                    <strong><c:out value="${a.Email}" /></strong>
                    <small>Gửi lúc <fmt:formatDate value="${a.CreatedAt}" pattern="HH:mm dd/MM/yyyy" /></small>
                </div>
                <span class="tag ${a.Status == 'CREATED' ? 'COMPLETED' : a.Status}">
                    ${a.Status == 'PENDING' ? 'Chờ duyệt' : a.Status == 'APPROVED' ? 'Chờ cấp tài khoản' : a.Status == 'CREATED' ? 'Đã tạo tài khoản' : 'Đã từ chối'}
                </span>
            </div>

            <div class="app-note"><span>Công việc muốn làm</span><c:out value="${a.Note}" /></div>

            <c:if test="${a.Status == 'PENDING'}">
                <div class="app-foot">
                    <form method="post" action="${base}/reject"><button class="btn danger">Từ chối</button></form>
                    <form method="post" action="${base}/approve"><button class="btn">Duyệt</button></form>
                </div>
            </c:if>

            <c:if test="${a.Status == 'APPROVED'}">
                <div class="app-foot">
                    <form method="post" action="${base}/reject"><button class="btn danger">Từ chối</button></form>
                    <a class="btn" href="${ctx}/bod/accounts">Cấp tài khoản</a>
                </div>
            </c:if>

            <c:if test="${a.Status == 'CREATED'}">
                <div class="app-foot">
                    <span class="app-account">Tài khoản: <strong><c:out value="${a.Username}" /></strong></span>
                </div>
            </c:if>
        </div>
    </c:forEach>
</div>
</div></main></body></html>
