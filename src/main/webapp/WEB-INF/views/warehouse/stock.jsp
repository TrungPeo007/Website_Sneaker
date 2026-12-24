<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="_header.jsp" %>
<h1>Tồn kho</h1>
<div class="card">
    <table>
        <tr><th>SKU</th><th>Sản phẩm</th><th>Size</th><th>Kho tổng</th><th>Chi nhánh</th><th>Đang chuyển</th>
            <c:if test="${showCost}"><th>Giá vốn</th></c:if></tr>
        <c:forEach var="s" items="${stocks}">
            <tr><td><c:out value="${s.Sku}" /></td><td><c:out value="${s.ProductName}" /></td><td>${s.Size}</td>
                <td>${s.Central}</td><td>${s.Branch}</td><td>${s.Transit}</td>
                <c:if test="${showCost}"><td><fmt:formatNumber value="${s.AvgCost}" pattern="#,##0" /></td></c:if></tr>
        </c:forEach>
    </table>
</div>
<h3>Lịch sử gần đây</h3>
<div class="card">
    <table>
        <tr><th>Thời gian</th><th>Sản phẩm</th><th>Size</th><th>Nơi</th><th>Loại</th><th>SL</th><th>Tồn sau</th><th>Người làm</th></tr>
        <c:forEach var="m" items="${moves}">
            <tr><td><fmt:formatDate value="${m.CreatedAt}" pattern="dd/MM HH:mm" /></td>
                <td><c:out value="${m.ProductName}" /></td><td>${m.Size}</td><td><c:out value="${m.BranchName}" /></td>
                <td>${m.MovementType}</td><td>${m.Quantity}</td><td>${m.StockAfter}</td><td><c:out value="${m.CreatedByName}" /></td></tr>
        </c:forEach>
    </table>
</div>
</div></main></body></html>
