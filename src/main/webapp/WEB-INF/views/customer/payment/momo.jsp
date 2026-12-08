<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.fmt" prefix="fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Thanh toán bằng ví MoMo - PolySneaker</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Nunito+Sans:wght@400;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${ctx}/static/assets/css/customer/momo.css">
</head>
<body class="mm-body">

    <main class="mm-card">

        <p class="mm-test">Đây là ví MoMo thử nghiệm của PolySneaker. Tiền trong ví là tiền giả lập.</p>

        <header class="mm-head">
            <span class="mm-logo" aria-hidden="true">mo</span>
            <div>
                <h1>Thanh toán bằng ví MoMo</h1>
                <p>Người nhận tiền: PolySneaker, đơn #<c:out value="${order.OrderId}" /></p>
            </div>
        </header>

        <ul class="mm-lines">
            <c:forEach var="it" items="${lines}">
                <li>
                    <span>
                        <b><c:out value="${it.ProductName}" /></b>
                        <small>Size <fmt:formatNumber value="${it.Size}" pattern="#.#" />, số lượng <c:out value="${it.Quantity}" /></small>
                    </span>
                    <span class="mm-num"><fmt:formatNumber value="${it.LineTotal}" pattern="#,##0" />₫</span>
                </li>
            </c:forEach>
        </ul>

        <%-- Phần đáng nhớ của trang: phép tính số dư, để khách thấy tiền bị trừ đi bao nhiêu --%>
        <section class="mm-calc" aria-label="Số dư ví trước và sau khi thanh toán">
            <p class="mm-who">Ví của <b><c:out value="${username}" /></b></p>
            <div class="mm-row">
                <span>Số dư hiện tại</span>
                <span class="mm-num"><fmt:formatNumber value="${balance}" pattern="#,##0" />₫</span>
            </div>
            <div class="mm-row pay">
                <span>Thanh toán đơn #<c:out value="${order.OrderId}" /></span>
                <span class="mm-num">&minus; <fmt:formatNumber value="${amount}" pattern="#,##0" />₫</span>
            </div>
            <div class="mm-row after ${enough ? '' : 'short'}">
                <span>Số dư sau thanh toán</span>
                <span class="mm-num">
                    <c:choose>
                        <c:when test="${enough}"><fmt:formatNumber value="${balance - amount}" pattern="#,##0" />₫</c:when>
                        <c:otherwise>Không đủ</c:otherwise>
                    </c:choose>
                </span>
            </div>
        </section>

        <c:if test="${not empty error}">
            <div class="mm-alert" role="alert"><c:out value="${error}" /></div>
        </c:if>
        <c:if test="${not enough}">
            <div class="mm-alert" role="alert">Số dư ví chưa đủ để thanh toán đơn này.</div>
        </c:if>

        <form id="mmForm" method="post" action="${ctx}/pay/momo/${order.OrderId}">
            <button type="submit" class="mm-btn" ${enough ? '' : 'disabled'}>
                Thanh toán <fmt:formatNumber value="${amount}" pattern="#,##0" />₫
            </button>
        </form>

        <a class="mm-later" href="${ctx}/orders/${order.OrderId}/success">Để sau, quay lại đơn hàng</a>
    </main>

    <script>
        (function () {
            var form = document.getElementById('mmForm');
            var sent = false;
            form.addEventListener('submit', function (e) {
                if (sent) { e.preventDefault(); return; }
                sent = true;
                var btn = form.querySelector('.mm-btn');
                if (btn) { btn.disabled = true; btn.textContent = 'Đang thanh toán...'; }
            });
        })();
    </script>
</body>
</html>
