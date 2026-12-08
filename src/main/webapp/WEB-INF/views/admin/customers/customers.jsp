<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" scope="request" />
<c:set var="pageTitle" value="Khách Hàng" scope="request" />
<c:set var="adminMenu" value="customers" scope="request" />
<c:set var="pageCss" value="reviews/admin-reviews.css" scope="request" />
<jsp:include page="/WEB-INF/views/layouts/admin-header.jsp" />
<link rel="stylesheet" href="${ctx}/static/assets/css/admin/customers/admin-customers.css">

<%-- Các ô ẩn giữ bộ lọc cho form khóa / mở khóa --%>
<c:set var="hid">
    <input type="hidden" name="status" value="${filter.status}">
    <input type="hidden" name="q" value="<c:out value='${filter.q}'/>">
    <input type="hidden" name="page" value="${currentPage}">
</c:set>

<div class="rv-page">
    <h1 class="rv-title">Quản lý khách hàng</h1>

    <c:if test="${not empty msg}">
        <div class="rv-flash ok"><c:out value="${msg}" /></div>
    </c:if>
    <c:if test="${not empty error}">
        <div class="rv-flash err"><c:out value="${error}" /></div>
    </c:if>

    <%--===== Thẻ thống kê =====--%>
    <div class="rv-cards">
        <div class="rv-card">
            <div class="rv-num">${overview.TotalCustomers}</div>
            <div class="rv-lbl">Tổng khách hàng</div>
        </div>
        <div class="rv-card">
            <div class="rv-num">${overview.ActiveCustomers}</div>
            <div class="rv-lbl">Đang hoạt động</div>
        </div>
        <div class="rv-card ${overview.LockedCustomers > 0 ? 'warn' : ''}">
            <div class="rv-num">${overview.LockedCustomers}</div>
            <div class="rv-lbl">Đã bị khóa</div>
        </div>
    </div>

    <%--===== Danh sách khách =====--%>
    <section class="rv-box">
        <div class="rv-head">
            <h2>Danh sách tài khoản <span class="rv-count">${totalRows}</span></h2>
            <form method="get" action="${ctx}/admin/customers" class="rv-filter">
                <select name="status" onchange="this.form.submit()">
                    <option value="" ${filter.status=='' ? 'selected' : '' }>Mọi trạng thái</option>
                    <option value="active" ${filter.status=='active' ? 'selected' : '' }>Đang hoạt động</option>
                    <option value="locked" ${filter.status=='locked' ? 'selected' : '' }>Đã bị khóa</option>
                </select>
                <input type="text" name="q" value="<c:out value='${filter.q}'/>"
                    placeholder="Tìm tên đăng nhập / email">
                <button type="submit" class="rv-btn">Tìm</button>
            </form>
        </div>

        <div class="rv-scroll">
            <table class="rv-table">
                <thead>
                    <tr>
                        <th>ID</th>
                        <th>Tên đăng nhập</th>
                        <th>Email</th>
                        <th>Ngày tạo</th>
                        <th>Trạng thái</th>
                        <th>Thao tác</th>
                    </tr>
                </thead>
                <tbody>
                    <c:forEach var="u" items="${customers}">
                        <tr class="${u.IsActive ? '' : 'cs-locked'}">
                            <td class="rv-sub">${u.AccountId}</td>
                            <td><b class="cs-name"><c:out value="${u.Username}" /></b></td>
                            <td><c:out value="${u.Email}" /></td>
                            <td class="rv-sub">
                                <fmt:formatDate value="${u.CreatedAt}" pattern="dd/MM/yyyy HH:mm" />
                            </td>
                            <td>
                                <span class="cs-tag ${u.IsActive ? 'cs-on' : 'cs-off'}"><i class="cs-dot"></i>${u.IsActive ? 'Hoạt động' : 'Đã khóa'}</span>
                            </td>
                            <td>
                                <form method="post" action="${ctx}/admin/customers/status" class="cs-form"
                                    <c:if test="${u.IsActive}">onsubmit="return confirm('Khóa tài khoản này? Khách sẽ không đăng nhập hoặc mua hàng được nữa.');"</c:if>>
                                    ${hid}
                                    <input type="hidden" name="accountId" value="${u.AccountId}">
                                    <input type="hidden" name="active" value="${!u.IsActive}">
                                    <button type="submit" class="cs-switch ${u.IsActive ? 'on' : ''}" role="switch"
                                        aria-checked="${u.IsActive}"
                                        title="${u.IsActive ? 'Đang bật. Bấm để khóa tài khoản' : 'Đang tắt. Bấm để mở khóa'}">
                                        <span class="cs-knob"></span>
                                    </button>
                                    <span class="cs-switch-lbl ${u.IsActive ? 'on' : ''}">${u.IsActive ? 'Bật' : 'Tắt'}</span>
                                </form>
                            </td>
                        </tr>
                    </c:forEach>
                    <c:if test="${empty customers}">
                        <tr>
                            <td colspan="6" class="rv-empty">Không có khách hàng nào khớp bộ lọc.</td>
                        </tr>
                    </c:if>
                </tbody>
            </table>
        </div>

        <c:if test="${totalPages > 1}">
            <div class="rv-pager">
                <c:if test="${currentPage > 0}">
                    <a class="rv-btn" href="${ctx}/admin/customers?${filter.queryWithoutPage}&page=${currentPage - 1}">← Trước</a>
                </c:if>
                <span>Trang ${currentPage + 1} / ${totalPages}</span>
                <c:if test="${currentPage + 1 < totalPages}">
                    <a class="rv-btn" href="${ctx}/admin/customers?${filter.queryWithoutPage}&page=${currentPage + 1}">Sau →</a>
                </c:if>
            </div>
        </c:if>
    </section>
</div>

<jsp:include page="/WEB-INF/views/layouts/admin-footer.jsp" />
