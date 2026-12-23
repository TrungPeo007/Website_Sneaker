<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>

<c:set var="pageTitle" value="Quản lý bộ sưu tập" />
<c:set var="adminMenu" value="lookbooks" />
<c:set var="pageCss" value="lookbooks/admin-lookbooks.css" />
<%@ include file="/WEB-INF/views/layouts/admin-header.jsp" %>

<style>
    .status.warn { background: #FFF1D6; color: #B45309; }
    .lbk-flag {
        display: inline-block; margin-left: 8px; padding: 2px 8px;
        background: #F7941D; color: #fff; font-size: 10.5px; font-weight: 800;
        letter-spacing: .8px; text-transform: uppercase; vertical-align: middle;
    }
    .lbk-when { margin-top: 4px; font-size: 12px; color: #9A8C7E; }
</style>

        <div class="top">
            <div>
                <h1 class="page-title">Quản lý bộ sưu tập</h1>
                <p class="page-sub">Tổng cộng ${fn:length(lookbooks)} bộ sưu tập</p>
            </div>
            <a href="${ctx}/admin/lookbooks/new" class="btn-add">+ Thêm bộ sưu tập</a>
        </div>

        <c:if test="${not empty success}">
            <div class="alert ok"><c:out value="${success}"/></div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alert err"><c:out value="${error}"/></div>
        </c:if>

        <div class="card lbk-table">
            <div class="table-wrap">
                <table>
                    <thead>
                    <tr>
                        <th>Ảnh bìa</th>
                        <th>Bộ sưu tập</th>
                        <th>Số ảnh</th>
                        <th>Sản phẩm</th>
                        <th>Thứ tự</th>
                        <th>Trạng thái</th>
                        <th>Thao tác</th>
                    </tr>
                    </thead>
                    <tbody>
                    <c:forEach var="l" items="${lookbooks}">
                        <tr>
                            <td>
                                <div class="lbk-thumb">
                                    <c:choose>
                                        <c:when test="${empty l.coverImageUrl}">Chưa có ảnh</c:when>
                                        <c:when test="${fn:startsWith(l.coverImageUrl, 'http')}">
                                            <img src="<c:out value='${l.coverImageUrl}'/>" alt="" onerror="this.style.display='none'">
                                        </c:when>
                                        <c:when test="${fn:startsWith(l.coverImageUrl, '/')}">
                                            <img src="${ctx}<c:out value='${l.coverImageUrl}'/>" alt="" onerror="this.style.display='none'">
                                        </c:when>
                                        <c:otherwise>
                                            <img src="${ctx}/static/assets/images/<c:out value='${l.coverImageUrl}'/>" alt="" onerror="this.style.display='none'">
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </td>
                            <td>
                                <div class="lbk-name">
                                    <c:out value="${l.title}"/>
                                    <c:if test="${l.featured}"><span class="lbk-flag">Nổi bật</span></c:if>
                                </div>
                                <c:set var="adesc" value="${not empty l.shortDescription ? l.shortDescription : l.description}" />
                                <c:if test="${not empty adesc}">
                                    <div class="lbk-desc"><c:out value="${fn:substring(adesc, 0, 90)}"/><c:if test="${fn:length(adesc) > 90}">…</c:if></div>
                                </c:if>
                                <c:if test="${not empty l.releaseLabel}">
                                    <div class="lbk-when"><c:out value="${l.releaseLabel}"/></div>
                                </c:if>
                            </td>
                            <td><span class="num">${l.photoCount}</span> ảnh</td>
                            <td><span class="num">${l.productCount}</span> sản phẩm</td>
                            <td><span class="num">${l.sortOrder}</span></td>
                            <td>
                                <c:choose>
                                    <c:when test="${l.state == 'LIVE'}"><span class="status on">Đang hiện</span></c:when>
                                    <c:when test="${l.state == 'SCHEDULED'}">
                                        <span class="status warn">Hẹn giờ</span>
                                        <div class="lbk-when">Hiện từ ${l.publishAtText}</div>
                                    </c:when>
                                    <c:when test="${l.state == 'EXPIRED'}">
                                        <span class="status warn">Đã hết hạn</span>
                                        <div class="lbk-when">Ẩn từ ${l.unpublishAtText}</div>
                                    </c:when>
                                    <c:when test="${l.state == 'ARCHIVED'}"><span class="status off">Lưu trữ</span></c:when>
                                    <c:otherwise><span class="status off">Bản nháp</span></c:otherwise>
                                </c:choose>
                                <c:if test="${l.state == 'LIVE' and not empty l.unpublishAtText}">
                                    <div class="lbk-when">Ẩn lúc ${l.unpublishAtText}</div>
                                </c:if>
                            </td>
                            <td>
                                <div class="actions">
                                    <a href="${ctx}/admin/lookbooks/${l.id}/edit" class="btn-edit">Sửa</a>
                                    <form action="${ctx}/admin/lookbooks/${l.id}/delete" method="post"
                                          class="js-delete" data-name="<c:out value='${l.title}'/>">
                                        <button type="submit" class="btn-del">Xóa</button>
                                    </form>
                                </div>
                            </td>
                        </tr>
                    </c:forEach>
                    </tbody>
                </table>
            </div>

            <c:if test="${empty lookbooks}">
                <div class="empty">Chưa có bộ sưu tập nào. Bấm "Thêm bộ sưu tập" để tạo bộ đầu tiên.</div>
            </c:if>
        </div>

        <p class="note">
            Mỗi bộ sưu tập gồm phần giới thiệu, câu chuyện, các <b>sản phẩm</b> thuộc bộ sưu tập (ví dụ hàng mới ra, Thu Đông),
            ảnh phối đồ và điểm nổi bật. Sản phẩm gắn vào ảnh cũng tự hiện trong bộ sưu tập.
            Khách chỉ thấy bộ sưu tập ở trạng thái <b>Đang hiện</b>: đã xuất bản và nằm trong khoảng thời gian hiển thị.
            <b>Bản nháp</b>, <b>Lưu trữ</b>, <b>Hẹn giờ</b> (chưa tới ngày) và <b>Đã hết hạn</b> đều bị ẩn. Số <b>Thứ tự</b> nhỏ đứng trước.
        </p>

<script>
    // Hỏi xác nhận trước khi xóa
    document.addEventListener('submit', function (e) {
        var form = e.target;
        if (!form.classList.contains('js-delete')) return;
        var name = form.getAttribute('data-name') || 'bộ sưu tập này';
        if (!confirm('Xóa bộ sưu tập "' + name + '"?\nẢnh, sản phẩm gắn kèm và điểm nổi bật của bộ sưu tập cũng sẽ bị xóa khỏi danh sách.')) {
            e.preventDefault();
        }
    });
</script>
<script src="${ctx}/static/assets/js/admin/admin-lookbook/custom-select.js"></script>
<%@ include file="/WEB-INF/views/layouts/admin-footer.jsp" %>
