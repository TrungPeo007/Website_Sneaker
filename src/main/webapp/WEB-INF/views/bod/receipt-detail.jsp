<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="_header.jsp" %>
<c:set var="st" value="${receipt.Status}" />
<c:set var="base" value="${ctx}/bod/receipts/${receipt.ReceiptId}" />
<c:set var="got" value="${0}" />
<c:set var="remaining" value="${0}" />
<c:forEach var="l" items="${lines}">
    <c:set var="got" value="${got + l.Received}" />
    <c:set var="remaining" value="${remaining + l.Quantity - l.Received}" />
</c:forEach>
<c:set var="waiting" value="${false}" />
<c:forEach var="x" items="${deliveries}"><c:if test="${x.Status == 'PENDING'}"><c:set var="waiting" value="${true}" /></c:if></c:forEach>

<a class="back" href="${ctx}/bod/receipts">← Danh sách phiếu</a>
<h1>Phiếu ${receipt.ReceiptCode}</h1>
<p>
    <span class="tag ${st}">${st == 'DRAFT' ? 'Nháp' : st == 'PENDING' ? 'Chờ duyệt' : st == 'APPROVED' ? 'Chờ hàng' : st == 'COMPLETED' ? 'Đã khóa' : st == 'REJECTED' ? 'Từ chối' : 'Đã hủy'}</span>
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

<c:if test="${st == 'DRAFT' or st == 'PENDING'}">
    <h3>Quyết định</h3>
    <div class="card">
        <c:if test="${st == 'PENDING' and me.id != receipt.CreatedBy}">
            <form method="post" action="${base}/review" class="row">
                <input name="note" maxlength="500" placeholder="Lý do (bắt buộc nếu trả về / từ chối)">
                <button class="btn" name="decision" value="APPROVED">Duyệt</button>
                <button class="btn gray" name="decision" value="DRAFT">Trả về sửa</button>
                <button class="btn gray" name="decision" value="REJECTED">Từ chối</button>
            </form>
        </c:if>
        <form method="post" action="${base}/cancel"><button class="btn danger">Hủy phiếu</button></form>
    </div>
</c:if>

<c:if test="${not empty deliveries}">
    <h3>Các lần nhận</h3>
    <div class="card">
        <table>
            <tr><th>Thời gian</th><th>Người kiểm</th><th>Đạt</th><th>Lỗi</th><th>Ghi chú</th><th></th></tr>
            <c:forEach var="x" items="${deliveries}">
                <tr><td><fmt:formatDate value="${x.ReceivedAt}" pattern="dd/MM/yyyy HH:mm" /></td>
                    <td><c:out value="${x.Username}" /></td><td>${x.Good}</td><td>${x.Defect}</td>
                    <td><c:out value="${x.Note}" /></td>
                    <td>
                        <c:choose>
                            <c:when test="${x.Status == 'PENDING' and st == 'APPROVED'}">
                                <form method="post" action="${base}/deliveries/${x.DeliveryId}/post" class="inline">
                                    <button class="btn">Xác nhận nhập</button></form>
                                <form method="post" action="${base}/deliveries/${x.DeliveryId}/void" class="inline">
                                    <button class="btn gray">Yêu cầu nhập lại</button></form>
                            </c:when>
                            <c:otherwise>${x.Status == 'POSTED' ? 'Đã nhập kho' : 'Đã hủy'}</c:otherwise>
                        </c:choose>
                    </td></tr>
            </c:forEach>
        </table>
    </div>
</c:if>

<c:if test="${st == 'APPROVED' and not waiting}">
    <h3>${got > 0 ? 'Khóa đợt' : 'Hủy đợt'}</h3>
    <div class="card">
        <p>Đã nhận ${got} đôi, còn thiếu ${remaining} đôi.</p>
        <form method="post" action="${base}/lock" class="row">
            <input name="note" maxlength="500" placeholder="${got > 0 ? 'Cách xử lý hàng thiếu / lỗi' : 'Lý do hủy'}" ${remaining > 0 ? 'required' : ''}>
            <c:if test="${got > 0}"><label>Hạn trả nợ <input type="date" name="dueDate"></label></c:if>
            <button class="btn">${got > 0 ? 'Khóa đợt' : 'Hủy đợt'}</button>
        </form>
    </div>
</c:if>

<c:if test="${st == 'COMPLETED' and (payable > 0 or paid > 0)}">
    <h3>Công nợ</h3>
    <div class="card">
        <p>Phải trả <fmt:formatNumber value="${payable}" pattern="#,##0" />₫ · Đã trả <fmt:formatNumber value="${paid}" pattern="#,##0" />₫
           · Còn nợ <strong><fmt:formatNumber value="${payable - paid}" pattern="#,##0" />₫</strong></p>
        <table>
            <c:forEach var="p" items="${payments}">
                <tr><td><fmt:formatDate value="${p.PaidAt}" pattern="dd/MM/yyyy HH:mm" /></td>
                    <td><fmt:formatNumber value="${p.Amount}" pattern="#,##0" />₫</td>
                    <td><c:out value="${p.DocumentRef}" /></td><td><c:out value="${p.Username}" /></td></tr>
            </c:forEach>
        </table>
        <c:if test="${payable > paid}">
            <form method="post" action="${base}/payments" class="row gap-top">
                <input type="number" name="amount" min="1" max="${payable - paid}" placeholder="Số tiền" required>
                <input name="documentRef" maxlength="100" placeholder="Số chứng từ" required>
                <button class="btn">Xác nhận thanh toán</button>
            </form>
        </c:if>
    </div>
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
