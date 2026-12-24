<%@ page pageEncoding="UTF-8" %>
    <h3>Tất cả phiếu</h3>
    <div class="card scroll">
        <table>
            <tr>
                <th>Mã phiếu</th>
                <th>Nhà cung cấp</th>
                <th>Đã nhận</th>
                <th>Trạng thái</th>
                <th>Ngày tạo</th>
            </tr>
            <c:forEach var="r" items="${receipts}">
                <tr>
                    <td><a href="${ctx}/warehouse/receipts/${r.ReceiptId}">${r.ReceiptCode}</a></td>
                    <td>
                        <c:out value="${r.SupplierName}" />
                    </td>
                    <td>${r.Got}/${r.Qty}<br><progress class="bar" max="${r.Qty}" value="${r.Got}"></progress></td>
                    <td>${r.Status == 'DRAFT' ? 'Nháp' : r.Status == 'PENDING' ? 'Chờ duyệt' : r.Status == 'APPROVED' ?
                        (not empty r.PendingId ? 'Chờ xác nhận' : r.Got >= r.Qty ? 'Đủ hàng, chờ khóa' : 'Chờ hàng') :
                        r.Status == 'COMPLETED' ? 'Đã khóa' : r.Status == 'REJECTED' ? 'Từ chối' : 'Đã hủy'}</td>
                    <td>
                        <fmt:formatDate value="${r.CreatedAt}" pattern="dd/MM/yyyy HH:mm" />
                    </td>
                </tr>
            </c:forEach>
        </table>
    </div>