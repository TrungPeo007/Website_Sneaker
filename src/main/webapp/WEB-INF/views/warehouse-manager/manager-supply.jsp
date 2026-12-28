<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="manager-header.jsp" %>
<h1>Cấp hàng chi nhánh</h1>
<c:if test="${empty transfers}"><div class="card">Chưa có yêu cầu nào.</div></c:if>
<c:forEach var="t" items="${transfers}">
    <c:set var="base" value="${ctx}/warehouse-manager/supply/${t.TransferId}" />
    <form class="card gap-top" method="post" action="${base}/review">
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
                        <td><c:choose>
                            <c:when test="${t.Status == 'REQUESTED'}">
                                <input type="hidden" name="detailId" value="${l.ProductDetailId}">
                                <input type="number" name="quantity" min="0" max="${l.RequestedQty}" value="${l.RequestedQty}" required>
                            </c:when>
                            <c:otherwise>${l.Quantity}</c:otherwise>
                        </c:choose></td>
                        <td>${l.ReceivedQty}</td><td>${l.DamagedQty}</td></tr>
                </c:if>
            </c:forEach>
        </table>
        <c:if test="${t.Status == 'REQUESTED'}">
            <div class="row gap-top">
                <input name="note" maxlength="500" placeholder="Lý do (bắt buộc nếu duyệt thiếu / từ chối)">
                <button class="btn" name="approve" value="true">Duyệt &amp; giữ hàng</button>
                <button class="btn gray" name="approve" value="false" formnovalidate>Từ chối</button>
            </div>
        </c:if>
        <c:if test="${t.Status == 'APPROVED'}">
            <p><button class="btn gray" formaction="${base}/cancel">Hủy, nhả hàng giữ</button></p>
        </c:if>
    </form>
</c:forEach>
</div></main></body></html>
