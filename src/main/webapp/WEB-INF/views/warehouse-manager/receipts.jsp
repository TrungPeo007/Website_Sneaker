<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="../warehouse/_header.jsp" %>
<h1>Trưởng kho - Phiếu nhập</h1>
<div class="card">
    <table>
        <tr><th>Mã phiếu</th><th>Nhà cung cấp</th><th>Số đôi</th><th>Tiền hàng</th><th>Trạng thái</th></tr>
        <c:forEach var="r" items="${receipts}">
            <tr>
                <td><a href="${ctx}/warehouse-manager/receipts/${r.ReceiptId}">${r.ReceiptCode}</a></td>
                <td><c:out value="${r.SupplierName}" /></td>
                <td>${r.TotalQty}</td>
                <td><fmt:formatNumber value="${r.TotalCost}" pattern="#,##0" />₫</td>
                <td>${r.Status == 'DRAFT' ? 'Nháp' : r.Status == 'PENDING' ? 'Chờ duyệt' : r.Status == 'APPROVED' ? 'Chờ hàng' : r.Status == 'COMPLETED' ? 'Đã khóa' : r.Status == 'REJECTED' ? 'Từ chối' : 'Đã hủy'}</td>
            </tr>
        </c:forEach>
    </table>
    <c:if test="${empty receipts}"><p>Chưa có phiếu nào.</p></c:if>
</div>
</div></main></body></html>