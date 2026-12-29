<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="roleTab" value="candidate" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Ứng Viên - PolySneaker</title>
    <link href="https://fonts.googleapis.com/css2?family=Nunito+Sans:wght@300;400;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${ctx}/static/assets/css/auth/register.css">
</head>
<body>
<main class="lg-main">
    <div class="lg-card">
        <aside class="lg-left">
            <div class="lg-left-top"><span class="brand-tiny">POLYSNEAKER</span></div>
            <h2 class="lg-quote">“Gia nhập đội ngũ PolySneaker”</h2>
            <p class="lg-quote-sub">Để lại email và công việc bạn muốn làm. Ban giám đốc sẽ xem xét và phản hồi qua email.</p>
        </aside>

        <section class="lg-right">
            <%@ include file="role-tabs.jsp" %>
            <h1 class="lg-title">Ứng tuyển nhân viên</h1>
            <p class="lg-sub">Tài khoản nội bộ sẽ được gửi về email khi yêu cầu được duyệt.</p>

            <c:if test="${not empty success}">
                <div class="lg-error" style="background:#ecfdf3;color:#067647;border-color:#abefc6;"><c:out value="${success}" /></div>
            </c:if>
            <c:if test="${not empty error}">
                <div class="lg-error"><c:out value="${error}" /></div>
            </c:if>

            <form action="${ctx}/careers" method="post">
                <div class="group">
                    <label class="fld-label" for="email">Email của bạn <em>*</em></label>
                    <div class="fld">
                        <input type="email" id="email" name="email" maxlength="100" required
                               placeholder="vidu@email.com" value="<c:out value='${email}'/>">
                    </div>
                </div>
                <div class="group">
                    <label class="fld-label" for="note">Bạn muốn làm công việc gì? <em>*</em></label>
                    <div class="fld">
                        <input type="text" id="note" name="note" maxlength="500" required
                               placeholder="Ví dụ: Nhân viên kho" value="<c:out value='${note}'/>">
                    </div>
                </div>
                <button type="submit" class="btn-login">Gửi yêu cầu</button>
            </form>
        </section>
    </div>
</main>
</body>
</html>
