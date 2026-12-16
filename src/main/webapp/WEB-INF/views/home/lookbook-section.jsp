<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
    <%@ taglib uri="jakarta.tags.core" prefix="c" %>
        <%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
            <c:set var="ctx" value="${pageContext.request.contextPath}" />

            <%-- LOOKBOOK: ảnh lớn bên trái (lật trang) + mô tả bên phải (đi theo ảnh), có nút Prev / Next Dữ liệu:
                model "lookbooks" do controller trang chủ truyền sang CSS: /static/assets/css/customer/lookbook.css JS:
                /static/assets/js/lookbook.js --%>
                <c:if test="${not empty lookbooks}">
                    <c:set var="lbTotal" value="${fn:length(lookbooks)}" />
                    <section class="sec" id="lookbook">
                        <div class="sec-head">
                            <div>
                                <div class="eyebrow">Phong cách thường nhật</div>
                                <h2 class="sec-title">LookBook: Sắc Màu Phố Á Đông</h2>
                            </div>
                            <a href="${ctx}/lookbooks" class="pill-link">Khám Phá Tất Cả LookBook <svg width="14"
                                    height="14">
                                    <use href="#ic-arrow" />
                                </svg></a>
                        </div>

                        <div class="lbf" data-lbf>

                            <%--=====Trái: các trang ảnh xếp chồng, lật sang trái khi bấm Next=====--%>
                                <div class="lbf-stage">
                                    <c:forEach var="l" items="${lookbooks}" varStatus="st">

                                        <%-- Đường dẫn ảnh bìa: http... dùng nguyên; bắt đầu bằng / thì thêm ctx; còn
                                            lại coi là tên file --%>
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
                                                        <c:set var="lsrc"
                                                            value="${ctx}/static/assets/images/${l.coverImageUrl}" />
                                                    </c:otherwise>
                                                </c:choose>
                                            </c:if>

                                            <%-- Nền dự phòng (hiện khi chưa có ảnh bìa) --%>
                                                <c:choose>
                                                    <c:when test="${st.index % 3 == 0}">
                                                        <c:set var="lg"
                                                            value="linear-gradient(160deg, #D9A173, #7A4A2A)" />
                                                    </c:when>
                                                    <c:when test="${st.index % 3 == 1}">
                                                        <c:set var="lg"
                                                            value="linear-gradient(160deg, #EBA77E, #4A3030)" />
                                                    </c:when>
                                                    <c:otherwise>
                                                        <c:set var="lg"
                                                            value="linear-gradient(160deg, #DDA85E, #2E1B10)" />
                                                    </c:otherwise>
                                                </c:choose>

                                                <c:set var="lz" value="${st.first ? 100 : 50 - st.index}" />
                                                <a href="${ctx}/lookbooks/${l.id}#lbdProducts"
                                                    class="lbf-page ${st.first ? 'is-active' : 'is-next'}"
                                                    style="--g: ${lg}; --z: ${lz};" ${st.first ? '' : 'tabindex="-1"' }
                                                    aria-label="Xem bộ sưu tập <c:out value='${l.title}'/>">
                                                    <c:if test="${not empty lsrc}">
                                                        <img src="<c:out value='${lsrc}'/>"
                                                            alt="<c:out value='${l.title}'/>" ${st.first ? ''
                                                            : 'loading="lazy"' } onerror="this.style.display='none'">
                                                    </c:if>
                                                    <span class="lbf-ghost" aria-hidden="true">
                                                        <c:if test="${st.count lt 10}">0</c:if>${st.count}
                                                    </span>
                                                    <span class="lbf-badge">
                                                        <c:choose>
                                                            <c:when test="${l.photoCount gt 0}">${l.photoCount} ảnh phối
                                                                đồ</c:when>
                                                            <c:otherwise>Bộ sưu tập mới</c:otherwise>
                                                        </c:choose>
                                                    </span>
                                                </a>
                                    </c:forEach>
                                </div>

                                <%--=====Phải: mô tả (đổi theo ảnh) + nút điều khiển=====--%>
                                    <div class="lbf-side">
                                        <div class="lbf-panels">
                                            <c:forEach var="l" items="${lookbooks}" varStatus="st">
                                                <div class="lbf-panel ${st.first ? 'is-active' : 'is-after'}">
                                                    <span class="lbf-no">
                                                        <c:if test="${st.count lt 10}">0</c:if>${st.count}
                                                    </span>
                                                    <span class="lbf-meta">
                                                        <c:choose>
                                                            <c:when test="${l.photoCount gt 0}">${l.photoCount} ảnh phối
                                                                đồ</c:when>
                                                            <c:otherwise>Bộ sưu tập mới</c:otherwise>
                                                        </c:choose>
                                                    </span>
                                                    <h3 class="lbf-title">
                                                        <c:out value="${l.title}" />
                                                    </h3>
                                                    <c:if test="${not empty l.description}">
                                                        <p class="lbf-teaser">
                                                            <c:out value="${l.description}" />
                                                        </p>
                                                    </c:if>
                                                    <a href="${ctx}/lookbooks/${l.id}#lbdProducts" class="lbf-go"
                                                        ${st.first ? '' : 'tabindex="-1"' }>Khám phá bộ sưu tập <svg
                                                            width="14" height="14">
                                                            <use href="#ic-arrow" />
                                                        </svg></a>
                                                </div>
                                            </c:forEach>
                                        </div>

                                        <div class="lbf-ctrl">
                                            <div class="lbf-btns">
                                                <button type="button" class="lbf-btn lbf-prev"
                                                    aria-label="Bộ sưu tập trước">
                                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none"
                                                        stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                                        stroke-linejoin="round">
                                                        <path d="M19 12H5M11 18l-6-6 6-6" />
                                                    </svg>
                                                </button>
                                                <button type="button" class="lbf-btn lbf-next"
                                                    aria-label="Bộ sưu tập kế tiếp">
                                                    <svg width="20" height="20" viewBox="0 0 24 24" fill="none"
                                                        stroke="currentColor" stroke-width="2" stroke-linecap="round"
                                                        stroke-linejoin="round">
                                                        <path d="M5 12h14M13 6l6 6-6 6" />
                                                    </svg>
                                                </button>
                                            </div>

                                            <div class="lbf-prog" role="tablist" aria-label="Chọn bộ sưu tập">
                                                <c:forEach var="l" items="${lookbooks}" varStatus="st">
                                                    <button type="button" class="lbf-seg ${st.first ? 'is-on' : ''}"
                                                        aria-label="Bộ sưu tập ${st.count}"></button>
                                                </c:forEach>
                                            </div>

                                            <span class="lbf-count"><b class="lbf-now">01</b> / <c:if
                                                    test="${lbTotal lt 10}">0</c:if>${lbTotal}</span>
                                        </div>
                                    </div>
                        </div>
                    </section>
                </c:if>