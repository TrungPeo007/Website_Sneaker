<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.fmt" prefix="fmt" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" scope="request">
    <c:out value="${product.name}" /> - PolySneaker
</c:set>
<c:set var="activeMenu" value="" scope="request" />
<jsp:include page="/WEB-INF/views/layouts/header.jsp" />

<%-- Số ảnh trong thư viện --%>
<c:set var="galleryCount" value="${fn:length(gallery)}" />

<%-- Ảnh đầu tiên (ảnh đại diện) dùng cho khung ảnh lớn --%>
<c:set var="firstSrc" value="" />
<c:if test="${not empty gallery}">
    <c:set var="g0" value="${gallery[0]}" />
    <c:choose>
        <c:when test="${fn:startsWith(g0, 'http')}">
            <c:set var="firstSrc" value="${g0}" />
        </c:when>
        <c:when test="${fn:startsWith(g0, '/')}">
            <c:set var="firstSrc" value="${ctx}${g0}" />
        </c:when>
        <c:otherwise>
            <c:set var="firstSrc" value="${ctx}/static/assets/images/${g0}" />
        </c:otherwise>
    </c:choose>
</c:if>

<%-- CSS của trang chi tiết sản phẩm (toàn bộ style nằm trong file này) --%>
<link rel="stylesheet" href="${ctx}/static/assets/css/customer/product-detail.css">
<%-- CSS phần đánh giá sản phẩm --%>
<link rel="stylesheet" href="${ctx}/static/assets/css/customer/product-review.css">
<%-- CSS nhãn Bán chạy / Yêu thích --%>
<link rel="stylesheet" href="${ctx}/static/assets/css/customer/product-badge.css">

<section class="pd">

    <nav class="pd-crumb" aria-label="Điều hướng">
        <a href="${ctx}/">Trang chủ</a><span>/</span>
        <c:if test="${not empty product.category}">
            <span><c:out value="${product.category.name}" /></span><span>/</span>
        </c:if>
        <b><c:out value="${product.name}" /></b>
    </nav>

    <div class="pd-top">

        <%--===== Ảnh =====--%>
        <div class="pd-gallery ${galleryCount gt 1 ? '' : 'single'}">

            <c:if test="${galleryCount gt 1}">
                <div class="pd-thumbs-col">
                    <div class="pd-thumbs">
                        <button type="button" class="pd-arrow" id="pdPrev" aria-label="Ảnh trước">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                 stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                                <polyline points="18 15 12 9 6 15" />
                            </svg>
                        </button>
                        <div class="pd-thumb-list" id="pdThumbList">
                            <c:forEach var="g" items="${gallery}" varStatus="st">
                                <c:choose>
                                    <c:when test="${fn:startsWith(g, 'http')}">
                                        <c:set var="gsrc" value="${g}" />
                                    </c:when>
                                    <c:when test="${fn:startsWith(g, '/')}">
                                        <c:set var="gsrc" value="${ctx}${g}" />
                                    </c:when>
                                    <c:otherwise>
                                        <c:set var="gsrc" value="${ctx}/static/assets/images/${g}" />
                                    </c:otherwise>
                                </c:choose>
                                <button type="button" class="pd-thumb ${st.first ? 'on' : ''}"
                                        data-src="<c:out value='${gsrc}'/>" aria-label="Ảnh ${st.index + 1}">
                                    <img src="<c:out value='${gsrc}'/>" alt="" onerror="this.style.display='none'">
                                </button>
                            </c:forEach>
                        </div>
                        <button type="button" class="pd-arrow" id="pdNext" aria-label="Ảnh sau">
                            <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                                 stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                                <polyline points="6 9 12 15 18 9" />
                            </svg>
                        </button>
                    </div>
                </div>
            </c:if>

            <div class="pd-main ${empty firstSrc ? 'noimg' : ''}" id="pdMainBox">
                <span class="none">Chưa có ảnh sản phẩm</span>
                <c:if test="${not empty firstSrc}">
                    <img id="pdMain" src="<c:out value='${firstSrc}'/>" alt="<c:out value='${product.name}'/>"
                         draggable="false"
                         onerror="this.style.display='none'; this.parentNode.classList.add('noimg')">
                </c:if>

                <c:if test="${galleryCount gt 1}">
                    <button type="button" class="pd-nav prev" id="pdMainPrev" aria-label="Ảnh trước">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                             stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="15 18 9 12 15 6" />
                        </svg>
                    </button>
                    <button type="button" class="pd-nav next" id="pdMainNext" aria-label="Ảnh sau">
                        <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                             stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
                            <polyline points="9 18 15 12 9 6" />
                        </svg>
                    </button>
                    <span class="pd-count" id="pdCount">1 / ${galleryCount}</span>
                </c:if>

                <%-- Nhãn tự động: Bán chạy (xanh lá, góc trái) / Yêu thích (đỏ cam, góc phải).
                     Hai nhãn độc lập, đủ điều kiện cả hai thì hiện cả hai. --%>
                <c:if test="${product.bestSeller}">
                    <span class="ps-badge ps-badge--sell">Bán chạy</span>
                </c:if>
                <c:if test="${product.favorite}">
                    <span class="ps-badge ps-badge--love">Yêu thích</span>
                </c:if>
            </div>
        </div>

        <%--===== Thông tin + mua hàng =====--%>
        <div class="pd-info" id="pdInfo" data-id="${product.id}"
             data-name="<c:out value='${product.name}'/>"
             data-price="${product.salePrice}" data-image="<c:out value='${firstSrc}'/>">

            <h1 class="pd-title"><c:out value="${product.name}" /></h1>

            <div class="pd-sub">
                <div class="rate">
                    <span class="stars" style="--rate:${product.avgRating * 20}%">★★★★★</span>
                    <fmt:formatNumber value="${product.avgRating}" minFractionDigits="1" maxFractionDigits="1" />
                    <a href="#pdReviews" style="color:inherit;text-decoration:none">(${product.reviewCount} đánh giá)</a>
                </div>
            </div>

            <div class="pd-price-row">
                <span class="pd-price">
                    <fmt:formatNumber value="${product.salePrice}" type="number" groupingUsed="true" />₫
                </span>
                <span class="pd-vat">(Đã bao gồm VAT)</span>
            </div>

            <div class="pd-meta">
                <div><span>Mã sản phẩm</span><b>PS-<fmt:formatNumber value="${product.id}" pattern="0000" /></b></div>
                <c:if test="${not empty product.category}">
                    <div><span>Danh mục</span><b><c:out value="${product.category.name}" /></b></div>
                </c:if>
                <div><span>Đối tượng</span><b>${product.kids ? 'Trẻ em' : 'Người lớn'}</b></div>
                <div><span>Tình trạng</span>
                    <c:choose>
                        <c:when test="${totalStock gt 0}"><b class="ok">Còn hàng</b></c:when>
                        <c:otherwise><b class="out">Hết hàng</b></c:otherwise>
                    </c:choose>
                </div>
            </div>

            <div class="pd-label">Chọn size <small id="pdSizeSel">(chưa chọn)</small></div>
            <div class="pd-sizes" id="pdSizes">
                <c:forEach var="d" items="${sizes}">
                    <button type="button" class="pd-size"
                            data-size="<fmt:formatNumber value='${d.size}' pattern='#.#'/>"
                            data-stock="${d.stockQuantity}" ${d.stockQuantity le 0 ? 'disabled' : '' }>
                        <fmt:formatNumber value="${d.size}" pattern="#.#" />
                    </button>
                </c:forEach>
                <c:if test="${empty sizes}"><span class="pd-vat">Sản phẩm chưa có size.</span></c:if>
            </div>
            <div class="pd-stock" id="pdStock">Vui lòng chọn size để xem số lượng còn lại.</div>

            <div class="pd-buy">
                <div class="pd-qty">
                    <button type="button" id="pdMinus" aria-label="Giảm">−</button>
                    <input type="number" id="pdQty" value="1" min="1" max="99" inputmode="numeric"
                           aria-label="Số lượng">
                    <button type="button" id="pdPlus" aria-label="Tăng">+</button>
                </div>
                <button type="button" class="pd-add" id="pdAdd" ${totalStock le 0 ? 'disabled' : '' }>
                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                         stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                        <circle cx="9" cy="21" r="1" />
                        <circle cx="20" cy="21" r="1" />
                        <path d="M1 1h4l2.7 13.4a2 2 0 0 0 2 1.6h9.7a2 2 0 0 0 2-1.6L23 6H6" />
                    </svg>
                    <c:choose>
                        <c:when test="${totalStock le 0}">Hết hàng</c:when>
                        <c:otherwise>Thêm vào giỏ hàng</c:otherwise>
                    </c:choose>
                </button>
            </div>
            <div class="pd-msg" id="pdMsg" role="status"></div>

            <div class="pd-perks">
                <div class="pd-perk"><b>100% chính hãng</b>Kiểm định kỹ 2 lớp trước khi giao.</div>
                <div class="pd-perk"><b>Đổi trả 30 ngày</b>Hỗ trợ đổi size nhanh chóng.</div>
                <div class="pd-perk"><b>Giao nhanh 2 giờ</b>Đóng hộp 2 lớp chống va đập.</div>
            </div>
        </div>
    </div>

    <%--===== 01 Mô tả (phong cách tạp chí) =====--%>
    <section class="pd-story" id="pdDescSec">
        <span class="pd-story-ghost" id="pdGhost" aria-hidden="true">
            <c:out value="${not empty product.category ? product.category.name : 'Story'}" />
        </span>

        <header class="pd-story-side">
            <span class="pd-story-no">01</span>
            <h2>Mô tả<br>sản phẩm</h2>
            <span class="pd-story-tick"></span>
        </header>

        <div class="pd-story-main">
            <c:choose>
                <c:when test="${not empty description}">
                    <div class="pd-story-body" id="pdDescBody">
                        <p class="pd-lead" id="pdLead"></p>
                        <div class="pd-specs" id="pdSpecs"></div>
                        <div class="pd-paras" id="pdParas"></div>
                    </div>

                    <button type="button" class="pd-more" id="pdDescToggle" hidden>
                        <span class="pd-more-txt">Xem thêm</span>
                        <i class="pd-more-ico"></i>
                    </button>

                    <%-- Nội dung gốc, JS đọc rồi phân tách. Không có JS vẫn hiển thị --%>
                    <div class="pd-story-raw" id="pdDescRaw"><c:out value="${description}" /></div>
                </c:when>
                <c:otherwise>
                    <p class="pd-story-empty">Sản phẩm chưa có mô tả.</p>
                </c:otherwise>
            </c:choose>
        </div>
    </section>

    <%--===== 02 Chất liệu (thụt vào nhẹ) =====--%>
    <%-- Cần controller đưa biến "material" vào model. Trống thì ẩn cả mục. --%>
    <c:if test="${not empty material}">
        <section class="pd-story pd-story--inset" id="pdMatSec">
            <span class="pd-story-ghost" aria-hidden="true">Made</span>

            <header class="pd-story-side">
                <span class="pd-story-no">02</span>
                <h2>Chất liệu</h2>
                <span class="pd-story-tick"></span>
            </header>

            <div class="pd-story-main">
                <p class="pd3-material"><c:out value="${material}" /></p>
            </div>
        </section>
    </c:if>

    <%--===== 03 Thông số kỹ thuật (sát ngoài, cùng hàng với 01) =====--%>
    <%-- Cần controller đưa biến "specifications" vào model. Trống thì ẩn cả mục.
         Nếu sản phẩm không có chất liệu thì mục này tự đổi thành 02 và thụt vào. --%>
    <c:if test="${not empty specifications}">
        <section class="pd-story${empty material ? ' pd-story--inset' : ''}" id="pdSpecSec">
            <span class="pd-story-ghost" aria-hidden="true">Specs</span>

            <header class="pd-story-side">
                <span class="pd-story-no">${empty material ? '02' : '03'}</span>
                <h2>Thông số<br>kỹ thuật</h2>
                <span class="pd-story-tick"></span>
            </header>

            <div class="pd-story-main">
                <div class="pd3-specs" id="pd3Specs" hidden></div>
                <%-- Nội dung gốc, JS đọc rồi chia thành bảng. Không có JS vẫn hiển thị --%>
                <div class="pd3-raw" id="pd3Raw"><c:out value="${specifications}" /></div>
            </div>
        </section>
    </c:if>

    <%--===== Đánh giá sản phẩm =====--%>
    <%-- Dữ liệu lấy từ /api/reviews (ReviewApiController), vẽ bằng product-review.js.
         Ai cũng xem được; muốn gửi đánh giá phải đăng nhập. 1 tài khoản đánh giá nhiều lần được. --%>
    <section class="rv" id="pdReviews" data-ctx="${ctx}" data-product="${product.id}">

        <header class="rv-head">
            <span class="rv-eyebrow">Phản hồi khách hàng</span>
            <h2 id="rvHeading" tabindex="-1">Đánh giá sản phẩm</h2>
        </header>

        <div class="rv-body">

            <%-- Cột trái: điểm trung bình + thanh phân bố theo sao (bấm để lọc) --%>
            <aside class="rv-side">
                <div class="rv-score"><b id="rvAvg">0.0</b><span>/ 5</span></div>
                <span class="rv-stars rv-stars--lg" id="rvAvgStars" aria-hidden="true">★★★★★</span>
                <div class="rv-total" id="rvTotal">Chưa có đánh giá</div>
                <div class="rv-dist" id="rvDist"></div>
            </aside>

            <%-- Cột phải: form gửi đánh giá + danh sách --%>
            <div class="rv-main">

                <form class="rv-form" id="rvForm" novalidate>
                    <div class="rv-form-title" id="rvFormTitle">Viết đánh giá của bạn</div>

                    <div class="rv-pick" id="rvPick" role="radiogroup" aria-label="Chọn số sao">
                        <button type="button" class="rv-pick-star" data-v="1" role="radio" aria-checked="false" aria-label="1 sao">★</button>
                        <button type="button" class="rv-pick-star" data-v="2" role="radio" aria-checked="false" aria-label="2 sao">★</button>
                        <button type="button" class="rv-pick-star" data-v="3" role="radio" aria-checked="false" aria-label="3 sao">★</button>
                        <button type="button" class="rv-pick-star" data-v="4" role="radio" aria-checked="false" aria-label="4 sao">★</button>
                        <button type="button" class="rv-pick-star" data-v="5" role="radio" aria-checked="false" aria-label="5 sao">★</button>
                        <span class="rv-pick-text" id="rvPickText">Chọn số sao</span>
                    </div>

                    <textarea id="rvComment" maxlength="1000" rows="4"
                              placeholder="Chia sẻ cảm nhận của bạn về sản phẩm (không bắt buộc)"
                              aria-label="Bình luận"></textarea>

                    <div class="rv-form-foot">
                        <span class="rv-count" id="rvCount">0/1000</span>
                        <span class="rv-form-msg" id="rvFormMsg" role="status"></span>
                        <div class="rv-form-btns">
                            <button type="submit" class="rv-btn" id="rvSubmit">Gửi đánh giá</button>
                        </div>
                    </div>
                </form>

                <div class="rv-notice" id="rvNotice" hidden>
                    Chỉ tài khoản khách hàng mới đánh giá được sản phẩm.
                </div>

                <div class="rv-note" id="rvFilterNote" hidden></div>
                <div class="rv-list" id="rvList"></div>
                <button type="button" class="rv-btn rv-btn--line rv-more" id="rvMore" hidden>Xem thêm đánh giá</button>
            </div>
        </div>
    </section>

    <%--===== Gợi ý =====--%>
    <c:if test="${not empty related}">
        <div class="pd-sec">
            <h2>Có thể bạn cũng thích</h2>
            <div class="p-grid">
                <c:forEach var="p" items="${related}">
                    <article class="p-card" data-href="${ctx}/products/${p.id}" style="cursor:pointer">
                        <div class="p-media">
                            <svg class="ph"><use href="#ic-shoe" /></svg>
                            <c:if test="${not empty p.mainImageUrl}">
                                <c:choose>
                                    <c:when test="${fn:startsWith(p.mainImageUrl, 'http')}">
                                        <c:set var="img" value="${p.mainImageUrl}" />
                                    </c:when>
                                    <c:when test="${fn:startsWith(p.mainImageUrl, '/')}">
                                        <c:set var="img" value="${ctx}${p.mainImageUrl}" />
                                    </c:when>
                                    <c:otherwise>
                                        <c:set var="img" value="${ctx}/static/assets/images/${p.mainImageUrl}" />
                                    </c:otherwise>
                                </c:choose>
                                <img src="<c:out value='${img}'/>" alt="<c:out value='${p.name}'/>"
                                     onerror="this.style.display='none'">
                            </c:if>
                            <c:if test="${p.bestSeller}">
                                <span class="ps-badge ps-badge--sell">Bán chạy</span>
                            </c:if>
                            <c:if test="${p.favorite}">
                                <span class="ps-badge ps-badge--love">Yêu thích</span>
                            </c:if>
                        </div>
                        <div class="p-body">
                            <div class="p-brand"><c:out value="${p.category.name}" /></div>
                            <div class="p-name">
                                <a href="${ctx}/products/${p.id}" style="color:inherit;text-decoration:none">
                                    <c:out value="${p.name}" />
                                </a>
                            </div>
                            <div class="rate">
                                <span class="stars" style="--rate:${p.avgRating * 20}%">★★★★★</span>
                                <fmt:formatNumber value="${p.avgRating}" minFractionDigits="1" maxFractionDigits="1" />
                                (${p.reviewCount})
                            </div>
                            <div class="p-foot">
                                <div>
                                    <div class="price">
                                        <fmt:formatNumber value="${p.salePrice}" type="number" groupingUsed="true" />₫
                                    </div>
                                </div>
                            </div>
                        </div>
                    </article>
                </c:forEach>
            </div>
        </div>
    </c:if>
</section>

<%-- Popup "Bạn cần đăng nhập" (khách chưa đăng nhập bấm đánh giá).
     Đặt ngoài các khung có hiệu ứng để position: fixed luôn phủ cả màn hình. --%>
<div class="rv-modal" id="rvModal" hidden role="dialog" aria-modal="true" aria-labelledby="rvModalTitle">
    <div class="rv-modal-box">
        <button type="button" class="rv-modal-x" data-rv-close aria-label="Đóng">×</button>
        <span class="rv-modal-mark" aria-hidden="true">★</span>
        <h3 id="rvModalTitle">Bạn cần đăng nhập</h3>
        <p>Hãy đăng nhập tài khoản khách hàng để gửi đánh giá cho sản phẩm này.</p>
        <div class="rv-modal-actions">
            <a class="rv-btn" id="rvLoginLink"
               href="${ctx}/login?redirect=${ctx}/products/${product.id}%23pdReviews">Đăng nhập</a>
            <button type="button" class="rv-btn rv-btn--line" data-rv-close>Để sau</button>
        </div>
        <div class="rv-modal-foot">Chưa có tài khoản? <a href="${ctx}/register">Đăng ký</a></div>
    </div>
</div>

<div class="pd-toast" id="pdToast" role="status"></div>

<%-- JS của trang chi tiết sản phẩm (phải nằm sau phần HTML ở trên) --%>
<script src="${ctx}/static/assets/js/product-detail.js"></script>
<%-- JS phần đánh giá sản phẩm --%>
<script src="${ctx}/static/assets/js/product-review.js"></script>
<script src="${ctx}/static/assets/js/cart-drawer.js"></script>
<%-- Chia "Thông số kỹ thuật" thành bảng: mỗi dòng "Tên: giá trị" là một hàng --%>
<script>
    (function () {
        var raw = document.getElementById('pd3Raw');
        var box = document.getElementById('pd3Specs');
        if (!raw || !box) return;

        var lines = raw.textContent.split(/\r?\n/).map(function (s) { return s.trim(); })
                                   .filter(function (s) { return s.length > 0; });
        if (!lines.length) return;

        lines.forEach(function (line) {
            var row = document.createElement('div');
            row.className = 'pd3-row';
            var i = line.indexOf(':');

            if (i > 0 && i < line.length - 1) {
                var k = document.createElement('span');
                k.className = 'pd3-key';
                k.textContent = line.slice(0, i).trim();
                var dots = document.createElement('span');
                dots.className = 'pd3-dots';
                var v = document.createElement('span');
                v.className = 'pd3-val';
                v.textContent = line.slice(i + 1).trim();
                row.appendChild(k);
                row.appendChild(dots);
                row.appendChild(v);
            } else {
                row.classList.add('full');
                row.textContent = line;
            }
            box.appendChild(row);
        });

        box.hidden = false;
        raw.hidden = true;
    })();
</script>

<jsp:include page="/WEB-INF/views/layouts/footer.jsp" />