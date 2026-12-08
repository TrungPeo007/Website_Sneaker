<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.fmt" prefix="fmt" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>

<c:set var="pageTitle" value="Chi tiết đơn hàng" />
<c:set var="adminMenu" value="orders" />
<c:set var="pageCss" value="orders/admin-orders.css" />
<%@ include file="/WEB-INF/views/layouts/admin-header.jsp" %>

        <c:set var="oid" value="${order.OrderId}" />
        <c:set var="st" value="${order.Status}" />
        <c:set var="paySt" value="${order.PaymentStatus}" />

        <div class="top">
            <div>
                <h1 class="page-title">Đơn hàng #<c:out value="${oid}"/></h1>
                <p class="page-sub">
                    <a href="${ctx}/admin/orders">&larr; Quay lại danh sách</a>
                </p>
            </div>
        </div>

        <c:if test="${not empty success}">
            <div class="alert ok"><c:out value="${success}"/></div>
        </c:if>
        <c:if test="${not empty error}">
            <div class="alert err"><c:out value="${error}"/></div>
        </c:if>

        <div class="od-grid">

            <%-- Trái: thông tin + thao tác --%>
            <div class="card od-panel">
                <h3 class="od-title">Thông tin đơn</h3>

                <div class="od-row">
                    <span class="od-label">Trạng thái</span>
                    <span class="tag st-${fn:toLowerCase(st)}"><c:out value="${st}"/></span>
                </div>
                <div class="od-row">
                    <span class="od-label">Thanh toán</span>
                    <c:choose>
                        <c:when test="${paySt eq 'PAID'}">
                            <span class="status on">PAID</span>
                        </c:when>
                        <c:otherwise>
                            <span class="status off"><c:out value="${paySt}"/></span>
                        </c:otherwise>
                    </c:choose>
                </div>
                <div class="od-row">
                    <span class="od-label">Người nhận</span>
                    <span><c:out value="${order.ReceiverName}"/></span>
                </div>
                <div class="od-row">
                    <span class="od-label">SĐT</span>
                    <span><c:out value="${order.Phone}"/></span>
                </div>
                <div class="od-row">
                    <span class="od-label">Địa chỉ</span>
                    <span><c:out value="${order.Address}"/></span>
                </div>
                <div class="od-row">
                    <span class="od-label">Ngày tạo</span>
                    <span><c:out value="${order.CreatedAt}"/></span>
                </div>
                <div class="od-row">
                    <span class="od-label">Tổng tiền</span>
                    <span class="od-total"><fmt:formatNumber value="${order.TotalAmount}" pattern="#,##0"/>₫</span>
                </div>

                <div class="actions od-actions">
                    <c:if test="${paySt eq 'UNPAID' and st ne 'CANCELLED'}">
                        <form action="${ctx}/admin/orders/${oid}/paid" method="post"
                              class="js-paid" data-id="${oid}">
                            <button type="submit" class="btn-edit">Thanh toán thành công</button>
                        </form>
                    </c:if>

                    <c:if test="${st ne 'CANCELLED' and st ne 'COMPLETED'}">
                        <form action="${ctx}/admin/orders/${oid}/cancel" method="post"
                              class="js-cancel" data-id="${oid}">
                            <button type="submit" class="btn-del">Hủy đơn</button>
                        </form>
                    </c:if>
                </div>

                <c:if test="${st ne 'CANCELLED' and st ne 'COMPLETED'}">
                    <%-- Sửa danh sách option cho khớp AdminOrderService.advance() --%>
                    <form action="${ctx}/admin/orders/${oid}/status" method="post" class="od-status-form">
                        <label for="newStatus" class="od-label">Chuyển trạng thái</label>
                        <div class="od-status-line">
                            <select name="status" id="newStatus">
                                <option value="PENDING" ${st eq 'PENDING' ? 'selected' : ''}>PENDING</option>
                                <option value="CONFIRMED" ${st eq 'CONFIRMED' ? 'selected' : ''}>CONFIRMED</option>
                                <option value="SHIPPING" ${st eq 'SHIPPING' ? 'selected' : ''}>SHIPPING</option>
                                <option value="COMPLETED">COMPLETED</option>
                            </select>
                            <button type="submit" class="btn-edit">Cập nhật</button>
                        </div>
                    </form>
                </c:if>
            </div>

            <%-- Phải: hóa đơn dạng dropdown, bấm mới xổ ra --%>
            <div>
                <jsp:include page="/WEB-INF/views/admin/orders/_bill.jsp" />
            </div>
        </div>

<script>
    document.addEventListener('submit', function (e) {
        var form = e.target;
        if (form.classList.contains('js-cancel')) {
            if (!confirm('Hủy đơn hàng #' + (form.getAttribute('data-id') || '') + '?')) {
                e.preventDefault();
            }
        } else if (form.classList.contains('js-paid')) {
            if (!confirm('Xác nhận thanh toán và trừ tồn kho cho đơn #' + (form.getAttribute('data-id') || '') + '?')) {
                e.preventDefault();
            }
        }
    });
</script>

<%@ include file="/WEB-INF/views/layouts/admin-footer.jsp" %>