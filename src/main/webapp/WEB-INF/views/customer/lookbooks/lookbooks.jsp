<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.fmt" prefix="fmt" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Bộ sưu tập" scope="request" />
<c:set var="activeMenu" value="lookbook" scope="request" />
<jsp:include page="/WEB-INF/views/layouts/header.jsp" />

<link rel="stylesheet" href="${ctx}/static/assets/css/customer/lookbook/lookbook-base.css?v=1">
<link rel="stylesheet" href="${ctx}/static/assets/css/customer/lookbook/lookbook-list.css?v=1">

<div class="lk-progress" id="lkProgress" aria-hidden="true"></div>

<section class="sec lb lk" id="lkRoot">

    <header class="lk-hero">
        <div class="lk-hero-main">
            <span class="lb-eyebrow">Lookbook</span>
            <h1 class="lb-title">Bộ sưu tập</h1>
        </div>
        <div class="lk-hero-side">
            <p>Những gợi ý phối đồ từ PolySneaker: chọn một bộ sưu tập để xem từng set đồ và các đôi giày đi kèm.</p>
            <c:if test="${not empty lookbooks}">
                <div class="lk-stat">
                    <b><fmt:formatNumber value="${fn:length(lookbooks)}" pattern="00" /></b>
                    <span>bộ sưu tập</span>
                </div>
            </c:if>
        </div>
    </header>

    <c:if test="${not empty lookbooks}">
        <div class="lk-marq-wrap" aria-hidden="true">
            <div class="lk-marq">
                <div class="lk-marq-track">
                    <span>Bộ sưu tập<i>✦</i></span><span>Phối đồ<i>✦</i></span><span>PolySneaker<i>✦</i></span><span>Mùa mới<i>✦</i></span>
                    <span>Bộ sưu tập<i>✦</i></span><span>Phối đồ<i>✦</i></span><span>PolySneaker<i>✦</i></span><span>Mùa mới<i>✦</i></span>
                </div>
                <div class="lk-marq-track">
                    <span>Bộ sưu tập<i>✦</i></span><span>Phối đồ<i>✦</i></span><span>PolySneaker<i>✦</i></span><span>Mùa mới<i>✦</i></span>
                    <span>Bộ sưu tập<i>✦</i></span><span>Phối đồ<i>✦</i></span><span>PolySneaker<i>✦</i></span><span>Mùa mới<i>✦</i></span>
                </div>
            </div>
        </div>
    </c:if>

    <c:choose>
        <c:when test="${not empty lookbooks}">
            <div class="lk-list">
                <c:forEach var="l" items="${lookbooks}" varStatus="st">

                    <c:set var="lsrc" value="" />
                    <c:if test="${not empty l.coverImageUrl}">
                        <c:choose>
                            <c:when test="${fn:startsWith(l.coverImageUrl, 'http')}">
                                <c:set var="lsrc" value="${l.coverImageUrl}" />
                            </c:when>
                            <c:when test="${fn:startsWith(l.coverImageUrl, '/')}">
                                <c:set var="lsrc" value="${ctx}${l.coverImageUrl}" />
                            </c:when>
                            <c:otherwise>
                                <c:set var="lsrc" value="${ctx}/static/assets/images/${l.coverImageUrl}" />
                            </c:otherwise>
                        </c:choose>
                    </c:if>

                    <article class="lk-row ${st.index % 2 == 1 ? 'rev' : ''}">

                        <a class="lk-media" href="${ctx}/lookbooks/${l.id}#lbdProducts" data-reveal
                           aria-label="Xem bộ sưu tập <c:out value='${l.title}'/>">
                            <div class="lk-clip">
                                <svg class="lk-ph" aria-hidden="true"><use href="#ic-shoe" /></svg>
                                <c:if test="${not empty lsrc}">
                                    <img src="<c:out value='${lsrc}'/>" alt="<c:out value='${l.title}'/>"
                                         loading="lazy" onerror="this.style.display='none'">
                                </c:if>
                                <span class="lk-shine" aria-hidden="true"></span>
                            </div>
                            <span class="lk-count">${l.photoCount} ảnh</span>
                        </a>

                        <div class="lk-text" data-reveal>
                            <span class="lk-no" aria-hidden="true"><fmt:formatNumber value="${st.count}" pattern="00" /></span>
                            <div class="lb-eyebrow">Lookbook</div>
                            <h2 class="lk-title">
                                <a href="${ctx}/lookbooks/${l.id}#lbdProducts"><c:out value="${l.title}" /></a>
                            </h2>
                            <c:if test="${not empty l.description}">
                                <p class="lk-desc"><c:out value="${l.description}" /></p>
                            </c:if>
                            <a class="lk-btn" href="${ctx}/lookbooks/${l.id}#lbdProducts" aria-label="Xem sản phẩm của bộ sưu tập">
                                <span>Xem bộ sưu tập</span>
                                <i>
                                    <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                         stroke-width="2.4" stroke-linecap="square" stroke-linejoin="miter" aria-hidden="true">
                                        <line x1="5" y1="12" x2="19" y2="12" />
                                        <polyline points="12 5 19 12 12 19" />
                                    </svg>
                                </i>
                            </a>
                        </div>
                    </article>
                </c:forEach>
            </div>
        </c:when>
        <c:otherwise>
            <div class="lk-empty">
                <b>Chưa có bộ sưu tập nào</b>
                Bạn quay lại sau nhé, các set đồ mới sẽ sớm được cập nhật.
            </div>
        </c:otherwise>
    </c:choose>
</section>

<script src="${ctx}/static/assets/js/lookbook/lookbook-list.js?v=1" defer></script>

<jsp:include page="/WEB-INF/views/layouts/footer.jsp" />
