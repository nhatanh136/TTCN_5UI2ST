
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Trang quản trị Admin</title>
    <link rel="icon" type="image/svg+xml" href="<%= request.getContextPath() %>/images/fastauto-wheel.svg">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/fastauto.css">
<%@ include file="/WEB-INF/includes/sidebar-head.jspf" %>
</head>
<body>
<%@ include file="/WEB-INF/includes/sidebar.jspf" %>
<div class="fa-page-content">


    <h1>TRANG QUẢN TRỊ ADMIN</h1>

    <p>Chào mừng Admin đến với hệ thống gara!</p>

    <a href="${pageContext.request.contextPath}/logout">Đăng xuất</a>

    <p><a href="${pageContext.request.contextPath}/index.jsp">Quay lại trang chủ</a></p>

    <section style="max-width:760px;margin:28px auto;padding:24px;background:#fff;border-radius:16px;box-shadow:0 5px 20px rgba(16,29,50,.08);">
        <h2 style="color:#14243d;">Báo cáo doanh thu</h2>
        <p>Theo dõi tổng doanh thu, doanh thu theo ngày và lịch sử các giao dịch thanh toán.</p>
        <a href="${pageContext.request.contextPath}/admin/doanhthu" style="display:inline-block;padding:12px 18px;background:#ed7b28;color:#fff;text-decoration:none;border-radius:9px;font-weight:700;">Xem báo cáo doanh thu</a>
    </section>

</div>
</body>
</html>

