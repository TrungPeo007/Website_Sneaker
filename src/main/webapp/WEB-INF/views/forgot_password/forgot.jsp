<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="roleTab" value="candidate" />
<%-- Đổi 1 chỗ này nếu thư mục ảnh của anh khác (ví dụ ${ctx}/assets/images) --%>
<c:set var="img" value="${ctx}/static/assets/images" />
<!DOCTYPE html>
<html lang="vi">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Quên mật khẩu - PolySneaker</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Nunito+Sans:wght@300;400;600;700;800&display=swap"
        rel="stylesheet">
    <link rel="stylesheet" href="${ctx}/static/assets/css/auth/login.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
    <link rel="stylesheet" href="${ctx}/static/assets/css/auth/auth-icons.css">
</head>

<body>

    <!-- ===== Header ===== -->
    <header class="lg-head">
        <div class="container lg-head-inner">
            <div class="lg-brand">
                <a class="logo" href="${ctx}/">
                    <span class="logo-mark">
                        <img src="/static/assets/images/logo_poly_store.png" alt="PolySneaker"
                            onerror="this.parentNode.classList.add('no-img'); this.remove();">
                        <svg class="logo-fallback" viewBox="0 0 24 24" fill="#fff" width="24" height="24">
                            <path
                                d="M2 16.5c0-1 .6-1.8 1.5-2.1l4.2-1.4 2.3-3.2c.3-.4.9-.5 1.3-.2l1.6 1.2c.6.5 1.4.8 2.2.9l3.4.5c1.6.2 2.8 1.6 2.8 3.2V17c0 .6-.4 1-1 1H3c-.6 0-1-.4-1-1v-.5z" />
                        </svg>
                    </span>
                </a>
            </div>
            <div class="lg-links">
                <a href="${ctx}/">
                    <svg width="15" height="15" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                        stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                        <line x1="19" y1="12" x2="5" y2="12" />
                        <polyline points="12 19 5 12 12 5" />
                    </svg>
                    Về Trang Chủ
                </a>
                <span class="sep"></span>
                <span class="hotline">
                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                        stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                        <path d="M3 18v-6a9 9 0 0 1 18 0v6" />
                        <path
                            d="M21 19a2 2 0 0 1-2 2h-1a2 2 0 0 1-2-2v-3a2 2 0 0 1 2-2h3zM3 19a2 2 0 0 0 2 2h1a2 2 0 0 0 2-2v-3a2 2 0 0 0-2-2H3z" />
                    </svg>
                    Hotline: 1900 8899
                </span>
            </div>
        </div>
    </header>

    <!-- ===== Nội dung ===== -->
    <main class="lg-main">
        <div class="lg-card">

            <!-- Bên trái: hình + slogan -->
            <aside class="lg-left">
                <div class="lg-left-top">
                    <span class="brand-tiny">#PolySneaker</span>
                </div>
                <div class="lg-visual">
                    <div class="lg-photo">
                        <svg class="ph" viewBox="0 0 24 24">
                            <path fill="currentColor"
                                d="M2 16.5c0-1 .6-1.8 1.5-2.1l4.2-1.4 2.3-3.2c.3-.4.9-.5 1.3-.2l1.6 1.2c.6.5 1.4.8 2.2.9l3.4.5c1.6.2 2.8 1.6 2.8 3.2V17c0 .6-.4 1-1 1H3c-.6 0-1-.4-1-1v-.5z" />
                        </svg>
                        <img src="/static/assets/images/hinh-dong-chu-welcome-dep_075934502.gif"
                            alt="PolySneaker" onerror="this.style.display='none'">
                    </div>
                    <span class="lg-auth-tag">
                        <svg width="12" height="12" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                            stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
                            <circle cx="12" cy="12" r="9" />
                            <polyline points="8 12 11 15 16 9" />
                        </svg>
                        Chính hãng 100%
                    </span>
                </div>

                <h2 class="lg-quote">“Bước chân thanh lịch, tinh hoa tối giản Á Đông”</h2>
                <p class="lg-quote-sub">Mỗi chuyển động đều là sự tôn vinh của tính cân bằng và độ tinh tế
                    thủ công thượng thừa.</p>

                <div class="lg-perks">
                    <div class="perk">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                            stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <path d="M6 3h12l4 6-10 12L2 9z" />
                            <path d="M2 9h20" />
                        </svg>
                        <div><b>Ưu tiên mở bán</b><span>Hàng phiên bản giới hạn</span></div>
                    </div>
                    <div class="perk">
                        <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                            stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
                            <circle cx="12" cy="12" r="9" />
                            <polygon
                                points="12 7 13.5 10.5 17 11 14.5 13.5 15 17 12 15.3 9 17 9.5 13.5 7 11 10.5 10.5" />
                        </svg>
                        <div><b>Tích điểm PolyPoint</b><span>Đổi quà tặng độc quyền</span></div>
                    </div>
                </div>
            </aside>

            <!-- Bên phải: form -->
            <section class="lg-right">
                <span class="lg-badge"><i class="fa-solid fa-key" aria-hidden="true"></i> Khôi phục tài khoản</span>
                <h1 class="lg-title">${sent ? 'Đặt mật khẩu mới' : 'Quên mật khẩu'}</h1>
                <p class="lg-sub">${sent ? 'Nhập mã OTP trong email rồi đặt mật khẩu mới.' : 'Nhập email của tài khoản để nhận mã OTP.'}</p>

                <c:if test="${param.required != null}">
                    <div class="lg-error">Bạn đang dùng mật khẩu tạm, hãy đổi sang mật khẩu của riêng bạn.</div>
                </c:if>
                <c:if test="${not empty success}">
                    <div class="lg-error" style="background:#ecfdf3;color:#067647;border-color:#abefc6;"><c:out value="${success}" /></div>
                </c:if>
                <c:if test="${not empty error}">
                    <div class="lg-error"><c:out value="${error}" /></div>
                </c:if>

                <c:choose>
                    <c:when test="${!sent}">
                        <form action="${ctx}/forgot-password/send" method="post">
                            <label class="fld-label" for="email">Email <em>*</em></label>
                            <div class="fld">
                                <i class="fa-solid fa-envelope lead" aria-hidden="true"></i>
                                <input type="email" id="email" name="email" maxlength="100"
                                    autocomplete="email" placeholder="vidu@email.com" required>
                            </div>
                            <button type="submit" class="btn-login">
                                <i class="fa-solid fa-paper-plane" aria-hidden="true"></i> Gửi mã OTP
                            </button>
                        </form>
                    </c:when>
                    <c:otherwise>
                        <form action="${ctx}/forgot-password/reset" method="post">
                            <label class="fld-label" for="code">Mã OTP <em>*</em></label>
                            <div class="fld">
                                <i class="fa-solid fa-shield-halved lead" aria-hidden="true"></i>
                                <input type="text" id="code" name="code" class="otp-input" maxlength="6"
                                    inputmode="numeric" autocomplete="one-time-code" required>
                            </div>
                            <label class="fld-label" for="password">Mật khẩu mới <em>*</em></label>
                            <div class="fld">
                                <i class="fa-solid fa-lock lead" aria-hidden="true"></i>
                                <input type="password" id="password" name="password" minlength="8" maxlength="72"
                                    autocomplete="new-password" placeholder="Ít nhất 8 ký tự" required>
                                <button type="button" class="eye" data-target="password" aria-label="Hiện mật khẩu">
                                    <i class="fa-solid fa-eye" aria-hidden="true"></i>
                                </button>
                            </div>
                            <label class="fld-label" for="confirm">Nhập lại mật khẩu <em>*</em></label>
                            <div class="fld">
                                <i class="fa-solid fa-lock lead" aria-hidden="true"></i>
                                <input type="password" id="confirm" name="confirm" minlength="8" maxlength="72"
                                    autocomplete="new-password" placeholder="Ít nhất 8 ký tự" required>
                                <button type="button" class="eye" data-target="confirm" aria-label="Hiện mật khẩu">
                                    <i class="fa-solid fa-eye" aria-hidden="true"></i>
                                </button>
                            </div>
                            <button type="submit" class="btn-login">
                                <i class="fa-solid fa-check" aria-hidden="true"></i> Đổi mật khẩu
                            </button>
                        </form>
                    </c:otherwise>
                </c:choose>

                <div class="sub-links">
                    <a href="${ctx}/login"><i class="fa-solid fa-arrow-left" aria-hidden="true"></i> Về trang đăng nhập</a>
                    <c:if test="${sent}">
                        <a href="${ctx}/forgot-password/cancel">Dùng email khác / gửi lại mã</a>
                    </c:if>
                </div>
            </section>

        </div>
    </main>

    <!-- ===== Footer ===== -->
    <footer class="lg-bottom">
        <div class="container lg-bottom-inner">
            <span>© 2025 PolySneaker. Đẳng cấp tinh gọn, cam kết 100% chính hãng.</span>
            <nav>
                <a href="#">Bảo mật thông tin</a>
                <i class="dot"></i>
                <a href="#">Hỗ trợ trực tuyến</a>
            </nav>
        </div>
    </footer>

    <script src="${ctx}/static/assets/js/auth/password-eye.js"></script>

</body>

</html>
