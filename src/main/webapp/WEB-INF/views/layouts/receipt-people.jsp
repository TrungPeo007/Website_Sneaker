<%@ page pageEncoding="UTF-8" %>
<%-- Người lập và người duyệt của phiếu nhập --%>
<div class="receipt-people">
    <div class="receipt-person">
        <small>Người lập phiếu</small>
        <strong><c:out value="${staffNames[receipt.CreatedBy]}" /></strong>
        <span><fmt:formatDate value="${receipt.CreatedAt}" pattern="HH:mm dd/MM/yyyy" /></span>
    </div>
    <div class="receipt-person">
        <small>Người duyệt</small>
        <c:choose>
            <c:when test="${not empty receipt.ApprovedBy}">
                <strong><c:out value="${staffNames[receipt.ApprovedBy]}" /></strong>
                <span><fmt:formatDate value="${receipt.ApprovedAt}" pattern="HH:mm dd/MM/yyyy" /></span>
            </c:when>
            <c:otherwise><strong>Chưa duyệt</strong></c:otherwise>
        </c:choose>
    </div>
</div>
