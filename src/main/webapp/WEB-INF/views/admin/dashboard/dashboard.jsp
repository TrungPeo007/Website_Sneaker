<%@ page contentType="text/html;charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<fmt:setLocale value="vi_VN" />
<c:set var="ctx" value="${pageContext.request.contextPath}" scope="request" />
<c:set var="pageTitle" value="Tổng Quan" scope="request" />
<c:set var="adminMenu" value="dashboard" scope="request" />
<c:set var="pageCss" value="dashboard/admin-dashboard.css" scope="request" />
<jsp:include page="/WEB-INF/views/layouts/admin-header.jsp" />

<%-- ===== Tiêu đề + chọn kỳ + xuất Excel ===== --%>
<div class="db-head">
    <div>
        <h1 class="page-title">Tổng quan</h1>
        <p class="page-sub">
            Số liệu
            <c:choose>
                <c:when test="${range == 365}">12 tháng gần nhất</c:when>
                <c:otherwise>${range} ngày gần nhất</c:otherwise>
            </c:choose>
            · từ ${sinceText} đến nay
        </p>
    </div>
    <div class="db-tools">
        <nav class="db-seg" aria-label="Chọn kỳ xem">
            <a href="${ctx}/admin?range=7" class="${range == 7 ? 'on' : ''}">7 ngày</a>
            <a href="${ctx}/admin?range=30" class="${range == 30 ? 'on' : ''}">30 ngày</a>
            <a href="${ctx}/admin?range=90" class="${range == 90 ? 'on' : ''}">90 ngày</a>
            <a href="${ctx}/admin?range=365" class="${range == 365 ? 'on' : ''}">12 tháng</a>
        </nav>
        <a class="db-btn" href="${ctx}/admin/dashboard/export?range=${range}">
            <svg width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2"
                stroke-linecap="round" stroke-linejoin="round">
                <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" />
                <polyline points="7 10 12 15 17 10" />
                <line x1="12" y1="15" x2="12" y2="3" />
            </svg>
            Xuất Excel
        </a>
    </div>
</div>

<%-- ===== Thẻ số liệu chính ===== --%>
<div class="db-kpis">
    <div class="card db-kpi">
        <div class="db-ico c1">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
                stroke-linecap="round" stroke-linejoin="round">
                <line x1="12" y1="1" x2="12" y2="23" />
                <path d="M17 5H9.5a3.5 3.5 0 0 0 0 7h5a3.5 3.5 0 0 1 0 7H6" />
            </svg>
        </div>
        <div class="db-kpi-lbl">Doanh thu</div>
        <div class="db-kpi-num"><fmt:formatNumber value="${kpi.Revenue}" pattern="#,##0" /> đ</div>
        <div class="db-kpi-sub">Đơn đã thanh toán trong kỳ</div>
    </div>
    <div class="card db-kpi">
        <div class="db-ico c2">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
                stroke-linecap="round" stroke-linejoin="round">
                <path d="M6 2 3 6v14a2 2 0 0 0 2 2h14a2 2 0 0 0 2-2V6l-3-4z" />
                <line x1="3" y1="6" x2="21" y2="6" />
                <path d="M16 10a4 4 0 0 1-8 0" />
            </svg>
        </div>
        <div class="db-kpi-lbl">Đơn hàng</div>
        <div class="db-kpi-num"><fmt:formatNumber value="${kpi.Orders}" pattern="#,##0" /></div>
        <div class="db-kpi-sub">Không tính đơn đã hủy</div>
    </div>
    <div class="card db-kpi">
        <div class="db-ico c3">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
                stroke-linecap="round" stroke-linejoin="round">
                <path d="M17 21v-2a4 4 0 0 0-4-4H5a4 4 0 0 0-4 4v2" />
                <circle cx="9" cy="7" r="4" />
                <path d="M23 21v-2a4 4 0 0 0-3-3.87" />
                <path d="M16 3.13a4 4 0 0 1 0 7.75" />
            </svg>
        </div>
        <div class="db-kpi-lbl">Khách hàng</div>
        <div class="db-kpi-num"><fmt:formatNumber value="${kpi.TotalCustomers}" pattern="#,##0" /></div>
        <div class="db-kpi-sub"><b class="up">+${kpi.NewCustomers}</b> đăng ký mới trong kỳ</div>
    </div>
    <div class="card db-kpi">
        <div class="db-ico c4">
            <svg width="22" height="22" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
                stroke-linecap="round" stroke-linejoin="round">
                <path d="M21 16V8a2 2 0 0 0-1-1.73l-7-4a2 2 0 0 0-2 0l-7 4A2 2 0 0 0 3 8v8a2 2 0 0 0 1 1.73l7 4a2 2 0 0 0 2 0l7-4A2 2 0 0 0 21 16z" />
                <polyline points="3.27 6.96 12 12.01 20.73 6.96" />
                <line x1="12" y1="22.08" x2="12" y2="12" />
            </svg>
        </div>
        <div class="db-kpi-lbl">Sản phẩm</div>
        <div class="db-kpi-num"><fmt:formatNumber value="${kpi.TotalProducts}" pattern="#,##0" /></div>
        <div class="db-kpi-sub"><b class="up">+${kpi.NewProducts}</b> đăng mới · ${kpi.ActiveProducts} đang bán</div>
    </div>
</div>

<%-- ===== Xu hướng + khách hàng ===== --%>
<div class="db-grid db-g21">
    <section class="card db-card">
        <h3>Sản phẩm đăng mới &amp; khách đăng ký mới</h3>
        <p class="hint">Số lượng theo <c:out value="${range == 365 ? 'tháng' : 'ngày'}" /> trong kỳ đang xem</p>
        <div class="db-trend"><canvas id="c-trend"></canvas></div>
    </section>
    <section class="card db-card">
        <h3>Tài khoản khách hàng</h3>
        <p class="hint">Tỷ lệ hoạt động và bị khóa</p>
        <div class="db-donut"><canvas id="c-customerStatus"></canvas><div class="db-empty">Chưa có dữ liệu</div></div>
        <ul class="db-legend" id="l-customerStatus"></ul>
    </section>
</div>

<%-- ===== Sản phẩm ===== --%>
<h2 class="db-sec">Sản phẩm</h2>
<div class="db-grid db-g3">
    <section class="card db-card">
        <h3>Theo danh mục</h3>
        <p class="hint">Tỷ lệ sản phẩm của từng hãng</p>
        <div class="db-donut"><canvas id="c-category"></canvas><div class="db-empty">Chưa có dữ liệu</div></div>
        <ul class="db-legend" id="l-category"></ul>
    </section>
    <section class="card db-card">
        <h3>Theo đối tượng</h3>
        <p class="hint">Giày người lớn và trẻ em</p>
        <div class="db-donut"><canvas id="c-audience"></canvas><div class="db-empty">Chưa có dữ liệu</div></div>
        <ul class="db-legend" id="l-audience"></ul>
    </section>
    <section class="card db-card">
        <h3>Tình trạng kho</h3>
        <p class="hint">Tính trên sản phẩm đang bán</p>
        <div class="db-donut"><canvas id="c-stock"></canvas><div class="db-empty">Chưa có dữ liệu</div></div>
        <ul class="db-legend" id="l-stock"></ul>
    </section>
</div>

<section class="card db-card db-top-products">
    <h3>Top 5 sản phẩm bán chạy</h3>
    <p class="hint">Tính trên tổng số lượng đã bán của mọi size</p>
    <div class="db-scroll">
        <table class="db-table">
            <thead>
                <tr>
                    <th>#</th>
                    <th>Sản phẩm</th>
                    <th class="r">Giá bán</th>
                    <th class="r">Đã bán</th>
                </tr>
            </thead>
            <tbody>
                <c:forEach var="t" items="${topProducts}" varStatus="st">
                    <tr>
                        <td><span class="db-rank r${st.index < 3 ? st.index + 1 : 0}">${st.index + 1}</span></td>
                        <td><b><c:out value="${t.ProductName}" /></b></td>
                        <td class="r"><fmt:formatNumber value="${t.SalePrice}" pattern="#,##0" /> đ</td>
                        <td class="r"><b><fmt:formatNumber value="${t.Sold}" pattern="#,##0" /></b></td>
                    </tr>
                </c:forEach>
                <c:if test="${empty topProducts}">
                    <tr><td colspan="4" class="db-none">Chưa có sản phẩm nào được bán.</td></tr>
                </c:if>
            </tbody>
        </table>
    </div>
</section>

<%-- ===== Khuyến mãi ===== --%>
<h2 class="db-sec">Khuyến mãi</h2>
<div class="db-banner">
    <div>
        <div class="db-banner-lbl">Tổng tiền đã giảm trong kỳ</div>
        <div class="db-banner-num"><fmt:formatNumber value="${kpi.TotalDiscount}" pattern="#,##0" /> đ</div>
    </div>
    <div class="db-banner-note">Gồm cả coupon và voucher, tính trên các đơn chưa hủy</div>
</div>

<div class="db-grid db-g2">
    <section class="card db-card">
        <div class="db-promo-head">
            <h3>Coupon</h3>
            <div class="db-chips">
                <span class="db-chip"><b>${kpi.CouponActive}</b> đang chạy</span>
                <span class="db-chip"><b>${kpi.CouponUses}</b> lượt dùng trong kỳ</span>
            </div>
        </div>
        <div class="db-promo-body">
            <div>
                <div class="db-donut sm"><canvas id="c-couponStatus"></canvas><div class="db-empty">Chưa có coupon</div></div>
                <ul class="db-legend" id="l-couponStatus"></ul>
            </div>
            <div>
                <h4>Dùng nhiều nhất</h4>
                <ul class="db-top">
                    <c:forEach var="t" items="${topCoupons}" varStatus="st">
                        <li>
                            <span class="db-rank r${st.index < 3 ? st.index + 1 : 0}">${st.index + 1}</span>
                            <div class="db-top-info">
                                <code><c:out value="${t.Code}" /></code>
                                <small><c:out value="${t.Title}" /></small>
                            </div>
                            <div class="db-top-num">${t.Uses} lượt</div>
                        </li>
                    </c:forEach>
                    <c:if test="${empty topCoupons}"><li class="db-none">Chưa có lượt dùng nào trong kỳ.</li></c:if>
                </ul>
            </div>
        </div>
    </section>

    <section class="card db-card">
        <div class="db-promo-head">
            <h3>Voucher</h3>
            <div class="db-chips">
                <span class="db-chip"><b>${kpi.VoucherActive}</b> đang chạy</span>
                <span class="db-chip"><b>${kpi.VoucherUses}</b> lượt dùng trong kỳ</span>
            </div>
        </div>
        <div class="db-promo-body">
            <div>
                <div class="db-donut sm"><canvas id="c-voucherStatus"></canvas><div class="db-empty">Chưa có voucher</div></div>
                <ul class="db-legend" id="l-voucherStatus"></ul>
            </div>
            <div>
                <h4>Dùng nhiều nhất</h4>
                <ul class="db-top">
                    <c:forEach var="t" items="${topVouchers}" varStatus="st">
                        <li>
                            <span class="db-rank r${st.index < 3 ? st.index + 1 : 0}">${st.index + 1}</span>
                            <div class="db-top-info">
                                <code><c:out value="${t.Code}" /></code>
                                <small><c:out value="${t.Title}" /></small>
                            </div>
                            <div class="db-top-num">${t.Uses} lượt</div>
                        </li>
                    </c:forEach>
                    <c:if test="${empty topVouchers}"><li class="db-none">Chưa có lượt dùng nào trong kỳ.</li></c:if>
                </ul>
            </div>
        </div>
    </section>
</div>

<script src="https://cdn.jsdelivr.net/npm/chart.js@4.4.1/dist/chart.umd.js"></script>
<script>
(function () {
    var D = ${chartData};
    var PALETTE = ['#F7941D', '#2563EB', '#16A34A', '#E11D48', '#7C3AED', '#0EA5E9', '#D97706', '#64748B'];
    // Màu cố định theo ý nghĩa của nhãn (trạng thái)
    var MEANING = {
        'Còn hàng': '#16A34A', 'Sắp hết (≤ 10)': '#F59E0B', 'Hết hàng': '#E11D48',
        'Đang hoạt động': '#16A34A', 'Đã khóa': '#E11D48',
        'Đang chạy': '#16A34A', 'Sắp diễn ra': '#2563EB', 'Hết hạn': '#94A3B8',
        'Hết lượt': '#F59E0B', 'Đã tắt': '#64748B', 'Đã dùng': '#7C3AED', 'Đã thu hồi': '#E11D48'
    };
    var nf = new Intl.NumberFormat('vi-VN');

    if (!window.Chart) { return; }   // không tải được Chart.js (mất mạng): các thẻ số liệu vẫn hiện bình thường
    Chart.defaults.font.family = "'Nunito Sans', Arial, sans-serif";
    Chart.defaults.color = '#9A8C7E';

    // Chữ ở giữa biểu đồ tròn
    var centerText = {
        id: 'centerText',
        afterDraw: function (chart) {
            var t = chart.options.plugins.centerText;
            if (!t || !t.value) { return; }
            var a = chart.chartArea, ctx = chart.ctx;
            var x = (a.left + a.right) / 2, y = (a.top + a.bottom) / 2;
            ctx.save();
            ctx.textAlign = 'center';
            ctx.textBaseline = 'middle';
            ctx.fillStyle = '#6E3A12';
            ctx.font = '800 26px "Nunito Sans", Arial, sans-serif';
            ctx.fillText(t.value, x, y - 8);
            ctx.fillStyle = '#9A8C7E';
            ctx.font = '600 12px "Nunito Sans", Arial, sans-serif';
            ctx.fillText(t.label, x, y + 15);
            ctx.restore();
        }
    };

    function colorsFor(labels) {
        return labels.map(function (l, i) { return MEANING[l] || PALETTE[i % PALETTE.length]; });
    }

    function donut(key, unit) {
        var d = D[key];
        var canvas = document.getElementById('c-' + key);
        var legend = document.getElementById('l-' + key);
        var total = d.values.reduce(function (a, b) { return a + b; }, 0);
        if (!total) {
            canvas.parentNode.classList.add('empty');
            return;
        }
        var colors = colorsFor(d.labels);
        new Chart(canvas, {
            type: 'doughnut',
            data: { labels: d.labels, datasets: [{ data: d.values, backgroundColor: colors, borderColor: '#fff', borderWidth: 3, hoverOffset: 6 }] },
            options: {
                cutout: '72%',
                maintainAspectRatio: false,
                plugins: {
                    legend: { display: false },
                    centerText: { value: nf.format(total), label: unit },
                    tooltip: {
                        callbacks: {
                            label: function (c) {
                                return ' ' + c.label + ': ' + nf.format(c.parsed) + ' (' + d.percents[c.dataIndex].toFixed(1) + '%)';
                            }
                        }
                    }
                }
            },
            plugins: [centerText]
        });

        // Chú thích bên dưới: chấm màu, tên, số lượng, phần trăm, thanh tỷ lệ (dùng textContent nên an toàn)
        d.labels.forEach(function (label, i) {
            var li = document.createElement('li');
            var dot = document.createElement('i');
            dot.className = 'dot';
            dot.style.background = colors[i];
            var name = document.createElement('span');
            name.className = 'lbl';
            name.textContent = label;
            var val = document.createElement('b');
            val.textContent = nf.format(d.values[i]);
            var pct = document.createElement('em');
            pct.textContent = d.percents[i].toFixed(1) + '%';
            var bar = document.createElement('div');
            bar.className = 'bar';
            var fill = document.createElement('i');
            fill.style.width = d.percents[i] + '%';
            fill.style.background = colors[i];
            bar.appendChild(fill);
            li.appendChild(dot); li.appendChild(name); li.appendChild(val); li.appendChild(pct); li.appendChild(bar);
            legend.appendChild(li);
        });
    }

    donut('category', 'sản phẩm');
    donut('audience', 'sản phẩm');
    donut('stock', 'sản phẩm');
    donut('customerStatus', 'khách hàng');
    donut('couponStatus', 'coupon');
    donut('voucherStatus', 'voucher');

    // Xu hướng: cột = sản phẩm đăng mới, đường = khách đăng ký mới
    var T = D.trend;
    new Chart(document.getElementById('c-trend'), {
        data: {
            labels: T.labels,
            datasets: [
                { type: 'bar', label: 'Sản phẩm đăng mới', data: T.products, backgroundColor: 'rgba(247,148,29,.85)', borderRadius: 6, maxBarThickness: 26, order: 2 },
                { type: 'line', label: 'Khách đăng ký mới', data: T.customers, borderColor: '#2563EB', backgroundColor: 'rgba(37,99,235,.12)', borderWidth: 3, tension: .35, fill: true, pointRadius: 3, pointBackgroundColor: '#fff', pointBorderWidth: 2, order: 1 }
            ]
        },
        options: {
            maintainAspectRatio: false,
            interaction: { mode: 'index', intersect: false },
            plugins: { legend: { position: 'top', align: 'end', labels: { usePointStyle: true, boxWidth: 8, color: '#6E3A12' } } },
            scales: {
                x: { grid: { display: false }, ticks: { maxTicksLimit: 12, maxRotation: 0 } },
                y: { beginAtZero: true, ticks: { precision: 0 }, grid: { color: '#F6EBD3' }, border: { display: false } }
            }
        }
    });
})();
</script>

<jsp:include page="/WEB-INF/views/layouts/admin-footer.jsp" />
