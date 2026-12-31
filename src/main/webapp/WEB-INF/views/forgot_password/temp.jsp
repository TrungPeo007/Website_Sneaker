<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Nhắc đổi mật khẩu - PolySneaker</title>
    <link href="https://fonts.googleapis.com/css2?family=Nunito+Sans:wght@300;400;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
    <link rel="stylesheet" href="${ctx}/static/assets/css/auth/login.css">
    <link rel="stylesheet" href="${ctx}/static/assets/css/auth/auth-icons.css">
</head>
<body>
<main class="lg-main">
    <div class="lg-card lg-card-small">
        <section class="lg-right">
            <span class="lg-badge"><i class="fa-solid fa-shield-halved" aria-hidden="true"></i> Bảo mật tài khoản</span>
            <h1 class="lg-title">Bạn cần đổi mật khẩu</h1>
            <p class="lg-sub">Bạn đã đăng nhập thành công. Mật khẩu đang dùng là mật khẩu tạm,
                hãy đổi mật khẩu để bảo vệ tài khoản.</p>
            <a class="btn-login" href="${ctx}/forgot-password?required">
                <i class="fa-solid fa-key" aria-hidden="true"></i> Đổi mật khẩu ngay
            </a>
            <a class="btn-later" href="<c:out value='${empty sessionScope.afterNotice ? ctx.concat("/") : sessionScope.afterNotice}'/>">Để sau</a>
        </section>
    </div>
</main>
</body>
</html>
