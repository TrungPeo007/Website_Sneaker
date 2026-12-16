<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="pageTitle" value="Quản lý Banner" scope="request"/>
<c:set var="adminMenu" value="banners" scope="request"/>
<jsp:include page="/WEB-INF/views/layouts/admin-header.jsp"/>
<link rel="stylesheet" href="${ctx}/static/assets/css/admin/banners/admin-banners.css">

<%--
    ADMIN > BANNER : danh sách slide của slideshow + các dòng chữ chạy ở đáy
    File: /WEB-INF/views/admin/banners/banners.jsp  (view name: admin/banners/banners)
--%>
<div class="bn-page">

    <div class="bn-head">
        <div>
            <h1>Quản lý banner</h1>
            <p>Chỉnh slideshow ở đầu trang chủ và dòng chữ chạy ở đáy banner. Lưu xong là trang chủ đổi ngay.</p>
        </div>
        <a href="${ctx}/" target="_blank" rel="noopener" class="bn-btn">Xem trang chủ</a>
    </div>

    <c:if test="${not empty success}"><div class="bn-alert ok"><c:out value="${success}"/></div></c:if>
    <c:if test="${not empty error}"><div class="bn-alert err"><c:out value="${error}"/></div></c:if>

    <%-- ===================== SLIDESHOW ===================== --%>
    <section class="bn-card">
        <div class="bn-card-head">
            <div>
                <h2>Slideshow trang chủ</h2>
                <small>Slide hiển thị theo thứ tự từ trên xuống. Slide đang tắt sẽ không hiện ra ngoài.</small>
            </div>
            <a href="${ctx}/admin/banners/slides/new" class="bn-btn primary">+ Thêm slide</a>
        </div>

        <c:choose>
            <c:when test="${empty slides}">
                <div class="bn-empty">Chưa có slide nào. Trang chủ sẽ không hiện slideshow cho tới khi anh thêm slide.</div>
            </c:when>
            <c:otherwise>
                <div class="bn-table-wrap">
                    <table class="bn-table">
                        <thead>
                        <tr>
                            <th>Thứ tự</th>
                            <th>Ảnh</th>
                            <th>Nội dung</th>
                            <th>Màu</th>
                            <th>Trạng thái</th>
                            <th></th>
                        </tr>
                        </thead>
                        <tbody>
                        <c:forEach var="s" items="${slides}" varStatus="st">
                            <c:choose>
                                <c:when test="${fn:startsWith(s.imageUrl, 'http')}"><c:set var="img" value="${s.imageUrl}"/></c:when>
                                <c:when test="${fn:startsWith(s.imageUrl, '/')}"><c:set var="img" value="${ctx}${s.imageUrl}"/></c:when>
                                <c:otherwise><c:set var="img" value="${ctx}/static/assets/images/${s.imageUrl}"/></c:otherwise>
                            </c:choose>
                            <tr class="${s.active ? '' : 'off'}">
                                <td class="keep">
                                    <div class="bn-order">
                                        <form method="post" action="${ctx}/admin/banners/slides/${s.id}/move">
                                            <input type="hidden" name="dir" value="-1">
                                            <button type="submit" class="bn-arrow" aria-label="Đưa lên" ${st.first ? 'disabled' : ''}>▲</button>
                                        </form>
                                        <b>${st.count}</b>
                                        <form method="post" action="${ctx}/admin/banners/slides/${s.id}/move">
                                            <input type="hidden" name="dir" value="1">
                                            <button type="submit" class="bn-arrow" aria-label="Đưa xuống" ${st.last ? 'disabled' : ''}>▼</button>
                                        </form>
                                    </div>
                                </td>
                                <td>
                                    <div class="bn-thumb" data-c1="${s.colorDark}" data-c2="${s.colorLight}">
                                        <c:choose>
                                            <c:when test="${s.imageVideo}">
                                                <video src="<c:out value='${img}'/>#t=0.1" muted playsinline preload="metadata"></video>
                                            </c:when>
                                            <c:otherwise>
                                                <img src="<c:out value='${img}'/>" alt="" loading="lazy" onerror="this.style.display='none'">
                                            </c:otherwise>
                                        </c:choose>
                                    </div>
                                </td>
                                <td>
                                    <div class="bn-title">
                                        <b><c:out value="${s.title1}"/> <c:out value="${s.title2}"/></b>
                                        <span>Tab: <c:out value="${s.tabLabel}"/>
                                            <c:if test="${s.imageVideo}"> · Video tự chạy</c:if>
                                            <c:if test="${not s.imageVideo and fn:endsWith(fn:toLowerCase(s.imageUrl), '.gif')}"> · Ảnh động GIF</c:if>
                                            <c:if test="${s.bgVideo}"> · Video nền</c:if>
                                            <c:if test="${not empty s.btn1Text}"> · Nút: <c:out value="${s.btn1Text}"/></c:if>
                                        </span>
                                    </div>
                                </td>
                                <td>
                                    <div class="bn-swatches">
                                        <i data-bg="${s.colorDark}"></i>
                                        <i data-bg="${s.colorLight}"></i>
                                        <i data-bg="${s.colorAccent}"></i>
                                    </div>
                                </td>
                                <td class="keep">
                                    <form method="post" action="${ctx}/admin/banners/slides/${s.id}/toggle" style="margin:0">
                                        <button type="submit" class="bn-pill ${s.active ? '' : 'off'}" style="cursor:pointer" title="Bấm để bật / tắt">
                                            ${s.active ? 'Đang hiện' : 'Đang tắt'}
                                        </button>
                                    </form>
                                </td>
                                <td class="keep">
                                    <div class="bn-actions">
                                        <a href="${ctx}/admin/banners/slides/${s.id}/edit" class="bn-btn sm">Sửa</a>
                                        <form method="post" action="${ctx}/admin/banners/slides/${s.id}/delete"
                                              onsubmit="return confirm('Xóa slide này? Không thể hoàn tác.');">
                                            <button type="submit" class="bn-btn sm danger">Xóa</button>
                                        </form>
                                    </div>
                                </td>
                            </tr>
                        </c:forEach>
                        </tbody>
                    </table>
                </div>
            </c:otherwise>
        </c:choose>
    </section>

    <%-- ===================== CHỮ CHẠY ===================== --%>
    <section class="bn-card">
        <div class="bn-card-head">
            <div>
                <h2>Chữ chạy ở đáy banner</h2>
                <small>Mỗi dòng là một câu chạy ngang, ví dụ: 100% chính hãng, Đổi trả 30 ngày, mã giảm giá...</small>
            </div>
        </div>

        <form method="post" action="${ctx}/admin/banners/tickers/save" class="bn-add">
            <input type="hidden" name="id" value="0">
            <input type="text" name="content" class="bn-input" maxlength="120" placeholder="Nhập câu mới, ví dụ: Freeship cho đơn từ 500.000đ" required>
            <button type="submit" class="bn-btn primary">+ Thêm dòng</button>
        </form>

        <c:choose>
            <c:when test="${empty tickers}">
                <div class="bn-empty">Chưa có dòng chữ chạy nào. Banner sẽ không hiện dải chữ chạy ở đáy.</div>
            </c:when>
            <c:otherwise>
                <ul class="bn-tick-list">
                    <c:forEach var="t" items="${tickers}" varStatus="st">
                        <li class="bn-tick ${t.active ? '' : 'off'}">
                            <div class="bn-order">
                                <form method="post" action="${ctx}/admin/banners/tickers/${t.id}/move">
                                    <input type="hidden" name="dir" value="-1">
                                    <button type="submit" class="bn-arrow" aria-label="Đưa lên" ${st.first ? 'disabled' : ''}>▲</button>
                                </form>
                                <form method="post" action="${ctx}/admin/banners/tickers/${t.id}/move">
                                    <input type="hidden" name="dir" value="1">
                                    <button type="submit" class="bn-arrow" aria-label="Đưa xuống" ${st.last ? 'disabled' : ''}>▼</button>
                                </form>
                            </div>

                            <form method="post" action="${ctx}/admin/banners/tickers/save" class="bn-save">
                                <input type="hidden" name="id" value="${t.id}">
                                <input type="text" name="content" class="bn-input" maxlength="120" value="<c:out value='${t.content}'/>" required>
                                <button type="submit" class="bn-btn sm">Lưu</button>
                            </form>

                            <form method="post" action="${ctx}/admin/banners/tickers/${t.id}/toggle">
                                <button type="submit" class="bn-pill ${t.active ? '' : 'off'}" style="cursor:pointer" title="Bấm để bật / tắt">
                                    ${t.active ? 'Đang hiện' : 'Đang tắt'}
                                </button>
                            </form>

                            <form method="post" action="${ctx}/admin/banners/tickers/${t.id}/delete"
                                  onsubmit="return confirm('Xóa dòng chữ này?');">
                                <button type="submit" class="bn-btn sm danger">Xóa</button>
                            </form>
                        </li>
                    </c:forEach>
                </ul>
            </c:otherwise>
        </c:choose>

        <p class="bn-hint">Ít hơn 4 dòng thì hệ thống tự lặp lại cho dải chữ chạy liền mạch. Muốn đổi thứ tự thì bấm mũi tên.</p>
    </section>

</div>

<script>
    // Màu của từng slide nằm trong data-*: gán thành style ở đây (tránh EL trong style cho khỏi đỏ trong VS Code)
    document.querySelectorAll('[data-bg]').forEach(function (e) { e.style.background = e.getAttribute('data-bg'); });
    document.querySelectorAll('[data-c1]').forEach(function (e) {
        e.style.setProperty('--c1', e.getAttribute('data-c1'));
        e.style.setProperty('--c2', e.getAttribute('data-c2'));
    });
</script>

<jsp:include page="/WEB-INF/views/layouts/admin-footer.jsp"/>
