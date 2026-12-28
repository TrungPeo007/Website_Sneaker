<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="_header.jsp" %>
<c:set var="st" value="${receipt.Status}" />
<c:set var="base" value="${ctx}/warehouse/receipts/${receipt.ReceiptId}" />
<c:set var="got" value="${0}" />
<c:set var="remaining" value="${0}" />
<c:forEach var="l" items="${lines}">
    <c:set var="got" value="${got + l.Received}" />
    <c:set var="remaining" value="${remaining + l.Quantity - l.Received}" />
</c:forEach>
<c:set var="waiting" value="${false}" />
<c:forEach var="x" items="${deliveries}"><c:if test="${x.Status == 'PENDING'}"><c:set var="waiting" value="${true}" /></c:if></c:forEach>

<a class="back" href="${ctx}/warehouse/receipts">← Danh sách phiếu</a>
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

<c:if test="${st == 'DRAFT' and me.id == receipt.CreatedBy}">
    <h3>Phiếu nháp</h3>
    <form class="card" method="post" action="${base}/edit">
        <table>
            <tr><th>SKU</th><th>Số lượng</th><th>Đơn giá</th></tr>
            <c:forEach var="l" items="${lines}">
                <tr><td><c:out value="${l.Sku}" /><input type="hidden" name="detailId" value="${l.ProductDetailId}"></td>
                    <td><input type="number" name="quantity" min="1" value="${l.Quantity}" required></td>
                    <td><input type="number" name="unitCost" min="1" value="${l.UnitCost}" required></td></tr>
            </c:forEach>
        </table>
        <button class="btn gray">Lưu thay đổi</button>
    </form>
    <div class="card">
        <form method="post" action="${base}/submit" class="inline"><button class="btn">Gửi duyệt</button></form>
        <form method="post" action="${base}/cancel" class="inline"><button class="btn danger">Hủy phiếu</button></form>
    </div>
</c:if>

<c:if test="${st == 'APPROVED' and not waiting}">
    <h3>Kiểm nhận hàng về</h3>
    <form class="card" method="post" action="${base}/receive">
        <table>
            <tr><th>SKU</th><th>Đạt</th><th>Lỗi</th></tr>
            <c:forEach var="l" items="${lines}">
                <tr><td><c:out value="${l.Sku}" /><input type="hidden" name="detailId" value="${l.ProductDetailId}"></td>
                    <td><input type="number" name="good" min="0" max="${l.Quantity - l.Received}" value="${l.Quantity - l.Received}" required></td>
                    <td><input type="number" name="defect" min="0" value="0" required></td></tr>
            </c:forEach>
        </table>
        <input name="note" maxlength="500" placeholder="Ghi chú">
        <button class="btn">Gửi kiểm nhận</button>
    </form>
</c:if>

<c:forEach var="x" items="${deliveries}">
    <c:if test="${x.Status == 'PENDING' and st == 'APPROVED'}">
        <form class="card" method="post" action="${base}/deliveries/${x.DeliveryId}/void">
            <p>Chờ trưởng kho xác nhận: ${x.Good} đạt, ${x.Defect} lỗi.</p>
            <button class="btn gray">Nhập lại</button>
        </form>
    </c:if>
</c:forEach>

<c:if test="${st == 'APPROVED'}">
    <h3>Thêm chi phí</h3>
    <form class="card row" method="post" action="${base}/costs">
        <input name="name" maxlength="150" placeholder="Tên chi phí" required>
        <input type="number" name="amount" min="1" placeholder="Số tiền" required>
        <input name="documentRef" maxlength="100" placeholder="Số chứng từ">
        <label><input type="checkbox" name="paidToSupplier" value="true"> Cộng vào nợ nhà cung cấp</label>
        <button class="btn">Thêm</button>
    </form>
</c:if>

<c:if test="${st == 'COMPLETED'}">
    <h3>Lập chứng từ điều chỉnh</h3>
    <form class="card row" method="post" action="${base}/adjustments">
        <select name="type">
            <option value="STOCK">Tồn kho</option>
            <option value="DEBT">Công nợ</option>
        </select>
        <select name="detailId">
            <c:forEach var="l" items="${lines}"><option value="${l.ProductDetailId}"><c:out value="${l.Sku}" /></option></c:forEach>
        </select>
        <input type="number" name="quantity" placeholder="Số đôi (+/-)">
        <input type="number" name="amount" placeholder="Số tiền (+/-)">
        <input name="reason" maxlength="500" placeholder="Lý do" required>
        <button class="btn">Gửi duyệt</button>
    </form>
</c:if>
</div></main></body></html>
