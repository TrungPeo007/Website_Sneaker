<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="_header.jsp" %>
<h1>Xin cấp hàng</h1>
<form class="card" method="post" action="${ctx}/branch/requests">
    <div id="rows">
        <div class="row">
            <select name="detailId" required>
                <option value="">-- Chọn sản phẩm / size --</option>
                <c:forEach var="v" items="${variants}">
                    <option value="${v.ProductDetailId}"><c:out value="${v.Sku}" /> - <c:out value="${v.ProductName}" /> - size ${v.Size} (đang có ${v.Here})</option>
                </c:forEach>
            </select>
            <input type="number" name="quantity" min="1" placeholder="Số lượng" required>
        </div>
    </div>
    <div class="row">
        <input name="note" maxlength="500" placeholder="Ghi chú">
        <button type="button" class="btn gray" id="add">+ Thêm dòng</button>
        <button class="btn">Gửi yêu cầu</button>
    </div>
</form>

<h3>Yêu cầu của chi nhánh</h3>
<c:forEach var="t" items="${transfers}">
    <form class="card" method="post" action="${ctx}/branch/requests/${t.TransferId}/receive">
        <p><strong>#${t.TransferId}</strong>
            <span class="tag ${t.Status == 'RECEIVED' ? 'COMPLETED' : t.Status == 'REQUESTED' ? 'PENDING' : t.Status}">${t.Status == 'REQUESTED' ? 'Chờ kho duyệt' : t.Status == 'APPROVED' ? 'Đã duyệt, đang giữ hàng' : t.Status == 'IN_TRANSIT' ? 'Đang giao' : t.Status == 'RECEIVED' ? 'Đã nhận' : t.Status == 'REJECTED' ? 'Bị từ chối' : 'Đã hủy'}</span>
            <c:if test="${not empty t.ReplyNote}"> · Kho trả lời: <c:out value="${t.ReplyNote}" /></c:if></p>
        <table>
            <tr><th>SKU</th><th>Sản phẩm</th><th>Xin</th><th>Duyệt</th><th>Đạt</th><th>Hỏng</th></tr>
            <c:forEach var="l" items="${lines}">
                <c:if test="${l.TransferId == t.TransferId}">
                    <tr><td><c:out value="${l.Sku}" /></td><td><c:out value="${l.ProductName}" /> - ${l.Size}</td>
                        <td>${l.RequestedQty}</td><td>${t.Status == 'REQUESTED' ? '' : l.Quantity}</td>
                        <c:choose>
                            <c:when test="${t.Status == 'IN_TRANSIT'}">
                                <td><input type="hidden" name="detailId" value="${l.ProductDetailId}">
                                    <input type="number" name="good" min="0" max="${l.Quantity}" value="${l.Quantity}" required></td>
                                <td><input type="number" name="damaged" min="0" max="${l.Quantity}" value="0" required></td>
                            </c:when>
                            <c:otherwise><td>${l.ReceivedQty}</td><td>${l.DamagedQty}</td></c:otherwise>
                        </c:choose>
                    </tr>
                </c:if>
            </c:forEach>
        </table>
        <c:if test="${t.Status == 'IN_TRANSIT'}">
            <div class="row gap-top">
                <input name="note" maxlength="500" placeholder="Ghi chú (bắt buộc nếu thiếu / hỏng)">
                <button class="btn">Xác nhận đã nhận</button>
            </div>
        </c:if>
        <c:if test="${t.Status == 'REQUESTED'}">
            <p><button class="btn danger" formaction="${ctx}/branch/requests/${t.TransferId}/cancel" formnovalidate>Hủy yêu cầu</button></p>
        </c:if>
    </form>
</c:forEach>
<script>
    document.getElementById('add').onclick = function () {
        var rows = document.getElementById('rows');
        var row = rows.firstElementChild.cloneNode(true);
        row.querySelectorAll('select, input').forEach(function (el) { el.value = ''; });
        rows.appendChild(row);
    };
</script>
</div></main></body></html>
