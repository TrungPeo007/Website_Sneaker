<%@ page pageEncoding="UTF-8" %>
<%-- Thanh bên trái của BOD. Mục sáng lên theo biến bodMenu. CSS nằm ở bod.css --%>
<%-- Trang Ứng Viên nhận biết theo đường dẫn --%>
<c:set var="laUngVien" value="${requestScope['jakarta.servlet.forward.servlet_path'] == '/bod/applications'}" />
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
            <div class="side-role">Ban giám đốc</div>
        </div>
    </div>
    <nav class="side-nav">
        <div class="side-title">Quản lý chi nhánh</div>
        <a href="${ctx}/bod/branches" class="${!laUngVien and bodMenu == 'branches' ? 'active' : ''}">Chi Nhánh</a>
        <a href="${ctx}/bod/accounts" class="${!laUngVien and bodMenu == 'accounts' ? 'active' : ''}">Tài Khoản</a>
        <a href="${ctx}/bod/applications" class="${laUngVien ? 'active' : ''}">Ứng Viên</a>

        <div class="side-title sep">Phê duyệt &amp; tài chính</div>
        <a href="${ctx}/bod/receipts" class="${!laUngVien and bodMenu == 'receipts' ? 'active' : ''}">Duyệt Phiếu &amp; Công Nợ</a>
        <a href="${ctx}/bod/stock" class="${!laUngVien and bodMenu == 'stock' ? 'active' : ''}">Tồn Kho</a>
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

<div class="logout-modal" id="logoutModal" aria-hidden="true">
    <div class="logout-box" role="dialog" aria-modal="true" aria-labelledby="logoutTitle">
        <div class="logout-icon">!</div>
        <h3 id="logoutTitle">Đăng xuất?</h3>
        <p>Bạn có chắc chắn muốn đăng xuất không?</p>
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
})();
</script>
