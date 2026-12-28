<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="_header.jsp" %>
<h1>Phiếu nhập kho</h1>
<div class="card">
    <table>
        <tr><th>Mã phiếu</th><th>Loại</th><th>Nhà cung cấp</th><th>Số đôi đặt</th><th>Tiền hàng</th><th>Trạng thái</th><th>Ngày tạo</th></tr>
        <c:forEach var="r" items="${receipts}">
            <tr>
                <td><a href="${ctx}/warehouse/receipts/${r.ReceiptId}">${r.ReceiptCode}</a></td>
                <td>${r.ReceiptType == 'PRODUCTION' ? 'Sản xuất tại shop' : 'Nhập mua'}</td>
                <td><c:out value="${r.SupplierName}" /></td>
                <td>${r.TotalQty}</td>
                <td><fmt:formatNumber value="${r.TotalCost}" pattern="#,##0" />₫</td>
                <td>${r.Status == 'DRAFT' ? 'Nháp' : r.Status == 'PENDING' ? 'Chờ duyệt' : r.Status == 'APPROVED' ? 'Đã duyệt, chờ hàng' : r.Status == 'COMPLETED' ? 'Đã khóa' : r.Status == 'REJECTED' ? 'Từ chối' : 'Đã hủy'}</td>
                <td><fmt:formatDate value="${r.CreatedAt}" pattern="dd/MM/yyyy HH:mm" /></td>
            </tr>
        </c:forEach>
    </table>
    <c:if test="${empty receipts}"><p>Chưa có phiếu nào.</p></c:if>
</div>
<c:if test="${not empty debts}">
    <h3>Công nợ nhà cung cấp</h3>
    <div class="card">
        <table>
            <tr><th>Nhà cung cấp</th><th>Còn nợ</th><th>Hạn gần nhất</th></tr>
            <c:forEach var="n" items="${debts}">
                <tr><td><c:out value="${n.SupplierName}" /></td>
                    <td><fmt:formatNumber value="${n.Debt}" pattern="#,##0" />₫</td>
                    <td><fmt:formatDate value="${n.NextDue}" pattern="dd/MM/yyyy" /></td></tr>
            </c:forEach>
        </table>
    </div>
</c:if>
</div></main></body></html> 
