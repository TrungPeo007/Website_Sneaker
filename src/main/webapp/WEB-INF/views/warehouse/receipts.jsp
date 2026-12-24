<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="_header.jsp" %>
<h1>Duyệt phiếu &amp; công nợ</h1>
<c:if test="${not empty debts}">
    <div class="card">
        <table>
            <tr><th>Nhà cung cấp</th><th>Còn nợ</th><th>Hạn gần nhất</th></tr>
            <c:forEach var="n" items="${debts}">
                <tr><td><c:out value="${n.SupplierName}" /></td>
                    <td><strong><fmt:formatNumber value="${n.Debt}" pattern="#,##0" />₫</strong></td>
                    <td><fmt:formatDate value="${n.NextDue}" pattern="dd/MM/yyyy" /></td></tr>
            </c:forEach>
        </table>
    </div>
</c:if>
<h3>Phiếu nhập</h3>
<div class="card">
    <table>
        <tr><th>Mã phiếu</th><th>Nhà cung cấp</th><th>Số đôi</th><th>Tiền hàng</th><th>Trạng thái</th><th>Ngày tạo</th></tr>
        <c:forEach var="r" items="${receipts}">
            <tr>
                <td><a href="${ctx}/bod/receipts/${r.ReceiptId}">${r.ReceiptCode}</a></td>
                <td><c:out value="${empty r.SupplierName ? 'Sản xuất tại shop' : r.SupplierName}" /></td>
                <td>${r.TotalQty}</td>
                <td><fmt:formatNumber value="${r.TotalCost}" pattern="#,##0" />₫</td>
                <td><span class="tag ${r.Status}">${r.Status == 'DRAFT' ? 'Nháp' : r.Status == 'PENDING' ? 'Chờ duyệt' : r.Status == 'APPROVED' ? 'Chờ hàng' : r.Status == 'COMPLETED' ? 'Đã khóa' : r.Status == 'REJECTED' ? 'Từ chối' : 'Đã hủy'}</span></td>
                <td><fmt:formatDate value="${r.CreatedAt}" pattern="dd/MM/yyyy HH:mm" /></td>
            </tr>
        </c:forEach>
    </table>
    <c:if test="${empty receipts}"><p>Chưa có phiếu nào.</p></c:if>
</div>
</div></main></body></html>
