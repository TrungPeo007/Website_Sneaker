<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%-- Trưởng kho có trang riêng --%>
<c:if test="${role == 'WAREHOUSE_MANAGER'}"><c:redirect url="/warehouse-manager/supply" /></c:if>
<%@ include file="_header.jsp" %>
<h1>Cấp hàng chi nhánh</h1>
<c:if test="${empty transfers}"><div class="card">Chưa có yêu cầu nào.</div></c:if>
<c:forEach var="t" items="${transfers}">
    <c:set var="base" value="${ctx}/warehouse/supply/${t.TransferId}" />
    <form class="card gap-top" method="post" action="${base}/ship">
        <p><strong>#${t.TransferId} · <c:out value="${t.BranchName}" /></strong> ·
            ${t.Status == 'REQUESTED' ? 'Chờ duyệt' : t.Status == 'APPROVED' ? 'Đã duyệt, chờ xuất' : t.Status == 'IN_TRANSIT' ? 'Đang giao' : t.Status == 'RECEIVED' ? 'Chi nhánh đã nhận' : t.Status == 'REJECTED' ? 'Đã từ chối' : 'Đã hủy'}
            <c:if test="${not empty t.Note}"> · <c:out value="${t.Note}" /></c:if>
            <c:if test="${not empty t.ReceiveNote}"> · Chi nhánh báo: <c:out value="${t.ReceiveNote}" /></c:if></p>
        <table>
            <tr><th>SKU</th><th>Sản phẩm</th><th>Xin</th><th>Khả dụng</th><th>Duyệt</th><th>Đạt</th><th>Hỏng</th></tr>
            <c:forEach var="l" items="${lines}">
                <c:if test="${l.TransferId == t.TransferId}">
                    <tr><td><c:out value="${l.Sku}" /></td><td><c:out value="${l.ProductName}" /> - ${l.Size}</td>
                        <td>${l.RequestedQty}</td><td>${l.Available}</td>
                        <td>${t.Status == 'REQUESTED' ? '' : l.Quantity}</td>
                        <td>${l.ReceivedQty}</td><td>${l.DamagedQty}</td></tr>
                </c:if>
            </c:forEach>
        </table>
        <c:if test="${t.Status == 'APPROVED'}">
            <p><button class="btn">Xuất hàng</button></p>
        </c:if>
    </form>
</c:forEach>
</div></main></body></html>
