<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="../../warehouse-manager/manager-header.jsp" %>
<%@ include file="_dash-style.jsp" %>
<h1>Trưởng kho</h1>
<div class="kpis">
    <div class="kpi"><span>Việc cần làm</span><b>${todo}</b></div>
    <div class="kpi"><span>Phiếu chờ duyệt</span><b>${pending}</b></div>
    <div class="kpi"><span>Đang chờ hàng</span><b>${waiting}</b></div>
    <div class="kpi"><span>Còn nợ nhà cung cấp</span><b><fmt:formatNumber value="${debt}" pattern="#,##0" />₫</b></div>
</div>

<h3>Cần xử lý</h3>
<c:if test="${todo == 0}"><p>Không có việc nào đang chờ bạn.</p></c:if>
<c:forEach var="r" items="${receipts}">
    <c:if test="${not empty r.task}">
        <c:set var="base" value="${ctx}/warehouse-manager/receipts/${r.ReceiptId}" />
        <section class="task">
            <header>
                <a href="${base}">${r.ReceiptCode}</a>
                <span><c:out value="${r.SupplierName}" />: ${r.Qty} đôi, <fmt:formatNumber value="${r.Total}" pattern="#,##0" />₫</span>
            </header>
            <c:choose>
                <c:when test="${r.task == 'REVIEW'}">
                    <form method="post" action="${base}/review">
                        <div class="scroll"><table>
                            <tr><th>Sản phẩm</th><th>Size</th><th>Số lượng</th><th>Đơn giá (sửa được)</th></tr>
                            <c:forEach var="l" items="${r.lines}">
                                <tr><td><c:out value="${l.ProductName}" /><input type="hidden" name="detailId" value="${l.ProductDetailId}"></td>
                                    <td>${l.Size}</td><td>${l.Quantity}</td>
                                    <td><input type="number" name="unitCost" min="1" step="1" value="${l.UnitCost}" required></td></tr>
                            </c:forEach>
                        </table></div>
                        <div class="row">
                            <input name="note" maxlength="500" placeholder="Lý do (khi trả về / từ chối)">
                            <button class="btn" name="decision" value="APPROVED">Duyệt</button>
                            <button class="btn gray" name="decision" value="DRAFT">Trả về sửa</button>
                            <button class="btn gray" name="decision" value="REJECTED">Từ chối</button>
                        </div>
                    </form>
                </c:when>
                <c:when test="${r.task == 'POST'}">
                    <p>Kho đã kiểm: ${r.Good} đôi đạt, ${r.Defect} đôi lỗi.</p>
                    <form method="post" action="${base}/deliveries/${r.PendingId}/post">
                        <button class="btn">Xác nhận nhập kho</button></form>
                </c:when>
                <c:when test="${r.task == 'LOCK'}">
                    <p>Đã nhận ${r.Got}/${r.Qty} đôi. Khóa đợt là chốt sổ, không sửa được nữa.</p>
                    <form method="post" action="${base}/lock" class="row">
                        <input name="note" maxlength="500" placeholder="Cách xử lý hàng thiếu / lỗi" ${r.Got < r.Qty ? 'required' : ''}>
                        <label>Hạn trả nợ <input type="date" name="dueDate"></label>
                        <button class="btn">Khóa đợt</button>
                    </form>
                </c:when>
            </c:choose>
        </section>
    </c:if>
</c:forEach>

<%@ include file="_dash-list.jsp" %>
</div></main></body></html>
