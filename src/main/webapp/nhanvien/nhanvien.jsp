<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <title>Trang nhân viên</title>
    <link rel="icon" type="image/svg+xml" href="<%= request.getContextPath() %>/images/fastauto-wheel.svg">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/fastauto.css">
<%@ include file="/WEB-INF/includes/sidebar-head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/includes/sidebar.jspf" %>
<div class="fa-page-content">

    <h1>TRANG NHÂN VIÊN</h1>
    <p>Chào mừng nhân viên đến với hệ thống gara!</p>
    <a href="${pageContext.request.contextPath}/logout">
        Đăng xuất
    </a>
    <p><a href="${pageContext.request.contextPath}/index.jsp">Quay lại trang chủ</a></p>

</div>
</body>
</html>

