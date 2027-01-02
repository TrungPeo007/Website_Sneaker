<%@ page pageEncoding="UTF-8" %>
<%-- Nút chọn vai trò. Trang gọi đặt biến roleTab = customer, candidate hoặc staff --%>
<div class="role-tabs" style="--tab: ${roleTab == 'candidate' ? 1 : roleTab == 'staff' ? 2 : 0}">
    <a href="${ctx}/login" class="${roleTab == 'customer' ? 'on' : ''}">
        <i class="fa-solid fa-user" aria-hidden="true"></i> Khách hàng
    </a>
      <a href="${ctx}/login?role=staff" class="${roleTab == 'staff' ? 'on' : ''}">
        <i class="fa-solid fa-user-shield" aria-hidden="true"></i> Quản trị
    </a>
    <a href="${ctx}/careers" class="${roleTab == 'candidate' ? 'on' : ''}">
        <i class="fa-solid fa-user-tie" aria-hidden="true"></i> Ứng viên
    </a>
</div>
