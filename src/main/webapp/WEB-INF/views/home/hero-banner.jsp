<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%--
    HERO SLIDESHOW POLYSNEAKER (đọc từ database, admin chỉnh ở Admin > Banner)
    File: /WEB-INF/views/layouts/hero-banner.jsp  (dán đè file cũ)
    Gọi trong index.jsp:  <jsp:include page="/WEB-INF/views/layouts/hero-banner.jsp"/>
    Dữ liệu: ${heroSlides} và ${heroTickers} do HomeBannerAdvice nạp cho trang chủ.
    Không có slide nào đang bật thì cả khối hero được ẩn đi.
    CSS: static/assets/css/customer/hero-banner.css | JS: static/assets/js/hero-banner.js
--%>

<link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
<link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=Bricolage+Grotesque:opsz,wght@12..96,600;12..96,800&amp;display=swap">
<link rel="stylesheet" href="${ctx}/static/assets/css/customer/hero-banner.css">

<c:if test="${not empty heroSlides}">
<c:set var="slideCount" value="${fn:length(heroSlides)}"/>

<!-- ===== 1. HERO SLIDESHOW ===== -->
<section class="hbn ${empty heroTickers ? 'no-tk' : ''} ${slideCount lt 2 ? 'single' : ''}" id="hbn" tabindex="0" aria-roledescription="carousel" aria-label="Banner giới thiệu PolySneaker">

    <c:forEach var="s" items="${heroSlides}" varStatus="st">

        <%-- Đường dẫn ảnh chính: http... dùng nguyên; bắt đầu bằng / thì thêm ctx; còn lại coi là tên file --%>
        <c:choose>
            <c:when test="${fn:startsWith(s.imageUrl, 'http')}"><c:set var="img" value="${s.imageUrl}"/></c:when>
            <c:when test="${fn:startsWith(s.imageUrl, '/')}"><c:set var="img" value="${ctx}${s.imageUrl}"/></c:when>
            <c:otherwise><c:set var="img" value="${ctx}/static/assets/images/${s.imageUrl}"/></c:otherwise>
        </c:choose>

        <%-- Ảnh nền (không bắt buộc) --%>
        <c:set var="bgImg" value=""/>
        <c:if test="${not empty s.bgImageUrl}">
            <c:choose>
                <c:when test="${fn:startsWith(s.bgImageUrl, 'http')}"><c:set var="bg" value="${s.bgImageUrl}"/></c:when>
                <c:when test="${fn:startsWith(s.bgImageUrl, '/')}"><c:set var="bg" value="${ctx}${s.bgImageUrl}"/></c:when>
                <c:otherwise><c:set var="bg" value="${ctx}/static/assets/images/${s.bgImageUrl}"/></c:otherwise>
            </c:choose>
            <c:if test="${not s.bgVideo}"><c:set var="bgImg" value="${bg}"/></c:if>
        </c:if>

        <%-- Đường dẫn 2 nút: bắt đầu bằng / thì thêm ctx --%>
        <c:set var="u1" value="${s.btn1Url}"/>
        <c:if test="${fn:startsWith(s.btn1Url, '/')}"><c:set var="u1" value="${ctx}${s.btn1Url}"/></c:if>
        <c:set var="u2" value="${s.btn2Url}"/>
        <c:if test="${fn:startsWith(s.btn2Url, '/')}"><c:set var="u2" value="${ctx}${s.btn2Url}"/></c:if>

        <%-- Màu và ảnh nền đặt trong data-*, hero-banner.js sẽ gán thành biến CSS (tránh EL trong style cho khỏi đỏ trong VS Code) --%>
        <article class="hbn-slide" aria-roledescription="slide"
                 aria-label="Slide ${st.count} trên ${slideCount}"
                 data-c1="${s.colorDark}" data-c2="${s.colorLight}" data-acc="${s.colorAccent}" data-glow="${s.glow}"
                 data-bg="<c:out value='${bgImg}'/>">

            <%-- Video nền (tự chạy, tắt tiếng, lặp lại). JS chỉ cho phát khi slide đang hiện --%>
            <c:if test="${not empty s.bgImageUrl and s.bgVideo}">
                <video class="hbn-bgvid" src="<c:out value='${bg}'/>" muted loop playsinline preload="metadata" aria-hidden="true"></video>
            </c:if>

            <c:if test="${not empty s.bigWord}">
                <div class="hbn-zone l-word"><span class="hbn-word" aria-hidden="true"><c:out value="${s.bigWord}"/></span></div>
            </c:if>
            <div class="hbn-zone l-blob"><div class="hbn-blob"></div></div>
            <div class="hbn-zone l-shoe">
                <div class="hbn-shoe-in">
                    <c:choose>
                        <c:when test="${s.imageVideo}">
                            <%-- Video MP4 / WebM: tự chạy, tắt tiếng, lặp lại --%>
                            <video class="hbn-shoe is-video" data-rot="${s.imageRotate}" data-flip="${s.imageFlip}"
                                   src="<c:out value='${img}'/>" muted loop playsinline preload="metadata"
                                   aria-label="<c:out value='${s.title1}'/>"></video>
                        </c:when>
                        <c:otherwise>
                            <%-- Ảnh thường, GIF, WebP động: thẻ img tự chạy ảnh động --%>
                            <img class="hbn-shoe" data-rot="${s.imageRotate}" data-flip="${s.imageFlip}"
                                 src="<c:out value='${img}'/>" alt="<c:out value='${s.title1}'/>" draggable="false">
                        </c:otherwise>
                    </c:choose>
                    <div class="hbn-ground"></div>
                </div>
            </div>

            <c:if test="${not empty s.badgeText}">
                <div class="hbn-badge" aria-hidden="true">
                    <svg viewBox="0 0 120 120">
                        <defs><path id="hbnR${s.id}" d="M60,60 m-47,0 a47,47 0 1,1 94,0 a47,47 0 1,1 -94,0"/></defs>
                        <circle class="disc" cx="60" cy="60" r="60"/>
                        <g class="ring"><text><textPath href="#hbnR${s.id}" textLength="292" lengthAdjust="spacing"><c:out value="${s.ringText}"/></textPath></text></g>
                        <path class="arr" d="M44 60h32M64 48l12 12-12 12"/>
                    </svg>
                </div>
            </c:if>

            <div class="hbn-text">
                <c:if test="${not empty s.tag}"><p class="hbn-tag"><c:out value="${s.tag}"/></p></c:if>
                <h2 class="hbn-title">
                    <span class="ln"><span style="--d:.55s"><c:out value="${s.title1}"/></span></span>
                    <c:if test="${not empty s.title2}">
                        <span class="ln"><span style="--d:.67s"><c:out value="${s.title2}"/></span></span>
                    </c:if>
                </h2>
                <c:if test="${not empty s.subtitle}"><p class="hbn-sub"><c:out value="${s.subtitle}"/></p></c:if>
                <c:if test="${not empty s.btn1Text or not empty s.btn2Text}">
                    <div class="hbn-cta">
                        <c:if test="${not empty s.btn1Text}">
                            <a href="<c:out value='${u1}'/>" class="hbn-btn"><c:out value="${s.btn1Text}"/></a>
                        </c:if>
                        <c:if test="${not empty s.btn2Text}">
                            <a href="<c:out value='${u2}'/>" class="hbn-btn line"><c:out value="${s.btn2Text}"/></a>
                        </c:if>
                    </div>
                </c:if>
            </div>
        </article>
    </c:forEach>

    <%-- ================= Lớp hiệu ứng + điều khiển ================= --%>
    <div class="hbn-wipe b"></div>
    <div class="hbn-wipe a"></div>
    <div class="hbn-grain"></div>

    <div class="hbn-ctrl">
        <div class="hbn-count" aria-hidden="true">
            <span class="hbn-num"><span class="hbn-num-col"><c:forEach var="n" items="${heroSlides}" varStatus="ns"><span>${ns.count}</span></c:forEach></span></span>
            <span>trên ${slideCount}</span>
        </div>

        <div class="hbn-right">
            <div class="hbn-tabs" role="tablist" aria-label="Chọn slide">
                <c:forEach var="s" items="${heroSlides}">
                    <button type="button" class="hbn-tab" role="tab" data-acc="${s.colorAccent}"><span><c:out value="${s.tabLabel}"/></span><i></i></button>
                </c:forEach>
            </div>
            <div class="hbn-arrows">
                <button type="button" class="hbn-arrow hbn-prev" aria-label="Slide trước">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M19 12H5M11 6l-6 6 6 6"/></svg>
                </button>
                <button type="button" class="hbn-arrow hbn-next" aria-label="Slide sau">
                    <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12h14M13 6l6 6-6 6"/></svg>
                </button>
            </div>
        </div>
    </div>

    <%-- Chữ chạy ở đáy: ít hơn 4 dòng thì lặp 4 lần cho đủ dài, còn lại lặp 2 lần (số lần luôn chẵn để chạy liền mạch) --%>
    <c:if test="${not empty heroTickers}">
        <c:set var="reps" value="${fn:length(heroTickers) lt 4 ? 4 : 2}"/>
        <div class="hbn-ticker" aria-hidden="true">
            <c:forEach begin="1" end="2">
                <div class="hbn-track">
                    <c:forEach begin="1" end="${reps}">
                        <c:forEach var="tk" items="${heroTickers}"><span><c:out value="${tk.content}"/></span></c:forEach>
                    </c:forEach>
                </div>
            </c:forEach>
        </div>
    </c:if>
</section>

<script src="${ctx}/static/assets/js/hero-banner.js"></script>
</c:if>
