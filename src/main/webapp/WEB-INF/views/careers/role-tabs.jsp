<%@ page pageEncoding="UTF-8" %>
<%-- Nút chọn vai trò. Trang gọi đặt biến roleTab = customer hoặc candidate --%>
<div class="role-tabs ${roleTab == 'candidate' ? 'is-candidate' : ''}">
    <a href="${ctx}/login" class="${roleTab == 'customer' ? 'on' : ''}">
        <i class="fa-solid fa-user" aria-hidden="true"></i> Khách hàng
    </a>
    <a href="${ctx}/careers" class="${roleTab == 'candidate' ? 'on' : ''}">
        <i class="fa-solid fa-user-tie" aria-hidden="true"></i> Ứng viên
    </a>
</div>
