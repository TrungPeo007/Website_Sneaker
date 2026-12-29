<%@ page pageEncoding="UTF-8" %>
<%-- Nút chọn vai trò. Trang gọi đặt biến roleTab = customer hoặc candidate --%>
<style>
    .role-tabs { display: flex; gap: 12px; margin: 0 0 22px; }
    .role-tabs a { flex: 1; padding: 10px 14px; text-align: center; font-weight: 700; text-decoration: none;
                   color: #8a0f24; background: #fff; border: 1px solid #8a0f24; border-radius: 8px; }
    .role-tabs a.on { color: #fff; background: #a10d27; border-color: #a10d27; }
</style>
<div class="role-tabs">
    <a href="${ctx}/login" class="${roleTab == 'customer' ? 'on' : ''}">Khách hàng</a>
    <a href="${ctx}/careers" class="${roleTab == 'candidate' ? 'on' : ''}">Ứng viên</a>
</div>
