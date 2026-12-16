<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.fmt" prefix="fmt" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" scope="request"><c:out value="${lookbook.title}" /> - Bộ sưu tập - PolySneaker</c:set>
<c:set var="activeMenu" value="lookbook" scope="request" />
<jsp:include page="/WEB-INF/views/layouts/header.jsp" />

<link rel="stylesheet" href="${ctx}/static/assets/css/customer/lookbook/lookbook-base.css?v=1">
<link rel="stylesheet" href="${ctx}/static/assets/css/customer/lookbook/lookbook-detail.css?v=1">

<%-- Ảnh bìa cho hero (nếu bộ sưu tập có coverImageUrl) --%>
<c:set var="hsrc" value="" />
<c:if test="${not empty lookbook.coverImageUrl}">
    <c:choose>
        <c:when test="${fn:startsWith(lookbook.coverImageUrl, 'http')}">
            <c:set var="hsrc" value="${lookbook.coverImageUrl}" />
        </c:when>
        <c:when test="${fn:startsWith(lookbook.coverImageUrl, '/')}">
            <c:set var="hsrc" value="${ctx}${lookbook.coverImageUrl}" />
        </c:when>
        <c:otherwise>
            <c:set var="hsrc" value="${ctx}/static/assets/images/${lookbook.coverImageUrl}" />
        </c:otherwise>
    </c:choose>
</c:if>

<section class="sec lb lbd" id="lbdRoot">

    <header class="lbd-hero">
        <c:if test="${not empty hsrc}">
            <div class="lbd-hero-bg" aria-hidden="true">
                <img src="<c:out value='${hsrc}'/>" alt="" onerror="this.style.display='none'">
            </div>
        </c:if>

        <nav class="lbd-crumb" aria-label="Điều hướng">
            <a href="${ctx}/">Trang chủ</a><span>/</span>
            <a href="${ctx}/lookbooks">Bộ sưu tập</a><span>/</span>
            <b><c:out value="${lookbook.title}" /></b>
        </nav>

        <div class="lbd-hero-body">
            <span class="lb-eyebrow">Bộ sưu tập</span>
            <h1 class="lb-title"><c:out value="${lookbook.title}" /></h1>
            <c:if test="${not empty lookbook.description}">
                <p><c:out value="${lookbook.description}" /></p>
            </c:if>
            <div class="lbd-tags">
                <c:if test="${not empty products}">
                    <a class="lb-tag" href="#lbdProducts">${fn:length(products)} sản phẩm</a>
                </c:if>
                <c:if test="${lookbook.photoCount gt 0}">
                    <a class="lb-tag" href="#lbdPhotos">${lookbook.photoCount} ảnh</a>
                </c:if>
            </div>
        </div>
    </header>

    <%-- Thanh tab dính khi cuộn --%>
    <c:if test="${not empty products or not empty photos}">
        <nav class="lbd-tabs" aria-label="Các phần của bộ sưu tập">
            <c:if test="${not empty products}">
                <a class="lbd-tab" href="#lbdProducts">Sản phẩm <em>${fn:length(products)}</em></a>
            </c:if>
            <c:if test="${not empty photos}">
                <a class="lbd-tab" href="#lbdPhotos">Ảnh phối đồ <em>${fn:length(photos)}</em></a>
            </c:if>
        </nav>
    </c:if>

    <%-- ===== SẢN PHẨM THUỘC BỘ SƯU TẬP ===== --%>
    <c:if test="${not empty products}">
        <div class="lbd-block" id="lbdProducts">
            <div class="lbd-head">
                <h2>Sản phẩm trong bộ sưu tập</h2>
                <span>${fn:length(products)} sản phẩm</span>
            </div>

            <div class="lbp-grid">
                <c:forEach var="pr" items="${products}" varStatus="ps">
                    <c:set var="prc" value="" />
                    <c:if test="${not empty pr.mainImageUrl}">
                        <c:choose>
                            <c:when test="${fn:startsWith(pr.mainImageUrl, 'http')}">
                                <c:set var="prc" value="${pr.mainImageUrl}" />
                            </c:when>
                            <c:when test="${fn:startsWith(pr.mainImageUrl, '/')}">
                                <c:set var="prc" value="${ctx}${pr.mainImageUrl}" />
                            </c:when>
                            <c:otherwise>
                                <c:set var="prc" value="${ctx}/static/assets/images/${pr.mainImageUrl}" />
                            </c:otherwise>
                        </c:choose>
                    </c:if>

                    <article class="lbp" data-reveal style="--d: ${(ps.index % 4) * 0.08}s">
                        <a class="lbp-img" href="${ctx}/products/${pr.productId}"
                           aria-label="Xem <c:out value='${pr.productName}'/>">
                            <c:if test="${not empty prc}">
                                <img src="<c:out value='${prc}'/>" alt="<c:out value='${pr.productName}'/>"
                                     loading="lazy" onerror="this.style.display='none'">
                            </c:if>
                            <span class="lbp-badges">
                                <c:if test="${not empty pr.badge}"><span class="lbp-badge"><c:out value="${pr.badge}" /></span></c:if>
                                <c:if test="${pr.discountPercent gt 0}"><span class="lbp-sale">-${pr.discountPercent}%</span></c:if>
                            </span>
                            <span class="lbp-cta">Xem sản phẩm <span aria-hidden="true">→</span></span>
                        </a>
                        <div class="lbp-body">
                            <h3 class="lbp-name">
                                <a href="${ctx}/products/${pr.productId}"><c:out value="${pr.productName}" /></a>
                            </h3>
                            <div class="lbp-price">
                                <b><fmt:formatNumber value="${pr.salePrice}" type="number" groupingUsed="true" />₫</b>
                                <c:if test="${pr.originalPrice gt pr.salePrice}">
                                    <s><fmt:formatNumber value="${pr.originalPrice}" type="number" groupingUsed="true" />₫</s>
                                </c:if>
                            </div>
                        </div>
                    </article>
                </c:forEach>
            </div>
        </div>
    </c:if>

    <%-- ===== ẢNH PHỐI ĐỒ ===== --%>
    <div class="lbd-block" id="lbdPhotos">
        <c:if test="${not empty photos}">
            <div class="lbd-head">
                <h2>Ảnh phối đồ</h2>
                <span>${fn:length(photos)} ảnh</span>
            </div>
        </c:if>

        <c:choose>
            <c:when test="${not empty photos}">
                <div class="lbd-grid">
                    <c:forEach var="ph" items="${photos}" varStatus="st">
                        <c:choose>
                            <c:when test="${fn:startsWith(ph.imageUrl, 'http')}">
                                <c:set var="psrc" value="${ph.imageUrl}" />
                            </c:when>
                            <c:when test="${fn:startsWith(ph.imageUrl, '/')}">
                                <c:set var="psrc" value="${ctx}${ph.imageUrl}" />
                            </c:when>
                            <c:otherwise>
                                <c:set var="psrc" value="${ctx}/static/assets/images/${ph.imageUrl}" />
                            </c:otherwise>
                        </c:choose>

                        <figure class="lbd-item" data-reveal>
                            <button type="button" class="lbd-pic" data-i="${st.index}"
                                    data-src="<c:out value='${psrc}'/>"
                                    data-cap="<c:out value='${ph.caption}'/>"
                                    aria-label="Xem ảnh ${st.index + 1}">
                                <img src="<c:out value='${psrc}'/>" alt="<c:out value='${ph.caption}'/>" loading="lazy"
                                     onerror="this.closest('.lbd-item').style.display='none'">
                            </button>

                            <c:if test="${not empty ph.caption}">
                                <figcaption class="lbd-cap"><c:out value="${ph.caption}" /></figcaption>
                            </c:if>

                            <c:if test="${ph.hasProduct}">
                                <a class="lbd-prod" href="${ctx}/products/${ph.productId}">
                                    <span class="lbd-prod-name"><c:out value="${ph.productName}" /></span>
                                    <span class="lbd-prod-price">
                                        <fmt:formatNumber value="${ph.salePrice}" type="number" groupingUsed="true" />₫
                                        <c:if test="${ph.discountPercent gt 0}"><s>-${ph.discountPercent}%</s></c:if>
                                    </span>
                                    <span class="lbd-prod-go">Xem sản phẩm →</span>
                                </a>
                            </c:if>
                        </figure>
                    </c:forEach>
                </div>
            </c:when>
            <c:when test="${empty products}">
                <p class="lbd-empty">Bộ sưu tập này chưa có ảnh hay sản phẩm nào.</p>
            </c:when>
        </c:choose>
    </div>

    <c:if test="${not empty others}">
        <div class="lbd-more">
            <h2>Bộ sưu tập khác</h2>
            <div class="lbd-chips">
                <c:forEach var="o" items="${others}">
                    <a class="lbd-chip" href="${ctx}/lookbooks/${o.id}">
                        <span><c:out value="${o.title}" /></span><i aria-hidden="true">→</i>
                    </a>
                </c:forEach>
            </div>
        </div>
    </c:if>
</section>

<%-- Xem ảnh lớn --%>
<div class="lbd-box" id="lbdBox" role="dialog" aria-modal="true" aria-label="Xem ảnh">
    <div class="lbd-count" aria-live="polite"><b id="lbdCur">1</b> / <span id="lbdTot">1</span></div>
    <button type="button" class="lbd-x" id="lbdClose" aria-label="Đóng">×</button>
    <button type="button" class="lbd-nav prev" id="lbdPrev" aria-label="Ảnh trước">‹</button>
    <figure>
        <img id="lbdImg" alt="">
        <figcaption id="lbdCap"></figcaption>
    </figure>
    <button type="button" class="lbd-nav next" id="lbdNext" aria-label="Ảnh sau">›</button>
</div>

<script src="${ctx}/static/assets/js/lookbook/lookbook-detail.js?v=1" defer></script>

<jsp:include page="/WEB-INF/views/layouts/footer.jsp" />
