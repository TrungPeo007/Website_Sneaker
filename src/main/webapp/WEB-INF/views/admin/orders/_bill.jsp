<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.fmt" prefix="fmt" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>

<%-- Bill nội bộ cho admin, dạng dropdown. Dùng attribute: order (Map), lines (List<Map>) --%>
<details class="bill-drop">
    <summary>
        <span>Hóa đơn #<c:out value="${order.OrderId}"/></span>
        <span class="bill-sum-total"><fmt:formatNumber value="${order.TotalAmount}" pattern="#,##0"/>₫</span>
        <svg class="bill-chev" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.6"
             stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
            <polyline points="6 9 12 15 18 9"/>
        </svg>
    </summary>

    <div class="bill-body">
        <div class="bill" id="adminBill">
            <div class="bill-head">
                <h3>POLYSNEAKER</h3>
                <small>Công ty cổ phần giày Poly Sneaker</small>
            </div>

            <table class="bill-meta">
                <tr>
                    <td>Mã đơn</td>
                    <td><strong>#<c:out value="${order.OrderId}"/></strong></td>
                </tr>
                <tr>
                    <td>Ngày tạo</td>
                    <td><c:out value="${order.CreatedAt}"/></td>
                </tr>
                <tr>
                    <td>Người nhận</td>
                    <td><c:out value="${order.ReceiverName}"/></td>
                </tr>
                <tr>
                    <td>SĐT</td>
                    <td><c:out value="${order.Phone}"/></td>
                </tr>
                <tr>
                    <td>Địa chỉ</td>
                    <td><c:out value="${order.Address}"/></td>
                </tr>
                <tr>
                    <td>Hình thức</td>
                    <td><c:out value="${empty order.PaymentMethod ? 'COD' : order.PaymentMethod}"/></td>
                </tr>
                <tr>
                    <td>Thanh toán</td>
                    <td>
                        <c:choose>
                            <c:when test="${order.PaymentStatus eq 'PAID'}">
                                <span class="bill-paid">Đã thanh toán</span>
                            </c:when>
                            <c:otherwise>
                                <span class="bill-unpaid"><c:out value="${order.PaymentStatus}"/></span>
                            </c:otherwise>
                        </c:choose>
                    </td>
                </tr>
                <c:if test="${not empty order.Note}">
                    <tr>
                        <td>Ghi chú</td>
                        <td><c:out value="${order.Note}"/></td>
                    </tr>
                </c:if>
            </table>

            <table class="bill-items">
                <thead>
                <tr>
                    <th>Sản phẩm</th>
                    <th class="c">SL</th>
                    <th class="r">Đơn giá</th>
                    <th class="r">Thành tiền</th>
                </tr>
                </thead>
                <tbody>
                <c:forEach var="ln" items="${lines}">
                    <c:set var="lineTotal" value="${not empty ln.LineTotal ? ln.LineTotal : ln.UnitPrice * ln.Quantity}" />
                    <tr>
                        <td>
                            <strong><c:out value="${ln.ProductName}"/></strong>
                            <c:if test="${not empty ln.Size}">
                                <br><small>Size: <c:out value="${ln.Size}"/></small>
                            </c:if>
                        </td>
                        <td class="c"><c:out value="${ln.Quantity}"/></td>
                        <td class="r"><fmt:formatNumber value="${ln.UnitPrice}" pattern="#,##0"/>₫</td>
                        <td class="r"><strong><fmt:formatNumber value="${lineTotal}" pattern="#,##0"/>₫</strong></td>
                    </tr>
                </c:forEach>
                </tbody>
            </table>

            <table class="bill-sum">
                <c:if test="${not empty order.Subtotal}">
                    <tr>
                        <td>Tạm tính</td>
                        <td><fmt:formatNumber value="${order.Subtotal}" pattern="#,##0"/>₫</td>
                    </tr>
                </c:if>
                <c:if test="${not empty order.DiscountAmount and order.DiscountAmount > 0}">
                    <tr>
                        <td>Giảm giá</td>
                        <td>-<fmt:formatNumber value="${order.DiscountAmount}" pattern="#,##0"/>₫</td>
                    </tr>
                </c:if>
                <tr class="total">
                    <td>Tổng thanh toán</td>
                    <td><fmt:formatNumber value="${order.TotalAmount}" pattern="#,##0"/>₫</td>
                </tr>
            </table>

            <div class="bill-foot">Bill nội bộ - dành cho quản trị viên</div>
        </div>

        <div class="bill-actions">
            <button type="button" class="bill-print" onclick="window.print()">In bill</button>
        </div>
    </div>
</details>