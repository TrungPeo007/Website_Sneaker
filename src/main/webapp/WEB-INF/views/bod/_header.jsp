<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ taglib uri="jakarta.tags.core" prefix="c" %>
<%@ taglib uri="jakarta.tags.fmt" prefix="fmt" %>
<c:set var="ctx" value="${pageContext.request.contextPath}" />
<c:set var="path" value="${requestScope['jakarta.servlet.forward.servlet_path']}" />
<c:set var="bodMenu" value="${path.startsWith('/bod/accounts') ? 'accounts' : path.startsWith('/bod/receipts') ? 'receipts' : path.startsWith('/bod/stock') ? 'stock' : 'branches'}" />
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Ban giám đốc - PolySneaker</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="${ctx}/static/assets/css/bod/bod.css">
</head>
<body>

<%@ include file="/WEB-INF/views/layouts/bod-sidebar.jsp" %>

<main class="content">
    <div class="content-in">
        <c:if test="${not empty success}"><div class="alert ok"><c:out value="${success}" /></div></c:if>
        <c:if test="${not empty error}"><div class="alert err"><c:out value="${error}" /></div></c:if>
