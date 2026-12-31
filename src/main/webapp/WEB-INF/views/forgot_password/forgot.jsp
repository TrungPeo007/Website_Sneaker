<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Quên mật khẩu - PolySneaker</title>
    <link href="https://fonts.googleapis.com/css2?family=Nunito+Sans:wght@300;400;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${ctx}/static/assets/css/auth/register.css">
</head>
<body>
<main class="lg-main">
    <div class="lg-card">
        <aside class="lg-left">
            <div class="lg-left-top"><span class="brand-tiny">POLYSNEAKER</span></div>
            <h2 class="lg-quote">“Đặt lại mật khẩu”</h2>
            <p class="lg-quote-sub">Nhập email của tài khoản để nhận mã OTP.</p>
        </aside>
        <section class="lg-right">
            <h1 class="lg-title">Quên mật khẩu</h1>
            <c:if test="${param.required != null}">
                <div class="lg-error">Bạn đang dùng mật khẩu tạm. Hãy đổi mật khẩu để tiếp tục.</div>
            </c:if>
            <c:if test="${not empty success}">
                <div class="lg-error" style="background:#ecfdf3;color:#067647;border-color:#abefc6;"><c:out value="${success}" /></div>
            </c:if>
            <c:if test="${not empty error}"><div class="lg-error"><c:out value="${error}" /></div></c:if>

            <c:choose>
                <c:when test="${!sent}">
                    <form action="${ctx}/forgot-password/send" method="post">
                        <div class="group">
                            <label class="fld-label" for="email">Email <em>*</em></label>
                            <div class="fld"><input type="email" id="email" name="email" maxlength="100" required></div>
                        </div>
                        <button type="submit" class="btn-login">Gửi mã OTP</button>
                    </form>
                </c:when>
                <c:otherwise>
                    <form action="${ctx}/forgot-password/reset" method="post">
                        <div class="group">
                            <label class="fld-label" for="code">Mã OTP <em>*</em></label>
                            <div class="fld"><input type="text" id="code" name="code" maxlength="6" inputmode="numeric" required></div>
                        </div>
                        <div class="group">
                            <label class="fld-label" for="password">Mật khẩu mới <em>*</em></label>
                            <div class="fld"><input type="password" id="password" name="password" minlength="8" maxlength="72" required></div>
                        </div>
                        <div class="group">
                            <label class="fld-label" for="confirm">Nhập lại mật khẩu <em>*</em></label>
                            <div class="fld"><input type="password" id="confirm" name="confirm" minlength="8" maxlength="72" required></div>
                        </div>
                        <button type="submit" class="btn-login">Đổi mật khẩu</button>
                    </form>
                    <p><a href="${ctx}/forgot-password/cancel">Dùng email khác / gửi lại mã</a></p>
                </c:otherwise>
            </c:choose>
            <p><a href="${ctx}/login">Về trang đăng nhập</a></p>
        </section>
    </div>
</main>
</body>
</html>
