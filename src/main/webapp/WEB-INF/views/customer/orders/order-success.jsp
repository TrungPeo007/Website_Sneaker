<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.fmt" prefix="fmt" %>
<%@ taglib uri="jakarta.tags.functions" prefix="fn" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />

<%-- ===== Dữ liệu đơn (key đã xác nhận: OrderId, ReceiverName, Phone, Address, Status, PaymentStatus, TotalAmount) ===== --%>
<c:set var="st" value="${fn:toUpperCase(order.Status)}" />
<c:set var="pay" value="${fn:toUpperCase(order.PaymentStatus)}" />
<c:set var="created" value="${not empty order.CreatedAt ? order.CreatedAt : order.OrderDate}" />
<c:set var="sub" value="${order.SubTotal}" />
<c:set var="disc" value="${not empty order.DiscountAmount ? order.DiscountAmount : (not empty order.TotalDiscount ? order.TotalDiscount : order.Discount)}" />
<c:set var="ship" value="${order.ShippingFee}" />
<c:set var="note" value="${order.Note}" />

<%-- tiến trình: 1 = đã đặt, 2 = đóng gói, 3 = đang giao, 4 = đã nhận --%>
<c:choose>
    <c:when test="${st == 'DELIVERED' or st == 'COMPLETED'}"><c:set var="step" value="4" /></c:when>
    <c:when test="${st == 'SHIPPING' or st == 'SHIPPED'}"><c:set var="step" value="3" /></c:when>
    <c:when test="${st == 'CONFIRMED' or st == 'PACKING' or st == 'PROCESSING'}"><c:set var="step" value="2" /></c:when>
    <c:otherwise><c:set var="step" value="1" /></c:otherwise>
</c:choose>

<c:set var="first" value="${lines[0]}" />
<c:set var="heroImg" value="${not empty first.MainImageUrl ? first.MainImageUrl : (not empty first.mainImageUrl ? first.mainImageUrl : first.ImageUrl)}" />

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Đặt hàng thành công #${order.OrderId} - PolySneaker</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Nunito+Sans:wght@400;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${ctx}/static/assets/css/customer/checkout.css">
    <link rel="stylesheet" href="${ctx}/static/assets/css/customer/order-success.css">
</head>
<body class="co-body">

    <header class="co-top">
        <a class="co-brand" href="${ctx}/">Poly<b>Sneaker</b></a>
        <a class="co-bag" href="${ctx}/shop" aria-label="Tiếp tục mua sắm">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                 stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                <path d="M6 8h12l1 12H5L6 8z" />
                <path d="M9 8V7a3 3 0 0 1 6 0v1" />
            </svg>
        </a>
    </header>

    <main class="os-page">

        <%-- ===== CỘT TRÁI: ảnh giày lớn ===== --%>
        <section class="os-hero" aria-hidden="true">
            <div class="os-hero-box">
                <span class="os-sticker">Đã đặt!</span>
                <c:choose>
                    <c:when test="${empty heroImg}">
                        <div class="os-hero-empty">Poly<b>Sneaker</b></div>
                    </c:when>
                    <c:when test="${fn:startsWith(heroImg, 'http')}"><img src="<c:out value='${heroImg}'/>" alt=""></c:when>
                    <c:when test="${fn:startsWith(heroImg, '/')}"><img src="${ctx}<c:out value='${heroImg}'/>" alt=""></c:when>
                    <c:otherwise><img src="${ctx}/static/assets/images/<c:out value='${heroImg}'/>" alt=""></c:otherwise>
                </c:choose>
            </div>
            <p class="os-hero-text">Giày đã về tay,<br>chỉ còn chờ lên chân.</p>
        </section>

        <%-- ===== CỘT PHẢI: hóa đơn ===== --%>
        <section class="os-billcol">
            <article class="os-bill">

                <div class="os-bill-top">
                    <span class="os-logo">Poly<b>Sneaker</b></span>
                    <span class="os-meta">
                        <b>#<c:out value="${order.OrderId}" /></b>
                        <c:if test="${not empty created}">
                            <small><c:out value="${fn:replace(fn:substring(created, 0, 16), 'T', ' ')}" /></small>
                        </c:if>
                    </span>
                </div>

                <div class="os-ok">
                    <span class="os-check" aria-hidden="true">
                        <svg width="30" height="30" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                             stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"><path d="M5 12l5 5l10-10" /></svg>
                    </span>
                    <h1>Đặt hàng thành công!</h1>
                    <p>Cảm ơn bạn đã chọn PolySneaker. Shop sẽ sớm xác nhận và đóng gói đơn cho bạn.</p>
                </div>

                <ol class="os-steps" aria-label="Tiến trình đơn hàng">
                    <li class="${step >= 1 ? 'done' : ''}"><i>${step > 1 ? '✓' : '1'}</i><span>Đã đặt hàng</span></li>
                    <li class="${step >= 2 ? 'done' : ''}"><i>${step > 2 ? '✓' : '2'}</i><span>Đóng gói</span></li>
                    <li class="${step >= 3 ? 'done' : ''}"><i>${step > 3 ? '✓' : '3'}</i><span>Đang giao</span></li>
                    <li class="${step >= 4 ? 'done' : ''}"><i>${step >= 4 ? '✓' : '4'}</i><span>Đã nhận</span></li>
                </ol>

                <h2 class="os-h">Chi tiết đơn hàng</h2>
                <ul class="os-items">
                    <c:forEach var="it" items="${lines}">
                        <c:set var="iname" value="${not empty it.ProductName ? it.ProductName : it.productName}" />
                        <c:set var="isize" value="${not empty it.Size ? it.Size : it.size}" />
                        <c:set var="iqty" value="${not empty it.Quantity ? it.Quantity : it.quantity}" />
                        <c:set var="iprice" value="${not empty it.SalePrice ? it.SalePrice : (not empty it.UnitPrice ? it.UnitPrice : (not empty it.Price ? it.Price : it.price))}" />
                        <c:set var="iline" value="${not empty it.LineTotal ? it.LineTotal : (not empty it.TotalPrice ? it.TotalPrice : iprice * iqty)}" />
                        <li>
                            <span class="os-iname">
                                <b><c:out value="${iname}" /></b>
                                <small>
                                    <c:if test="${not empty isize}">Size <fmt:formatNumber value="${isize}" pattern="#.#" /> · </c:if>
                                    SL <c:out value="${iqty}" />
                                </small>
                            </span>
                            <span class="os-iprice"><fmt:formatNumber value="${iline}" pattern="#,##0" />₫</span>
                        </li>
                    </c:forEach>
                </ul>

                <div class="os-sums">
                    <c:if test="${not empty sub}">
                        <div class="os-sum"><span>Tạm tính</span><b><fmt:formatNumber value="${sub}" pattern="#,##0" />₫</b></div>
                    </c:if>
                    <c:if test="${not empty disc and disc > 0}">
                        <div class="os-sum disc"><span>Giảm giá</span><b>-<fmt:formatNumber value="${disc}" pattern="#,##0" />₫</b></div>
                    </c:if>
                    <c:if test="${not empty ship and ship > 0}">
                        <div class="os-sum"><span>Phí vận chuyển</span><b><fmt:formatNumber value="${ship}" pattern="#,##0" />₫</b></div>
                    </c:if>
                    <div class="os-sum total">
                        <span>Tổng thanh toán</span>
                        <b><fmt:formatNumber value="${order.TotalAmount}" pattern="#,##0" />₫</b>
                    </div>
                </div>

                <h2 class="os-h">Giao đến</h2>
                <dl class="os-info">
                    <div><dt>Người nhận</dt><dd><c:out value="${order.ReceiverName}" /></dd></div>
                    <div><dt>Điện thoại</dt><dd class="mono"><c:out value="${order.Phone}" /></dd></div>
                    <div><dt>Địa chỉ</dt><dd><c:out value="${order.Address}" /></dd></div>
                    <c:if test="${not empty note}">
                        <div><dt>Ghi chú</dt><dd><c:out value="${note}" /></dd></div>
                    </c:if>
                    <div>
                        <dt>Trạng thái</dt>
                        <dd>
                            <span class="os-pill">
                                <c:choose>
                                    <c:when test="${st == 'PENDING'}">Chờ xác nhận</c:when>
                                    <c:when test="${st == 'CONFIRMED'}">Đã xác nhận</c:when>
                                    <c:when test="${st == 'SHIPPING' or st == 'SHIPPED'}">Đang giao</c:when>
                                    <c:when test="${st == 'DELIVERED' or st == 'COMPLETED'}">Hoàn tất</c:when>
                                    <c:when test="${st == 'CANCELLED' or st == 'CANCELED'}">Đã hủy</c:when>
                                    <c:otherwise><c:out value="${order.Status}" /></c:otherwise>
                                </c:choose>
                            </span>
                            <span class="os-pill ${pay == 'PAID' ? 'paid' : 'unpaid'}">
                                <c:choose>
                                    <c:when test="${pay == 'PAID'}">Đã thanh toán</c:when>
                                    <c:when test="${pay == 'UNPAID'}">Chưa thanh toán</c:when>
                                    <c:otherwise><c:out value="${order.PaymentStatus}" /></c:otherwise>
                                </c:choose>
                            </span>
                        </dd>
                    </div>
                </dl>

                <div class="os-barcode" aria-hidden="true"></div>
                <p class="os-code">PS-<c:out value="${order.OrderId}" /> · CẢM ƠN BẠN ĐÃ MUA HÀNG</p>

                <div class="os-actions">
                    <a class="os-btn primary" href="${ctx}/shop">Tiếp tục mua sắm</a>
                    <a class="os-btn" href="${ctx}/orders/${order.OrderId}">Xem đơn hàng</a>
                </div>

            </article>
        </section>
    </main>

</body>
</html>