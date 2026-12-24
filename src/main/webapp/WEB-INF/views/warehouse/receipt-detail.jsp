<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="_header.jsp" %>
<c:set var="st" value="${receipt.Status}" />
<c:set var="manager" value="${me.role == 'WAREHOUSE_MANAGER'}" />
<c:set var="mine" value="${me.id == receipt.CreatedBy}" />
<c:set var="kho" value="${me.role != 'BOD'}" />
<c:set var="base" value="${ctx}/warehouse/receipts/${receipt.ReceiptId}" />
<c:set var="waiting" value="${false}" />
<c:forEach var="x" items="${deliveries}">
    <c:if test="${x.Status == 'PENDING'}"><c:set var="waiting" value="${true}" /></c:if>
</c:forEach>

<c:set var="canEdit" value="${st == 'DRAFT' and mine}" />
<c:set var="remaining" value="${0}" />
<c:forEach var="l" items="${lines}"><c:set var="remaining" value="${remaining + l.Quantity - l.Received}" /></c:forEach>

<h1>Phiếu ${receipt.ReceiptCode}</h1>
<p>
    ${receipt.ReceiptType == 'PRODUCTION' ? 'Sản xuất tại shop' : 'Nhập mua'}
    · <strong>${st == 'DRAFT' ? 'Nháp' : st == 'PENDING' ? 'Chờ duyệt' : st == 'APPROVED' ? 'Đã duyệt, chờ hàng' : st == 'COMPLETED' ? 'Đã khóa' : st == 'REJECTED' ? 'Từ chối' : 'Đã hủy'}</strong>
    <c:if test="${not empty receipt.SupplierName}"> · <c:out value="${receipt.SupplierName}" /></c:if>
    <c:if test="${not empty receipt.Note}"> · <c:out value="${receipt.Note}" /></c:if>
    <c:if test="${not empty receipt.ReviewNote}"><br>Phản hồi: <c:out value="${receipt.ReviewNote}" /></c:if>
</p>

<%-- Bảng hàng; khi đang chờ hàng thì kiêm luôn form kiểm nhận --%>
<c:set var="canReceive" value="${st == 'APPROVED' and not waiting and kho and remaining > 0}" />
<form class="card" method="post" action="${base}/${canEdit ? 'edit' : 'receive'}">
    <table>
        <tr><th>SKU</th><th>Sản phẩm</th><th>Size</th><th>Đặt</th><th>Đã nhận</th><th>Đơn giá</th>
            <c:if test="${canReceive}"><th>Đạt lần này</th><th>Lỗi</th></c:if></tr>
        <c:forEach var="l" items="${lines}">
            <tr>
                <td><c:out value="${l.Sku}" /></td>
                <td><c:out value="${l.ProductName}" /></td>
                <td>${l.Size}</td>
                <c:choose>
                    <c:when test="${canEdit}">
                        <td><input type="hidden" name="detailId" value="${l.ProductDetailId}">
                            <input type="number" name="quantity" min="1" value="${l.Quantity}" required></td>
                        <td>${l.Received}</td>
                        <td><input type="number" name="unitCost" min="1" value="${l.UnitCost}" required></td>
                    </c:when>
                    <c:otherwise>
                        <td>${l.Quantity}</td>
                        <td>${l.Received}</td>
                        <td><fmt:formatNumber value="${l.UnitCost}" pattern="#,##0" />₫</td>
                    </c:otherwise>
                </c:choose>
                <c:if test="${canReceive}">
                    <td><input type="hidden" name="detailId" value="${l.ProductDetailId}">
                        <input type="number" name="good" min="0" max="${l.Quantity - l.Received}" value="0" required></td>
                    <td><input type="number" name="defect" min="0" value="0" required></td>
                </c:if>
            </tr>
        </c:forEach>
    </table>
    <c:if test="${canEdit}"><p><button class="btn">Lưu chỉnh sửa</button> (lưu trước rồi mới gửi duyệt)</p></c:if>
    <c:if test="${canReceive}">
        <div class="row gap-top">
            <input name="note" maxlength="500" placeholder="Ghi chú giao thiếu / thừa / lỗi">
            <button class="btn">Ghi kiểm nhận</button>
        </div>
    </c:if>
</form>

<c:if test="${not empty deliveries}">
    <h3>Các lần nhận</h3>
    <div class="card">
        <table>
            <tr><th>Thời gian</th><th>Người kiểm</th><th>Đạt</th><th>Lỗi</th><th>Ghi chú</th><th>Trạng thái</th></tr>
            <c:forEach var="x" items="${deliveries}">
                <tr>
                    <td><fmt:formatDate value="${x.ReceivedAt}" pattern="dd/MM/yyyy HH:mm" /></td>
                    <td><c:out value="${x.Username}" /></td>
                    <td>${x.Good}</td>
                    <td>${x.Defect}</td>
                    <td><c:out value="${x.Note}" /></td>
                    <td>
                        ${x.Status == 'POSTED' ? 'Đã nhập kho' : x.Status == 'PENDING' ? 'Chờ xác nhận' : 'Đã hủy'}
                        <c:if test="${x.Status == 'PENDING' and st == 'APPROVED'}">
                            <c:if test="${manager and me.id != x.ReceivedBy}">
                                <form method="post" action="${base}/deliveries/${x.DeliveryId}/post" class="inline">
                                    <button class="btn">Xác nhận nhập</button></form>
                            </c:if>
                            <c:if test="${kho}">
                                <form method="post" action="${base}/deliveries/${x.DeliveryId}/void" class="inline">
                                    <button class="btn gray">Nhập lại</button></form>
                            </c:if>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
        </table>
    </div>
</c:if>

<c:if test="${st == 'APPROVED' or st == 'COMPLETED'}">
    <h3>Chi phí nhập</h3>
    <div class="card">
        <table>
            <c:forEach var="k" items="${costs}">
                <tr><td><c:out value="${k.CostName}" /></td>
                    <td><fmt:formatNumber value="${k.Amount}" pattern="#,##0" />₫</td>
                    <td>${k.PaidToSupplier ? 'Trả nhà cung cấp' : 'Trả bên khác'}</td>
                    <td><c:out value="${k.DocumentRef}" /></td></tr>
            </c:forEach>
        </table>
        <c:if test="${st == 'APPROVED' and kho}">
            <form method="post" action="${base}/costs" class="row">
                <input name="name" maxlength="150" placeholder="Vận chuyển, bốc xếp..." required>
                <input type="number" name="amount" min="1" placeholder="Số tiền" required>
                <input name="documentRef" maxlength="100" placeholder="Số chứng từ">
                <label><input type="checkbox" name="paidToSupplier" value="true"> Trả nhà cung cấp</label>
                <button class="btn">Thêm chi phí</button>
            </form>
        </c:if>
    </div>
</c:if>

<c:if test="${not empty allocations}">
    <h3>Phân bổ chi phí và giá vốn</h3>
    <div class="card">
        <table>
            <tr><th>SKU</th><th>Thực nhận</th><th>Tiền hàng</th><th>Chi phí phân bổ</th><th>Giá vốn trước</th><th>Giá vốn sau</th><th>Phần của hàng đã bán</th></tr>
            <c:forEach var="a" items="${allocations}">
                <tr><td><c:out value="${a.Sku}" /></td><td>${a.ReceivedQty}</td>
                    <td><fmt:formatNumber value="${a.GoodsValue}" pattern="#,##0" />₫</td>
                    <td><fmt:formatNumber value="${a.Allocated}" pattern="#,##0" />₫</td>
                    <td><fmt:formatNumber value="${a.AvgBefore}" pattern="#,##0" />₫</td>
                    <td><fmt:formatNumber value="${a.AvgAfter}" pattern="#,##0" />₫</td>
                    <td><fmt:formatNumber value="${a.Unabsorbed}" pattern="#,##0" />₫</td></tr>
            </c:forEach>
        </table>
    </div>
</c:if>

<c:if test="${st == 'COMPLETED' and (payable > 0 or paid > 0)}">
    <h3>Công nợ</h3>
    <div class="card">
        <p>Phải trả <fmt:formatNumber value="${payable}" pattern="#,##0" />₫
           · Đã trả <fmt:formatNumber value="${paid}" pattern="#,##0" />₫
           · Còn nợ <strong><fmt:formatNumber value="${payable - paid}" pattern="#,##0" />₫</strong>
           <c:if test="${not empty receipt.DueDate}"> · Hạn <fmt:formatDate value="${receipt.DueDate}" pattern="dd/MM/yyyy" /></c:if></p>
        <table>
            <c:forEach var="p" items="${payments}">
                <tr><td><fmt:formatDate value="${p.PaidAt}" pattern="dd/MM/yyyy HH:mm" /></td>
                    <td><fmt:formatNumber value="${p.Amount}" pattern="#,##0" />₫</td>
                    <td><c:out value="${p.DocumentRef}" /></td><td><c:out value="${p.Username}" /></td></tr>
            </c:forEach>
        </table>
        <c:if test="${me.role == 'BOD' and payable > paid}">
            <form method="post" action="${base}/payments" class="row">
                <input type="number" name="amount" min="1" max="${payable - paid}" placeholder="Số tiền" required>
                <input name="documentRef" maxlength="100" placeholder="Số chứng từ" required>
                <button class="btn">Xác nhận thanh toán</button>
            </form>
        </c:if>
    </div>
</c:if>

<c:if test="${st == 'COMPLETED'}">
    <h3>Chứng từ điều chỉnh</h3>
    <div class="card">
        <table>
            <c:forEach var="j" items="${adjustments}">
                <tr>
                    <td>${j.AdjustType == 'STOCK' ? 'Tồn kho' : 'Công nợ'}</td>
                    <td><c:choose>
                        <c:when test="${j.AdjustType == 'STOCK'}"><c:out value="${j.Sku}" />: ${j.Quantity} đôi</c:when>
                        <c:otherwise><fmt:formatNumber value="${j.Amount}" pattern="#,##0" />₫</c:otherwise>
                    </c:choose></td>
                    <td><c:out value="${j.Reason}" /></td>
                    <td><c:out value="${j.Username}" /></td>
                    <td>
                        ${j.Status == 'APPROVED' ? 'Đã duyệt' : j.Status == 'REJECTED' ? 'Từ chối' : 'Chờ duyệt'}
                        <c:if test="${j.Status == 'PENDING' and me.id != j.CreatedBy and (manager or me.role == 'BOD')}">
                            <form method="post" action="${base}/adjustments/${j.AdjustId}/review" class="inline">
                                <button class="btn" name="approve" value="true">Duyệt</button>
                                <button class="btn gray" name="approve" value="false">Từ chối</button>
                            </form>
                        </c:if>
                    </td>
                </tr>
            </c:forEach>
        </table>
        <c:if test="${kho}">
            <form method="post" action="${base}/adjustments" class="row gap-top">
                <select name="type">
                    <option value="STOCK">Điều chỉnh tồn kho</option>
                    <option value="DEBT">Điều chỉnh công nợ</option>
                </select>
                <select name="detailId">
                    <c:forEach var="l" items="${lines}">
                        <option value="${l.ProductDetailId}"><c:out value="${l.Sku}" /></option>
                    </c:forEach>
                </select>
                <input type="number" name="quantity" placeholder="Số đôi (+/-), nếu chỉnh tồn">
                <input type="number" name="amount" placeholder="Số tiền (+/-), nếu chỉnh nợ">
                <input name="reason" maxlength="500" placeholder="Lý do" required>
                <button class="btn">Lập chứng từ</button>
            </form>
        </c:if>
    </div>
</c:if>

<c:if test="${st == 'PENDING'}"><p>Người duyệt theo hạn mức: <strong>${approverRole == 'BOD' ? 'BOD' : 'Quản lý kho'}</strong></p></c:if>
<div class="row gap-top">
    <c:if test="${st == 'DRAFT' and mine}">
        <form method="post" action="${base}/submit"><button class="btn">Gửi duyệt</button></form>
        <form method="post" action="${base}/cancel"><button class="btn gray">Hủy phiếu</button></form>
    </c:if>
    <c:if test="${st == 'PENDING' and me.role == approverRole and not mine}">
        <form method="post" action="${base}/review" class="row">
            <input name="note" maxlength="500" placeholder="Lý do (bắt buộc nếu trả về / từ chối)">
            <button class="btn" name="decision" value="APPROVED">Duyệt</button>
            <button class="btn gray" name="decision" value="DRAFT">Trả về sửa</button>
            <button class="btn gray" name="decision" value="REJECTED">Từ chối</button>
        </form>
    </c:if>
    <c:if test="${st == 'APPROVED' and not waiting and (manager or me.role == 'BOD')}">
        <form method="post" action="${base}/lock" class="row">
            <input name="note" maxlength="500" placeholder="Cách xử lý hàng thiếu / lỗi">
            <label>Hạn trả <input type="date" name="dueDate"></label>
            <button class="btn gray">Khóa đợt</button>
        </form>
    </c:if>
</div>
</div></main></body></html>
