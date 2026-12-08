<%@ page pageEncoding="UTF-8" %>
    <%-- Thanh bên trái của trang admin: logo, menu, đăng xuất. Mục sáng lên theo biến adminMenu --%>
        <aside class="side">
            <div class="side-brand">
                <span class="side-logo">PS</span>
                <div>
                    <div class="side-name">PolySneaker</div>
                    <div class="side-role">Quản trị viên</div>
                </div>
            </div>
            <nav class="side-nav">
                <a href="${ctx}/admin" class="${adminMenu == 'dashboard' ? 'active' : ''}">Tổng Quan</a>
                <a href="${ctx}/admin/banners" class="${adminMenu == 'banners' ? 'active' : ''}">Banner</a>
                <a href="${ctx}/admin/products" class="${adminMenu == 'products' ? 'active' : ''}">Sản Phẩm</a>
                <a href="${ctx}/admin/categories" class="${adminMenu == 'categories' ? 'active' : ''}">Danh Mục</a>
                <a href="${ctx}/admin/blogs" class="${adminMenu == 'blogs' ? 'active' : ''}">Bài Viết</a>
                <a href="${ctx}/admin/reviews" class="${adminMenu == 'reviews' ? 'active' : ''}">Đánh Giá</a>
                <a href="${ctx}/admin/orders" class="${adminMenu == 'orders' ? 'active' : ''}">Đơn Hàng</a>
                <a href="${ctx}/admin/customers" class="${adminMenu == 'customers' ? 'active' : ''}">Khách Hàng</a>
                <a href="${ctx}/admin/coupons" class="${adminMenu == 'coupons' ? 'active' : ''}">Coupon</a>
                <a href="${ctx}/admin/vouchers" class="${adminMenu == 'vouchers' ? 'active' : ''}">Voucher</a>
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

            <style>
                /* ===== Nút Đăng xuất ở sidebar ===== */
                .side-foot .logout-link {
                    display: flex;
                    align-items: center;
                    gap: 12px;
                    padding: 6px 14px 6px 6px;
                    border: 2px solid #1E1410;
                    border-radius: 12px;
                    background: #fff;
                    color: #1E1410;
                    font-size: 14px;
                    font-weight: 700;
                    text-decoration: none;
                    box-shadow: 4px 4px 0 #f26b1d;
                    transition: transform .2s cubic-bezier(.22, .8, .3, 1), box-shadow .2s cubic-bezier(.22, .8, .3, 1);
                }

                .side-foot .logout-link .lo-icon {
                    flex: none;
                    width: 34px;
                    height: 34px;
                    display: grid;
                    place-items: center;
                    border-radius: 8px;
                    background: #f26b1d;
                    color: #fff;
                    transition: background .2s, transform .3s cubic-bezier(.22, .8, .3, 1);
                }

                .side-foot .logout-link .lo-icon svg {
                    transition: transform .3s cubic-bezier(.22, .8, .3, 1);
                }

                .side-foot .logout-link .lo-text {
                    flex: 1;
                }

                .side-foot .logout-link .lo-text {
                    color: #1E1410 !important;
                    font-size: 14px;
                    font-weight: 700;
                    opacity: 1;
                    visibility: visible;
                }

                .side-foot .logout-link:hover .lo-text {
                    color: #1E1410 !important;
                }

                /* mũi tên ẩn, trượt ra khi rê chuột */
                .side-foot .logout-link .lo-arrow {
                    opacity: 0;
                    transform: translateX(-8px);
                    transition: opacity .2s, transform .3s cubic-bezier(.22, .8, .3, 1);
                }

                .side-foot .logout-link:hover {
                    transform: translate(-2px, -2px);
                    box-shadow: 6px 6px 0 #f26b1d;
                }

                .side-foot .logout-link:hover .lo-icon {
                    background: #1E1410;
                    transform: rotate(-6deg);
                }

                .side-foot .logout-link:hover .lo-icon svg {
                    transform: translateX(2px);
                }

                .side-foot .logout-link:hover .lo-arrow {
                    opacity: 1;
                    transform: translateX(0);
                }

                .side-foot .logout-link:active {
                    transform: translate(3px, 3px);
                    box-shadow: 1px 1px 0 #f26b1d;
                }

                .side-foot .logout-link:focus-visible {
                    outline: 3px solid rgba(242, 107, 29, .45);
                    outline-offset: 3px;
                }

                /* ===== Popup xác nhận đăng xuất ===== */
                .logout-modal {
                    position: fixed;
                    inset: 0;
                    z-index: 9999;
                    display: none;
                    align-items: center;
                    justify-content: center;
                    background: rgba(30, 20, 16, .5);
                    backdrop-filter: blur(2px);
                }

                .logout-modal.show {
                    display: flex;
                    animation: lgFade .15s ease;
                }

                .logout-box {
                    width: 90%;
                    max-width: 390px;
                    padding: 28px 24px 24px;
                    background: #fff;
                    border: 2px solid #1E1410;
                    border-radius: 16px;
                    text-align: center;
                    box-shadow: 6px 6px 0 #f26b1d;
                    animation: lgPop .28s cubic-bezier(.22, .8, .3, 1.2);
                }

                .logout-icon {
                    width: 54px;
                    height: 54px;
                    margin: 0 auto 14px;
                    border: 2px solid #1E1410;
                    border-radius: 14px;
                    background: #f26b1d;
                    color: #fff;
                    font-size: 28px;
                    font-weight: 800;
                    line-height: 50px;
                    box-shadow: 3px 3px 0 #1E1410;
                    transform: rotate(-4deg);
                }

                .logout-box h3 {
                    margin: 0 0 6px;
                    font-size: 21px;
                    font-weight: 800;
                    letter-spacing: -0.02em;
                    color: #1E1410;
                }

                .logout-box p {
                    margin: 0 0 22px;
                    font-size: 14px;
                    line-height: 1.55;
                    color: #6B5D50;
                }

                .logout-actions {
                    display: flex;
                    gap: 12px;
                }

                .logout-btn {
                    flex: 1;
                    padding: 11px 0;
                    border: 2px solid #1E1410;
                    border-radius: 10px;
                    font-family: inherit;
                    font-size: 14px;
                    font-weight: 700;
                    cursor: pointer;
                    text-decoration: none;
                    text-align: center;
                    transition: transform .2s cubic-bezier(.22, .8, .3, 1), box-shadow .2s cubic-bezier(.22, .8, .3, 1), background .2s;
                }

                /* Ở lại: nền trắng, viền đen */
                .logout-btn.cancel {
                    background: #fff;
                    color: #1E1410;
                }

                .logout-btn.cancel:hover {
                    background: #EBD6BB;
                    transform: translateY(-2px);
                    box-shadow: 0 3px 0 #1E1410;
                }

                /* Đăng xuất: nền cam, đổ bóng đen */
                .logout-btn.confirm {
                    background: #f26b1d;
                    color: #fff;
                    box-shadow: 3px 3px 0 #1E1410;
                }

                .logout-btn.confirm:hover {
                    background: #d95a10;
                    transform: translate(-1px, -1px);
                    box-shadow: 4px 4px 0 #1E1410;
                }

                .logout-btn.cancel:active {
                    transform: translateY(0);
                    box-shadow: none;
                }

                .logout-btn.confirm:active {
                    transform: translate(2px, 2px);
                    box-shadow: 1px 1px 0 #1E1410;
                }

                .logout-btn:focus-visible {
                    outline: 3px solid rgba(242, 107, 29, .45);
                    outline-offset: 2px;
                }

                .logout-btn.confirm.loading {
                    pointer-events: none;
                    opacity: .85;
                }

                .logout-btn.confirm.loading::after {
                    content: "";
                    display: inline-block;
                    width: 12px;
                    height: 12px;
                    margin-left: 8px;
                    vertical-align: -1px;
                    border: 2px solid rgba(255, 255, 255, .5);
                    border-top-color: #fff;
                    border-radius: 50%;
                    animation: lgSpin .6s linear infinite;
                }

                @keyframes lgFade {
                    from {
                        opacity: 0;
                    }

                    to {
                        opacity: 1;
                    }
                }

                @keyframes lgPop {
                    from {
                        transform: scale(.9) translateY(8px);
                        opacity: 0;
                    }

                    to {
                        transform: scale(1) translateY(0);
                        opacity: 1;
                    }
                }

                @keyframes lgSpin {
                    to {
                        transform: rotate(360deg);
                    }
                }

                @media (prefers-reduced-motion: reduce) {

                    .side-foot .logout-link,
                    .side-foot .logout-link *,
                    .logout-modal.show,
                    .logout-box,
                    .logout-btn {
                        animation: none !important;
                        transition: none !important;
                    }
                }
            </style>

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
            </script>