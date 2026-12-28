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
</div></main></body></html>
