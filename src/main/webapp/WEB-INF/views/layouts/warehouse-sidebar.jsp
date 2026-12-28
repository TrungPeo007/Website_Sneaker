<%@ page pageEncoding="UTF-8" %>
<%-- Thanh bên trái của trang kho. Mục sáng lên theo biến whMenu. CSS nằm ở warehouse.css --%>
<c:set var="whRole" value="${sessionScope.loginUser.role}" />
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
            <div class="side-role">Quản lý kho</div>
        </div>
    </div>
    <nav class="side-nav">
        <a href="${ctx}/warehouse/dashboard" class="${whMenu == 'dashboard' ? 'active' : ''}">Tổng Quan</a>

        <div class="side-group ${whMenu == 'receipts' or whMenu == 'new' ? 'open' : ''}">
            <a href="#" class="side-group-toggle" role="button"><span>Nhập Kho</span><span class="chev">▾</span></a>
            <div class="side-sub">
                <a href="${ctx}/warehouse/receipts" class="${whMenu == 'receipts' ? 'active' : ''}">Phiếu Nhập</a>
                <c:if test="${whRole == 'WAREHOUSE'}">
                    <a href="${ctx}/warehouse/receipts/new" class="${whMenu == 'new' ? 'active' : ''}">Tạo Phiếu</a>
                </c:if>
            </div>
        </div>

        <div class="side-group ${whMenu == 'supply' ? 'open' : ''}">
            <a href="#" class="side-group-toggle" role="button"><span>Xuất Kho</span><span class="chev">▾</span></a>
            <div class="side-sub">
                <a href="${ctx}/warehouse/supply" class="${whMenu == 'supply' ? 'active' : ''}">Cấp Chi Nhánh</a>
            </div>
        </div>

        <a href="${ctx}/warehouse/stock" class="${whMenu == 'stock' ? 'active' : ''}">Tồn Kho</a>
    </nav>
    <div class="side-foot">
        <a href="${ctx}/logout" id="logoutLink" class="logout-link">
            <span class="lo-icon">
                <svg width="18" height="18" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round">
                    <path d="M9 21H5a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h4" />
                    <polyline points="16 17 21 12 16 7" />
                    <line x1="21" y1="12" x2="9" y2="12" />
                </svg>
            </span>
            <span class="lo-text">Đăng xuất</span>
        </a>
    </div>
</aside>

<%-- Popup xác nhận đăng xuất --%>
<div class="logout-modal" id="logoutModal" aria-hidden="true">
    <div class="logout-box" role="dialog" aria-modal="true" aria-labelledby="logoutTitle">
        <div class="logout-icon">!</div>
        <h3 id="logoutTitle">Đăng xuất?</h3>
        <p>Bạn có chắc chắn muốn đăng xuất khỏi trang kho không?</p>
        <div class="logout-actions">
            <button type="button" class="logout-btn cancel" id="logoutCancel">Ở lại</button>
            <a href="${ctx}/logout" class="logout-btn confirm">Đăng xuất</a>
        </div>
    </div>
</div>

<script>
(function () {
    var modal = document.getElementById('logoutModal');
    function show(on) {
        modal.classList.toggle('show', on);
        modal.setAttribute('aria-hidden', on ? 'false' : 'true');
    }
    document.getElementById('logoutLink').onclick = function (e) { e.preventDefault(); show(true); };
    document.getElementById('logoutCancel').onclick = function () { show(false); };
    modal.onclick = function (e) { if (e.target === modal) show(false); };
    document.addEventListener('keydown', function (e) { if (e.key === 'Escape') show(false); });

    document.querySelectorAll('.side-group-toggle').forEach(function (toggle) {
        toggle.onclick = function (e) {
            e.preventDefault();
            toggle.parentNode.classList.toggle('open');
        };
    });
})();
</script>
