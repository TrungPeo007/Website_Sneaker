<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="manager-header.jsp" %>
<c:set var="st" value="${receipt.Status}" />
<c:set var="base" value="${ctx}/warehouse-manager/receipts/${receipt.ReceiptId}" />
<c:set var="got" value="${0}" />
<c:set var="remaining" value="${0}" />
<c:forEach var="l" items="${lines}">
    <c:set var="got" value="${got + l.Received}" />
    <c:set var="remaining" value="${remaining + l.Quantity - l.Received}" />
</c:forEach>
<c:set var="waiting" value="${false}" />
<c:forEach var="x" items="${deliveries}"><c:if test="${x.Status == 'PENDING'}"><c:set var="waiting" value="${true}" /></c:if></c:forEach>

<a class="back" href="${ctx}/warehouse-manager/receipts">← Danh sách phiếu</a>
<h1>Phiếu ${receipt.ReceiptCode}</h1>
<p><span class="tag ${st}">${receipt.Status == 'DRAFT' ? 'Nháp' : receipt.Status == 'PENDING' ? 'Chờ duyệt' : receipt.Status == 'APPROVED' ? 'Chờ hàng' : receipt.Status == 'COMPLETED' ? 'Đã khóa' : receipt.Status == 'REJECTED' ? 'Từ chối' : 'Đã hủy'}</span>
    <c:out value="${receipt.SupplierName}" />
    <c:if test="${not empty receipt.Note}"> · <c:out value="${receipt.Note}" /></c:if>
    <c:if test="${not empty receipt.ReviewNote}"><br>Phản hồi: <c:out value="${receipt.ReviewNote}" /></c:if>
</p>
<div class="card">
    <table>
        <tr><th>SKU</th><th>Sản phẩm</th><th>Size</th><th>Đặt</th><th>Đã nhận</th><th>Đơn giá</th></tr>
        <c:forEach var="l" items="${lines}">
            <tr><td><c:out value="${l.Sku}" /></td><td><c:out value="${l.ProductName}" /></td><td>${l.Size}</td>
                <td>${l.Quantity}</td><td>${l.Received}</td>
                <td><fmt:formatNumber value="${l.UnitCost}" pattern="#,##0" />₫</td></tr>
        </c:forEach>
        <c:forEach var="k" items="${costs}">
            <tr><td colspan="5">Chi phí: <c:out value="${k.CostName}" /></td>
                <td><fmt:formatNumber value="${k.Amount}" pattern="#,##0" />₫</td></tr>
        </c:forEach>
    </table>
</div>

<c:if test="${st == 'PENDING' and me.id != receipt.CreatedBy}">
    <h3>Duyệt phiếu</h3>
    <form class="card" method="post" action="${base}/review">
        <table>
            <tr><th>SKU</th><th>Số lượng</th><th>Đơn giá (sửa được)</th></tr>
            <c:forEach var="l" items="${lines}">
                <tr><td><c:out value="${l.Sku}" /><input type="hidden" name="detailId" value="${l.ProductDetailId}"></td>
                    <td>${l.Quantity}</td>
                    <td><input type="number" name="unitCost" min="1" step="1" value="${l.UnitCost}" required></td></tr>
            </c:forEach>
        </table>
        <input name="note" maxlength="500" placeholder="Lý do (bắt buộc nếu trả về / từ chối)">
        <button class="btn" name="decision" value="APPROVED">Duyệt</button>
        <button class="btn gray" name="decision" value="DRAFT">Trả về sửa</button>
        <button class="btn gray" name="decision" value="REJECTED">Từ chối</button>
    </form>
</c:if>

<c:forEach var="x" items="${deliveries}">
    <c:if test="${x.Status == 'PENDING' and st == 'APPROVED'}">
        <form class="card" method="post" action="${base}/deliveries/${x.DeliveryId}/post">
            <p><c:out value="${x.Username}" /> đã kiểm: ${x.Good} đạt, ${x.Defect} lỗi. <c:out value="${x.Note}" /></p>
            <button class="btn">Xác nhận nhập</button>
        </form>
    </c:if>
</c:forEach>

<c:if test="${st == 'APPROVED' and not waiting}">
    <h3>${got > 0 ? 'Khóa đợt' : 'Hủy đợt'}</h3>
    <form class="card row" method="post" action="${base}/lock">
        <p>Đã nhận ${got} đôi, còn thiếu ${remaining} đôi.</p>
        <input name="note" maxlength="500" placeholder="${got > 0 ? 'Cách xử lý hàng thiếu / lỗi' : 'Lý do hủy'}" ${remaining > 0 ? 'required' : ''}>
        <c:if test="${got > 0}"><label>Hạn trả nợ <input type="date" name="dueDate"></label></c:if>
        <button class="btn">${got > 0 ? 'Khóa đợt' : 'Hủy đợt'}</button>
    </form>
</c:if>

<c:if test="${not empty adjustments}">
    <h3>Chứng từ điều chỉnh</h3>
    <div class="card">
        <table>
            <c:forEach var="j" items="${adjustments}">
                <tr><td>${j.AdjustType == 'STOCK' ? 'Tồn kho' : 'Công nợ'}</td>
                    <td><c:choose>
                        <c:when test="${j.AdjustType == 'STOCK'}"><c:out value="${j.Sku}" />: ${j.Quantity} đôi</c:when>
                        <c:otherwise><fmt:formatNumber value="${j.Amount}" pattern="#,##0" />₫</c:otherwise>
                    </c:choose></td>
                    <td><c:out value="${j.Reason}" /></td><td><c:out value="${j.Username}" /></td>
                    <td><c:choose>
                        <c:when test="${j.Status == 'PENDING'}">
                            <form method="post" action="${base}/adjustments/${j.AdjustId}/review" class="inline">
                                <button class="btn" name="approve" value="true">Duyệt</button>
                                <button class="btn gray" name="approve" value="false">Từ chối</button>
                            </form>
                        </c:when>
                        <c:otherwise>${j.Status == 'APPROVED' ? 'Đã duyệt' : 'Từ chối'}</c:otherwise>
                    </c:choose></td></tr>
            </c:forEach>
        </table>
    </div>
</c:if>
</div></main></body></html>
