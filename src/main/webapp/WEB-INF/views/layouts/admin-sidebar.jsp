<%@ page pageEncoding="UTF-8" %>
<%-- Thanh bên trái của trang admin: logo, menu, đăng xuất. Mục sáng lên theo biến adminMenu --%>
<aside class="side">

    <div class="side-brand">
        <div class="side-logo">
            <img src="${ctx}/static/assets/images/logo_poly_short_name/logo_poly_short_name.png"
                 alt="PolySneaker Logo">
        </div>

        <div>
            <div class="side-name">
                <span class="sn-poly">Poly</span>
                <span class="sn-sneaker">Sneaker</span>
            </div>
            <div class="side-role">Quản trị viên</div>
        </div>
    </div>

    <nav class="side-nav">
        <a href="${ctx}/admin" class="${adminMenu == 'dashboard' ? 'active' : ''}">Tổng Quan</a>
        <a href="${ctx}/admin/banners" class="${adminMenu == 'banners' ? 'active' : ''}">Banner</a>

        <%-- Nhóm "Cửa Hàng" : gom Sản Phẩm + Danh Mục --%>
        <div class="side-group ${adminMenu == 'products' or adminMenu == 'categories' ? 'open' : ''}" id="navShop">
            <a href="#" class="side-group-toggle" role="button"
               aria-expanded="${adminMenu == 'products' or adminMenu == 'categories'}"
               aria-controls="navShopSub">
                <span>Cửa Hàng</span>
                <svg class="side-group-chev" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <polyline points="6 9 12 15 18 9" />
                </svg>
            </a>
            <div class="side-sub" id="navShopSub">
                <div class="side-sub-inner">
                    <a href="${ctx}/admin/products" class="${adminMenu == 'products' ? 'active' : ''}">Sản Phẩm</a>
                    <a href="${ctx}/admin/categories" class="${adminMenu == 'categories' ? 'active' : ''}">Danh Mục</a>
                </div>
            </div>
        </div>

        <a href="${ctx}/admin/blogs" class="${adminMenu == 'blogs' ? 'active' : ''}">Bài Viết</a>
        <a href="${ctx}/admin/reviews" class="${adminMenu == 'reviews' ? 'active' : ''}">Đánh Giá</a>
        <a href="${ctx}/admin/orders" class="${adminMenu == 'orders' ? 'active' : ''}">Đơn Hàng</a>
        <a href="${ctx}/admin/customers" class="${adminMenu == 'customers' ? 'active' : ''}">Tài Khoản Khách Hàng</a>

        <%-- Nhóm "Khuyến Mãi" : gom Coupon + Voucher --%>
        <div class="side-group ${adminMenu == 'coupons' or adminMenu == 'vouchers' ? 'open' : ''}" id="navPromo">
            <a href="#" class="side-group-toggle" role="button"
               aria-expanded="${adminMenu == 'coupons' or adminMenu == 'vouchers'}"
               aria-controls="navPromoSub">
                <span>Khuyến Mãi</span>
                <svg class="side-group-chev" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true">
                    <polyline points="6 9 12 15 18 9" />
                </svg>
            </a>
            <div class="side-sub" id="navPromoSub">
                <div class="side-sub-inner">
                    <a href="${ctx}/admin/coupons" class="${adminMenu == 'coupons' ? 'active' : ''}">Coupon</a>
                    <a href="${ctx}/admin/vouchers" class="${adminMenu == 'vouchers' ? 'active' : ''}">Voucher</a>
                </div>
            </div>
        </div>

        <a href="${ctx}/admin/lookbooks" class="${adminMenu == 'lookbooks' ? 'active' : ''}">Bộ Sưu Tập</a>
        <a href="${ctx}/admin/pages" class="${adminMenu == 'pages' ? 'active' : ''}">Trang Nội Dung</a>
    </nav>

    <div class="side-foot">
        <a href="${ctx}/logout" id="logoutLink" class="logout-link">
            <span class="lo-icon">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                     stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
                    <polyline points="16 17 21 12 16 7" />
                    <line x1="21" y1="12" x2="9" y2="12" />
                </svg>
            </span>
            <span class="lo-text">Đăng xuất</span>
            <svg class="lo-arrow" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor"
                 stroke-width="2.4" stroke-linecap="round" stroke-linejoin="round">
                <path d="M5 12h14" />
                <path d="M13 6l6 6-6 6" />
            </svg>
        </a>
    </div>
</aside>

<%-- Popup xác nhận đăng xuất --%>
<div class="logout-modal" id="logoutModal" aria-hidden="true">
    <div class="logout-box" role="dialog" aria-modal="true" aria-labelledby="logoutTitle">
        <div class="logout-icon">!</div>
        <h3 id="logoutTitle">Đăng xuất?</h3>
        <p>Bạn có chắc chắn muốn đăng xuất khỏi trang quản trị không?</p>
        <div class="logout-actions">
            <button type="button" class="logout-btn cancel" id="logoutCancel">Ở lại</button>
            <a href="${ctx}/logout" class="logout-btn confirm">Đăng xuất</a>
        </div>
    </div>
</div>


<script>
    (function () {
        var modal = document.getElementById('logoutModal');
        var link = document.getElementById('logoutLink');
        var cancel = document.getElementById('logoutCancel');
        var confirmBtn = modal.querySelector('.logout-btn.confirm');

        function open() { modal.classList.add('show'); modal.setAttribute('aria-hidden', 'false'); }
        function close() { modal.classList.remove('show'); modal.setAttribute('aria-hidden', 'true'); }

        link.addEventListener('click', function (e) { e.preventDefault(); open(); });
        cancel.addEventListener('click', close);
        modal.addEventListener('click', function (e) { if (e.target === modal) close(); });
        document.addEventListener('keydown', function (e) { if (e.key === 'Escape') close(); });

        // Bấm xác nhận: hiện vòng xoay một chút rồi mới đăng xuất
        confirmBtn.addEventListener('click', function (e) {
            e.preventDefault();
            confirmBtn.classList.add('loading');
            confirmBtn.firstChild.textContent = 'Đang đăng xuất';
            setTimeout(function () { window.location.href = confirmBtn.href; }, 700);
        });
    })();

    // Các menu cha (Cửa Hàng, Khuyến Mãi...): bấm để mở / thu gọn
    (function () {
        document.querySelectorAll('.side-group').forEach(function (group) {
            var toggle = group.querySelector('.side-group-toggle');
            if (!toggle) return;

            toggle.addEventListener('click', function (e) {
                e.preventDefault();
                var open = group.classList.toggle('open');
                toggle.setAttribute('aria-expanded', open ? 'true' : 'false');
            });
        });
    })();
</script>
