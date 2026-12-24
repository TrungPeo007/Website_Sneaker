<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="../_header.jsp" %>
<%@ include file="_dash-style.jsp" %>
<h1>Nhân viên kho</h1>
<div class="kpis">
    <div class="kpi"><span>Việc cần làm</span><b>${todo}</b></div>
    <div class="kpi"><span>Đang chờ duyệt</span><b>${pending}</b></div>
    <div class="kpi"><span>Đang chờ hàng</span><b>${waiting}</b></div>
</div>
<p><a class="btn" href="${ctx}/warehouse/receipts/new">+ Tạo phiếu nhập</a></p>

<h3>Cần xử lý</h3>
<c:forEach var="r" items="${receipts}">
    <c:if test="${not empty r.task}">
        <c:set var="base" value="${ctx}/warehouse/receipts/${r.ReceiptId}" />
        <section class="task">
            <header>
                <a href="${base}">${r.ReceiptCode}</a>
                <span><c:out value="${r.SupplierName}" /> (đã nhận ${r.Got}/${r.Qty} đôi)</span>
            </header>
            <c:choose>
                <c:when test="${r.task == 'SUBMIT'}">
                    <p>Phiếu nháp, ${r.Qty} đôi, <fmt:formatNumber value="${r.Total}" pattern="#,##0" />₫</p>
                    <div class="row">
                        <form method="post" action="${base}/submit"><input type="hidden" name="back" value="1"><button class="btn">Gửi duyệt</button></form>
                        <form method="post" action="${base}/cancel"><input type="hidden" name="back" value="1"><button class="btn gray">Hủy phiếu</button></form>
                    </div>
                </c:when>
                <c:when test="${r.task == 'RECEIVE'}">
                    <form method="post" action="${base}/receive">
                        <input type="hidden" name="back" value="1">
                        <div class="scroll"><table>
                            <tr><th>Sản phẩm</th><th>Size</th><th>Còn thiếu</th><th>Đạt lần này</th><th>Lỗi</th></tr>
                            <c:forEach var="l" items="${r.lines}">
                                <tr>
                                    <td><c:out value="${l.ProductName}" /></td><td>${l.Size}</td><td>${l.Remain}</td>
                                    <td><input type="hidden" name="detailId" value="${l.ProductDetailId}">
                                        <input type="number" name="good" min="0" max="${l.Remain}" value="0" required></td>
                                    <td><input type="number" name="defect" min="0" value="0" required></td>
                                </tr>
                            </c:forEach>
                        </table></div>
                        <div class="row">
                            <input name="note" maxlength="500" placeholder="Ghi chú thiếu / lỗi">
                            <button class="btn">Ghi kiểm nhận</button>
                        </div>
                    </form>
                </c:when>
                <c:otherwise>
                    <p>Đã ghi ${r.Good} đôi đạt, ${r.Defect} đôi lỗi. Đang chờ trưởng kho xác nhận.</p>
                    <form method="post" action="${base}/deliveries/${r.PendingId}/void">
                        <input type="hidden" name="back" value="1"><button class="btn gray">Nhập lại</button></form>
                </c:otherwise>
            </c:choose>
        </section>
    </c:if>
</c:forEach>

<%@ include file="_dash-list.jsp" %>
</div></main></body></html>
