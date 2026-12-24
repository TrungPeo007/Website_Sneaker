<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ include file="_header.jsp" %>
<h1>Chi nhánh</h1>
<form class="card" method="post" action="${ctx}/bod/branches">
    <div class="row">
        <input name="name" maxlength="150" placeholder="Tên chi nhánh" required>
        <input name="address" maxlength="300" placeholder="Địa chỉ">
        <input name="phone" maxlength="20" placeholder="Số điện thoại">
        <button class="btn">Thêm chi nhánh</button>
    </div>
</form>
<h3>Danh sách</h3>
<div class="card">
    <table>
        <tr><th>Tên</th><th>Địa chỉ</th><th>Điện thoại</th><th>Quản lý</th><th>Trạng thái</th><th></th></tr>
        <c:forEach var="b" items="${branches}">
            <tr>
                <td><c:out value="${b.BranchName}" /></td>
                <td><c:out value="${b.Address}" /></td>
                <td><c:out value="${b.Phone}" /></td>
                <td><c:out value="${empty b.Manager ? 'Chưa có' : b.Manager}" /></td>
                <td>${b.IsActive ? 'Hoạt động' : 'Đã khóa'}</td>
                <td><form method="post" action="${ctx}/bod/branches/${b.BranchId}/toggle">
                    <button class="btn gray">${b.IsActive ? 'Khóa' : 'Mở'}</button></form></td>
            </tr>
        </c:forEach>
    </table>
</div>
</div></main></body></html>
