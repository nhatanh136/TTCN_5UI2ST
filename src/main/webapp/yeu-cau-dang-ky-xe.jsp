<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%
    javax.servlet.http.HttpSession currentSession = request.getSession(false);
    if (currentSession == null || currentSession.getAttribute("vaiTro") == null
            || !("KhachHang".equalsIgnoreCase(String.valueOf(currentSession.getAttribute("vaiTro")))
                 || "customer".equalsIgnoreCase(String.valueOf(currentSession.getAttribute("vaiTro"))))) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }
    String ctx = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8"><meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Đăng ký xe | FastAuto</title>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@400;500;600;700;800&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%=ctx%>/css/fastauto.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
</head>
<body class="fa-gate-page">
    <main class="fa-gate-card">
        <div class="fa-gate-emblem"><i class="fa-solid fa-car-side"></i></div>
        <div class="fa-gate-kicker">FASTAUTO · AUTOMOTIVE CARE</div>
        <h1>Quý khách vui lòng đăng ký xe</h1>
        <p>Để sử dụng các dịch vụ đặt lịch, theo dõi sửa chữa và thanh toán, quý khách vui lòng đăng ký ít nhất một xe vào tài khoản.</p>
        <a class="fa-gate-primary" href="<%=ctx%>/dangkyxe"><i class="fa-solid fa-plus"></i> Đăng ký xe ngay</a>
        <a class="fa-gate-secondary" href="<%=ctx%>/index.jsp">Quay lại trang chủ</a>
    </main>
</body>
</html>
