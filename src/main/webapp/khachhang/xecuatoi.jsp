
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="com.gara.Model.XeOTo" %>

<%
    String contextPath = request.getContextPath();

    List<XeOTo> danhSachXe =
        (List<XeOTo>) request.getAttribute("danhSachXe");

    String error = (String) request.getAttribute("error");

    String tenDangNhap =
        (String) session.getAttribute("tenDangNhap");
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Xe của tôi | FastAuto</title>

    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <!-- Bootstrap Icons -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.css"
          rel="stylesheet">

    <style>
        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            background: #f3f5f9;
            font-family: Arial, sans-serif;
            color: #172033;
        }

        /* HEADER */
        .topbar {
            background: #101c32;
            padding: 17px 0;
            color: white;
            box-shadow: 0 3px 15px rgba(0,0,0,0.08);
        }

        .brand {
            font-size: 23px;
            font-weight: 800;
            color: white;
            text-decoration: none;
        }

        .brand span {
            color: #f28c28;
        }

        .user-info {
            color: #e5eaf2;
            font-size: 14px;
        }

        /* MAIN */
        .main-content {
            padding: 45px 0 60px;
            min-height: 75vh;
        }

        .page-title {
            color: #101c32;
            font-weight: 800;
            font-size: 30px;
        }

        .page-subtitle {
            color: #7a8496;
            margin-top: 7px;
        }

        /* SUMMARY */
        .summary-card {
            background: white;
            border-radius: 14px;
            padding: 22px;
            border: 1px solid #e8ebf1;
            margin-bottom: 30px;
        }

        .summary-icon {
            width: 50px;
            height: 50px;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #fff0df;
            color: #f28c28;
            border-radius: 12px;
            font-size: 25px;
        }

        .summary-number {
            font-size: 25px;
            font-weight: 800;
            color: #101c32;
        }

        .summary-label {
            color: #7a8496;
            font-size: 13px;
        }

        /* VEHICLE CARD */
        .vehicle-card {
            background: white;
            border: 1px solid #e8ebf1;
            border-radius: 16px;
            padding: 25px;
            height: 100%;
            transition: all 0.25s ease;
        }

        .vehicle-card:hover {
            transform: translateY(-5px);
            box-shadow: 0 12px 30px rgba(16,28,50,0.09);
        }

        .car-icon {
            width: 60px;
            height: 60px;
            border-radius: 15px;
            background: #fff0df;
            color: #f28c28;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 30px;
        }

        .vehicle-name {
            font-size: 20px;
            font-weight: 800;
            color: #101c32;
            margin-top: 20px;
            min-height: 28px;
        }

        .license-plate {
            display: inline-block;
            background: #f4f6fa;
            border: 1px solid #dce2eb;
            padding: 8px 14px;
            border-radius: 7px;
            font-weight: 800;
            letter-spacing: 1px;
            color: #101c32;
            margin: 12px 0;
        }

        .vehicle-info {
            color: #687386;
            font-size: 14px;
            margin-top: 12px;
        }

        .vehicle-info i {
            color: #f28c28;
            margin-right: 8px;
        }

        .status-badge {
            background: #e5f7ec;
            color: #16834a;
            padding: 6px 10px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 700;
        }

        /* BUTTON */
        .btn-orange {
            background: #f28c28;
            border: none;
            color: white;
            font-weight: 700;
            padding: 11px 18px;
            border-radius: 9px;
            transition: 0.2s;
        }

        .btn-orange:hover {
            background: #df7615;
            color: white;
            transform: translateY(-1px);
        }

        .btn-back {
            border: 1px solid #cbd2dd;
            color: #101c32;
            padding: 10px 17px;
            border-radius: 9px;
            text-decoration: none;
            font-weight: 600;
        }

        .btn-back:hover {
            background: #101c32;
            color: white;
        }

        /* EMPTY */
        .empty-box {
            background: white;
            border-radius: 16px;
            padding: 60px 20px;
            text-align: center;
            border: 1px dashed #ccd3df;
        }

        .empty-icon {
            font-size: 65px;
            color: #f28c28;
        }

        .empty-box h4 {
            color: #101c32;
            font-weight: 800;
            margin-top: 18px;
        }

        /* FOOTER */
        footer {
            background: #101c32;
            color: #aab4c5;
            padding: 22px 0;
            text-align: center;
            font-size: 13px;
        }

        @media (max-width: 576px) {
            .main-content {
                padding-top: 30px;
            }

            .page-title {
                font-size: 25px;
            }
        }
    </style>
    <link rel="icon" type="image/svg+xml" href="<%= request.getContextPath() %>/images/fastauto-wheel.svg">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/fastauto.css">
<%@ include file="/WEB-INF/includes/sidebar-head.jspf" %>
</head>

<body>
<%@ include file="/WEB-INF/includes/sidebar.jspf" %>
<div class="fa-page-content">


<!-- HEADER -->
<header class="topbar">
    <div class="container d-flex justify-content-between align-items-center">

        <a href="<%= contextPath %>/index.jsp" class="brand">
            <i class="bi bi-car-front-fill"></i>
            GARA <span>Ô TÔ</span>
        </a>

        <div class="user-info">
            <i class="bi bi-person-circle me-1"></i>
            <%= tenDangNhap != null ? tenDangNhap : "Khách hàng" %>
        </div>

    </div>
</header>


<!-- MAIN CONTENT -->
<main class="main-content">
    <div class="container">

        <!-- TITLE -->
        <div class="d-flex flex-wrap justify-content-between
                    align-items-center gap-3 mb-4">

            <div>
                <h2 class="page-title">
                    <i class="bi bi-car-front-fill text-warning"></i>
                    Xe của tôi
                </h2>

                <p class="page-subtitle mb-0">
                    Quản lý danh sách xe đã đăng ký tại Gara
                </p>
            </div>

            <a href="<%= contextPath %>/dangkyxe"
               class="btn btn-orange">
                <i class="bi bi-plus-circle me-1"></i>
                Đăng ký xe mới
            </a>

        </div>


        <!-- ERROR -->
        <% if (error != null) { %>

            <div class="alert alert-danger">
                <i class="bi bi-exclamation-triangle me-2"></i>
                <%= error %>
            </div>

        <% } else { %>


            <!-- SUMMARY -->
            <div class="summary-card">
                <div class="d-flex align-items-center gap-3">

                    <div class="summary-icon">
                        <i class="bi bi-car-front-fill"></i>
                    </div>

                    <div>
                        <div class="summary-number">
                            <%= danhSachXe != null ? danhSachXe.size() : 0 %>
                        </div>

                        <div class="summary-label">
                            Tổng số xe đã đăng ký
                        </div>
                    </div>

                </div>
            </div>


            <!-- VEHICLE LIST -->
            <% if (danhSachXe == null || danhSachXe.isEmpty()) { %>

                <div class="empty-box">

                    <div class="empty-icon">
                        <i class="bi bi-car-front"></i>
                    </div>

                    <h4>Bạn chưa đăng ký xe nào</h4>

                    <p class="text-secondary mt-2">
                        Hãy đăng ký xe để có thể đặt lịch sửa chữa
                        và bảo dưỡng tại Gara.
                    </p>

                    <a href="<%= contextPath %>/dangkyxe"
                       class="btn btn-orange mt-3">
                        <i class="bi bi-plus-circle me-1"></i>
                        Đăng ký xe ngay
                    </a>

                </div>

            <% } else { %>

                <div class="row g-4">

                    <% for (XeOTo xe : danhSachXe) { %>

                        <div class="col-md-6 col-lg-4">

                            <div class="vehicle-card">

                                <div class="d-flex justify-content-between
                                            align-items-center">

                                    <div class="car-icon">
                                        <i class="bi bi-car-front-fill"></i>
                                    </div>

                                    <span class="status-badge">
                                        <i class="bi bi-check-circle-fill me-1"></i>
                                        Đã đăng ký
                                    </span>

                                </div>


                                <div class="vehicle-name">
                                    <%= xe.getHangXe() != null
                                        ? xe.getHangXe() : "" %>

                                    <%= xe.getDongXe() != null
                                        ? xe.getDongXe() : "" %>
                                </div>


                                <div class="license-plate">
                                    <i class="bi bi-card-text me-1"></i>

                                    <%= xe.getBienSoXe() != null
                                        ? xe.getBienSoXe()
                                        : "Chưa cập nhật" %>
                                </div>


                                <div class="vehicle-info">
                                    <i class="bi bi-calendar-event"></i>
                                    Năm sản xuất:

                                    <strong>
                                        <%= xe.getNamSanXuat() != null
                                            ? xe.getNamSanXuat()
                                            : "Chưa cập nhật" %>
                                    </strong>
                                </div>


                                <div class="vehicle-info">
                                    <i class="bi bi-hash"></i>
                                    Mã xe: #<%= xe.getMaXe() %>
                                </div>


                                <hr class="my-4">


                                <a href="<%= contextPath %>/datlich"
                                   class="btn btn-orange w-100">

                                    <i class="bi bi-calendar-check me-1"></i>
                                    Đặt lịch cho xe

                                </a>

                            </div>

                        </div>

                    <% } %>

                </div>

            <% } %>

        <% } %>


        <!-- BACK BUTTON -->
        <div class="mt-4">
            <a href="<%= contextPath %>/index.jsp" class="btn-back">
                <i class="bi bi-arrow-left me-1"></i>
                Quay về trang chủ
            </a>
        </div>

    </div>
</main>


<!-- FOOTER -->
<footer>
    © 2026 FastAuto - Hệ thống quản lý sửa chữa và bảo dưỡng ô tô
</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>


<a class="gp-home-float" href="<%= request.getContextPath() %>/index.jsp" title="Quay lại trang chủ">
    <span aria-hidden="true">⌂</span><span>Quay lại trang chủ</span>
</a>
<style>
.gp-home-float{position:fixed;right:22px;bottom:20px;z-index:1200;display:inline-flex;align-items:center;gap:9px;
padding:12px 17px;border-radius:12px;background:#101d32;color:#fff;text-decoration:none;
font:600 12px 'Be Vietnam Pro',sans-serif;box-shadow:0 5px 18px rgba(16,29,50,.2);transition:.2s}
.gp-home-float:hover{background:#f58220;color:#fff;transform:translateY(-2px)}
@media(max-width:600px){.gp-home-float{right:12px;bottom:12px;padding:11px 13px}.gp-home-float span{display:none}}
</style>


</div>
</body>
</html>

