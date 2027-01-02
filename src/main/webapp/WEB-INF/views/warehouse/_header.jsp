<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.fmt" prefix="fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<%-- Đang ở trang nào thì menu đó sáng lên --%>
<c:set var="path" value="${requestScope['jakarta.servlet.forward.servlet_path']}" />
<c:set var="whMenu" value="${path.endsWith('/dashboard') ? 'dashboard' : path.endsWith('/new') ? 'new' : path.endsWith('/stock') ? 'stock' : path.endsWith('/supply') ? 'supply' : 'receipts'}" />
<!DOCTYPE html>
<html lang="vi" data-area="kho">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Kho PolySneaker</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Nunito+Sans:wght@300;400;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${ctx}/static/assets/css/admin/layouts-default/admin.css">
    <link rel="stylesheet" href="${ctx}/static/assets/css/warehouse/layout-main/warehouse.css?v=3">
    <link rel="stylesheet" href="${ctx}/static/assets/css/warehouse/layout-main/warehouse-extra.css">
    <link rel="stylesheet" href="${ctx}/static/assets/css/warehouse/layout-main/user-chip.css">
    <script defer src="${ctx}/static/assets/js/warehouse/combobox.js"></script>
    <link rel="stylesheet" href="${ctx}/static/assets/css/theme/theme.css">
    <script src="${ctx}/static/assets/js/theme/theme.js"></script>
</head>
<body>

<%@ include file="/WEB-INF/views/layouts/warehouse-sidebar.jsp" %>

<main class="content">
    <div class="content-in">
        <%-- Người đang đăng nhập, góc trên bên phải --%>
        <c:if test="${not empty currentStaff}">
            <div class="user-bar">
                <div class="user-chip">
                    <span class="user-avatar"><c:out value="${currentStaff.initial}" /></span>
                    <span class="user-text">
                        <strong><c:out value="${currentStaff.name}" /></strong>
                        <small><c:out value="${currentStaff.role}" /></small>
                    </span>
                </div>
            </div>
        </c:if>
        <c:if test="${not empty success}"><div class="alert ok"><c:out value="${success}" /></div></c:if>
        <c:if test="${not empty error}"><div class="alert err"><c:out value="${error}" /></div></c:if>
