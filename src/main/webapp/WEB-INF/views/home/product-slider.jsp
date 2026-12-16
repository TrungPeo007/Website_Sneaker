<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.fmt" prefix="fmt" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%-- ===== SLIDESHOW SẢN PHẨM DÙNG CHUNG (Giày Người Lớn / Giày Trẻ Em) =====
     Trang gọi phải đặt trước (scope="request"):
       sliderItems   : danh sách Product cần hiện
       sliderId      : id của <section> (VD: flash, kids)
       sliderEyebrow : dòng chữ nhỏ phía trên tiêu đề
       sliderTitle   : tiêu đề mục
       sliderLink    : link "Xem tất cả"
     Danh sách rỗng thì ẩn cả mục.
     CSS: /static/assets/css/customer/product-slider.css và product-badge.css (nhãn Bán chạy / Yêu thích)
     JS : /static/assets/js/product-slider.js (tự dựng mọi .ns trong trang, chỉ cần nạp 1 lần) --%>

<c:if test="${not empty sliderItems}">
<link rel="stylesheet" href="${ctx}/static/assets/css/customer/product-slider.css">
<link rel="stylesheet" href="${ctx}/static/assets/css/customer/product-badge.css">

<section class="sec" id="${sliderId}">
    <div class="sec-head">
        <div>
            <div class="eyebrow"><c:out value="${sliderEyebrow}"/></div>
            <h2 class="sec-title"><c:out value="${sliderTitle}"/></h2>
        </div>
        <a href="${sliderLink}" class="text-link">Xem tất cả <svg width="14" height="14"><use href="#ic-arrow"/></svg></a>
    </div>

    <div class="ns">
        <button type="button" class="ns-btn prev" aria-label="Sản phẩm trước" hidden>
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                 stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><polyline points="15 18 9 12 15 6"/></svg>
        </button>

        <div class="ns-viewport">
            <div class="ns-track">
                <c:forEach var="p" items="${sliderItems}">
                    <%-- Bấm vào thẻ (hoặc tên sản phẩm) để xem chi tiết: /products/{id} --%>
                    <article class="p-card" data-href="${ctx}/products/${p.id}" style="cursor:pointer">
                        <div class="p-media">
                            <svg class="ph"><use href="#ic-shoe"/></svg>

                            <c:if test="${not empty p.mainImageUrl}">
                                <c:choose>
                                    <c:when test="${fn:startsWith(p.mainImageUrl, 'http')}">
                                        <c:set var="img" value="${p.mainImageUrl}"/>
                                    </c:when>
                                    <c:when test="${fn:startsWith(p.mainImageUrl, '/')}">
                                        <c:set var="img" value="${ctx}${p.mainImageUrl}"/>
                                    </c:when>
                                    <c:otherwise>
                                        <c:set var="img" value="${ctx}/static/assets/images/${p.mainImageUrl}"/>
                                    </c:otherwise>
                                </c:choose>
                                <img src="<c:out value='${img}'/>" alt="<c:out value='${p.name}'/>"
                                     draggable="false" onerror="this.style.display='none'">
                            </c:if>

                            <%-- Nhãn tự động: Bán chạy (xanh lá, góc trái) / Yêu thích (đỏ cam, góc phải).
                                 Hai nhãn độc lập, đủ điều kiện cả hai thì hiện cả hai. --%>
                            <c:if test="${p.bestSeller}">
                                <span class="ps-badge ps-badge--sell">Bán chạy</span>
                            </c:if>
                            <c:if test="${p.favorite}">
                                <span class="ps-badge ps-badge--love">Yêu thích</span>
                            </c:if>

                            <button class="heart" type="button" aria-label="Yêu thích"><svg width="18" height="18"><use href="#ic-heart"/></svg></button>
                        </div>
                        <div class="p-body">
                            <div class="p-brand"><c:out value="${p.category.name}"/></div>
                            <div class="p-name"><a href="${ctx}/products/${p.id}" style="color:inherit;text-decoration:none"><c:out value="${p.name}"/></a></div>
                            <div class="rate">
                                <span class="stars" style="--rate:${p.avgRating * 20}%">★★★★★</span>
                                <fmt:formatNumber value="${p.avgRating}" minFractionDigits="1" maxFractionDigits="1"/> (${p.reviewCount})
                            </div>
                            <div class="p-foot">
                                <div class="price"><fmt:formatNumber value="${p.salePrice}" type="number" groupingUsed="true"/>₫</div>
                            </div>
                        </div>
                    </article>
                </c:forEach>
            </div>
        </div>

        <button type="button" class="ns-btn next" aria-label="Sản phẩm sau" hidden>
            <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                 stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round"><polyline points="9 18 15 12 9 6"/></svg>
        </button>
    </div>
</section>
</c:if>