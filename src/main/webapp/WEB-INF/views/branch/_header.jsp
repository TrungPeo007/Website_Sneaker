<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.fmt" prefix="fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<!DOCTYPE html>
<html lang="vi" data-area="bod">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Chi nhánh - PolySneaker</title>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${ctx}/static/assets/css/bod/bod.css">
    <link rel="stylesheet" href="${ctx}/static/assets/css/theme/theme.css">
    <script src="${ctx}/static/assets/js/theme/theme.js"></script>
</head>
<body>
<aside class="side">
    <div class="side-brand">
        <span class="side-logo">PS</span>
        <div>
            <div class="side-name">PolySneaker</div>
            <div class="side-role"><c:out value="${branchName}" /></div>
        </div>
    </div>
    <nav class="side-nav">
        <a href="${ctx}/branch" class="active">Cấp Hàng &amp; Tồn Kho</a>
    </nav>
    <div class="side-foot">
        <a href="${ctx}/logout" class="logout-link">Đăng xuất</a>
    </div>
</aside>
<main class="content">
    <div class="content-in">
        <c:if test="${not empty success}"><div class="alert ok"><c:out value="${success}" /></div></c:if>
        <c:if test="${not empty error}"><div class="alert err"><c:out value="${error}" /></div></c:if>
