
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%
    if (session.getAttribute("maTaiKhoan") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String vaiTro = (String) session.getAttribute("vaiTro");

    if (vaiTro == null || !vaiTro.equalsIgnoreCase("KhachHang")) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }

    String loi = (String) request.getAttribute("error");
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Đăng ký xe - FastAuto</title>

    <!-- Bootstrap 5 -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <!-- Bootstrap Icons -->
    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">

    <style>
        :root {
            --navy: #101d35;
            --navy-light: #1b2d4d;
            --orange: #f28c28;
            --orange-dark: #dc7414;
            --background: #f3f5f9;
            --text: #263247;
            --muted: #788397;
        }

        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            background: var(--background);
            font-family: "Segoe UI", Arial, sans-serif;
            color: var(--text);
        }

        /* NAVBAR */
        .navbar {
            background: var(--navy);
            padding: 15px 0;
            box-shadow: 0 3px 15px rgba(0, 0, 0, 0.12);
        }

        .navbar-brand {
            color: white !important;
            font-size: 21px;
            font-weight: 800;
            letter-spacing: 1px;
        }

        .brand-icon {
            color: var(--orange);
            font-size: 25px;
            margin-right: 9px;
        }

        .btn-logout {
            border: 1px solid rgba(255,255,255,0.5);
            color: white;
            border-radius: 8px;
            padding: 8px 16px;
            transition: 0.25s;
        }

        .btn-logout:hover {
            background: var(--orange);
            border-color: var(--orange);
            color: white;
        }

        /* MAIN */
        .main-container {
            max-width: 1120px;
            margin: 45px auto;
        }

        .page-heading {
            margin-bottom: 25px;
        }

        .small-title {
            color: var(--orange-dark);
            font-weight: 700;
            text-transform: uppercase;
            letter-spacing: 2px;
            font-size: 12px;
        }

        .page-heading h1 {
            color: var(--navy);
            font-size: 30px;
            font-weight: 800;
            margin: 7px 0;
        }

        .page-heading p {
            color: var(--muted);
            margin: 0;
        }

        /* FORM WRAPPER */
        .register-wrapper {
            display: grid;
            grid-template-columns: 0.85fr 1.5fr;
            background: white;
            border-radius: 18px;
            overflow: hidden;
            box-shadow: 0 10px 35px rgba(20, 35, 60, 0.09);
        }

        /* LEFT PANEL */
        .register-sidebar {
            background: linear-gradient(155deg, var(--navy), var(--navy-light));
            color: white;
            padding: 38px 30px;
            position: relative;
            overflow: hidden;
        }

        .register-sidebar::after {
            content: "";
            position: absolute;
            width: 230px;
            height: 230px;
            border: 35px solid rgba(255,255,255,0.035);
            border-radius: 50%;
            right: -100px;
            bottom: -75px;
        }

        .sidebar-icon {
            width: 62px;
            height: 62px;
            background: rgba(242, 140, 40, 0.15);
            color: var(--orange);
            border-radius: 15px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 30px;
            margin-bottom: 25px;
        }

        .register-sidebar h3 {
            font-size: 24px;
            font-weight: 800;
            line-height: 1.4;
            margin-bottom: 13px;
        }

        .register-sidebar > p {
            color: #c5cede;
            font-size: 14px;
            line-height: 1.7;
        }

        .feature-list {
            list-style: none;
            padding: 0;
            margin-top: 35px;
        }

        .feature-list li {
            display: flex;
            align-items: flex-start;
            gap: 12px;
            margin-bottom: 22px;
            color: #e4e9f1;
            font-size: 14px;
        }

        .feature-list i {
            color: var(--orange);
            font-size: 18px;
        }

        .sidebar-note {
            border-top: 1px solid rgba(255,255,255,0.15);
            margin-top: 32px;
            padding-top: 22px;
            color: #d7deea;
            font-size: 13px;
            line-height: 1.7;
        }

        /* RIGHT FORM */
        .register-form-area {
            padding: 38px 40px;
        }

        .form-heading {
            margin-bottom: 27px;
        }

        .form-heading h3 {
            color: var(--navy);
            font-weight: 800;
            font-size: 23px;
            margin-bottom: 7px;
        }

        .form-heading p {
            color: var(--muted);
            font-size: 14px;
            margin: 0;
        }

        .form-label {
            font-weight: 700;
            color: #344158;
            font-size: 14px;
            margin-bottom: 9px;
        }

        .form-control,
        .form-select {
            min-height: 48px;
            border: 1px solid #dce2eb;
            border-radius: 9px;
            padding: 11px 13px;
            font-size: 14px;
        }

        .form-control:focus,
        .form-select:focus {
            border-color: var(--orange);
            box-shadow: 0 0 0 0.2rem rgba(242, 140, 40, 0.13);
        }

        .field-icon {
            color: var(--orange-dark);
            margin-right: 6px;
        }

        .field-hint {
            color: var(--muted);
            font-size: 12px;
            margin-top: 7px;
        }

        /* NOTICE */
        .register-notice {
            background: #fff7ed;
            border: 1px solid #ffe1bf;
            border-left: 4px solid var(--orange);
            border-radius: 9px;
            padding: 14px 16px;
            margin-bottom: 25px;
            color: #80501e;
            font-size: 13px;
            line-height: 1.6;
        }

        /* BUTTON */
        .btn-save {
            width: 100%;
            min-height: 51px;
            border: none;
            border-radius: 9px;
            background: var(--orange);
            color: white;
            font-weight: 800;
            letter-spacing: 0.5px;
            transition: 0.25s;
        }

        .btn-save:hover {
            background: var(--orange-dark);
            color: white;
            transform: translateY(-2px);
            box-shadow: 0 6px 15px rgba(242, 140, 40, 0.25);
        }

        .back-link {
            display: inline-block;
            color: var(--navy-light);
            text-decoration: none;
            font-size: 14px;
            font-weight: 600;
            margin-top: 24px;
        }

        .back-link:hover {
            color: var(--orange-dark);
        }

        .alert {
            border-radius: 9px;
            font-size: 14px;
        }

        /* RESPONSIVE */
        @media (max-width: 768px) {
            .main-container {
                margin: 25px auto;
                padding: 0 14px;
            }

            .register-wrapper {
                grid-template-columns: 1fr;
            }

            .register-sidebar {
                padding: 28px 25px;
            }

            .feature-list {
                margin-top: 22px;
            }

            .register-form-area {
                padding: 28px 22px;
            }

            .page-heading h1 {
                font-size: 24px;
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


<!-- NAVBAR -->
<nav class="navbar navbar-expand-lg">
    <div class="container">

        <a class="navbar-brand"
           href="<%= request.getContextPath() %>/index.jsp">
            <i class="bi bi-car-front-fill brand-icon"></i>
            FASTAUTO
        </a>

        <a href="<%= request.getContextPath() %>/logout"
           class="btn btn-logout btn-sm">
            <i class="bi bi-box-arrow-right me-1"></i>
            Đăng xuất
        </a>

    </div>
</nav>

<!-- MAIN -->
<div class="container main-container">

    <div class="page-heading">
        <div class="small-title">Quản lý phương tiện cá nhân</div>
        <h1>Đăng ký thông tin xe ô tô</h1>
        <p>Thêm thông tin xe để sử dụng dịch vụ sửa chữa và bảo dưỡng tại gara.</p>
    </div>

    <div class="register-wrapper">

        <!-- LEFT INFORMATION -->
        <div class="register-sidebar">

            <div class="sidebar-icon">
                <i class="bi bi-car-front-fill"></i>
            </div>

            <h3>Quản lý xe của bạn dễ dàng hơn</h3>

            <p>
                Đăng ký thông tin phương tiện để gara có thể
                tiếp nhận và hỗ trợ bạn trong quá trình sử dụng dịch vụ.
            </p>

            <ul class="feature-list">

                <li>
                    <i class="bi bi-check-circle-fill"></i>
                    <span>Lưu thông tin xe vào tài khoản cá nhân</span>
                </li>

                <li>
                    <i class="bi bi-check-circle-fill"></i>
                    <span>Thuận tiện khi đăng ký lịch hẹn</span>
                </li>

                <li>
                    <i class="bi bi-check-circle-fill"></i>
                    <span>Dễ dàng quản lý phương tiện đã đăng ký</span>
                </li>

                <li>
                    <i class="bi bi-check-circle-fill"></i>
                    <span>Hỗ trợ tiếp nhận sửa chữa và bảo dưỡng</span>
                </li>

            </ul>

            <div class="sidebar-note">
                <i class="bi bi-info-circle me-2"></i>
                Vui lòng nhập chính xác biển số xe và thông tin phương tiện.
            </div>

        </div>

        <!-- RIGHT FORM -->
        <div class="register-form-area">

            <div class="form-heading">
                <h3>Thông tin phương tiện</h3>
                <p>Vui lòng điền các thông tin bên dưới.</p>
            </div>

            <% if (loi != null) { %>
                <div class="alert alert-danger">
                    <i class="bi bi-exclamation-triangle-fill me-2"></i>
                    <%= loi %>
                </div>
            <% } %>

            <div class="register-notice">
                <i class="bi bi-shield-check me-1"></i>
                Thông tin xe sẽ được liên kết với tài khoản khách hàng của bạn.
            </div>

            <form action="<%= request.getContextPath() %>/dangkyxe"
                  method="post">

                <!-- BIEN SO -->
                <div class="mb-4">

                    <label class="form-label">
                        <i class="bi bi-card-text field-icon"></i>
                        Biển số xe *
                    </label>

                    <input type="text"
                           name="bienSoXe"
                           class="form-control"
                           placeholder="Ví dụ: 51A-12345"
                           required>

                    <div class="field-hint">
                        Nhập biển số xe theo thông tin đăng ký.
                    </div>

                </div>

                <!-- HANG XE -->
                <div class="mb-4">

                    <label class="form-label">
                        <i class="bi bi-car-front field-icon"></i>
                        Hãng xe *
                    </label>

                    <select name="hangXe" class="form-select" required>

                        <option value="">-- Chọn hãng xe --</option>
                        <option value="Toyota">Toyota</option>
                        <option value="Honda">Honda</option>
                        <option value="Hyundai">Hyundai</option>
                        <option value="Kia">Kia</option>
                        <option value="Mazda">Mazda</option>
                        <option value="Ford">Ford</option>
                        <option value="Mitsubishi">Mitsubishi</option>
                        <option value="Mercedes-Benz">Mercedes-Benz</option>
                        <option value="BMW">BMW</option>
                        <option value="VinFast">VinFast</option>
                        <option value="Khác">Khác</option>

                    </select>

                </div>

                <!-- DONG XE -->
                <div class="mb-4">

                    <label class="form-label">
                        <i class="bi bi-car-front-fill field-icon"></i>
                        Dòng xe
                    </label>

                    <input type="text"
                           name="dongXe"
                           class="form-control"
                           placeholder="Ví dụ: Vios, City, CX-5">

                </div>

                <!-- NAM SAN XUAT -->
                <div class="mb-4">

                    <label class="form-label">
                        <i class="bi bi-calendar-event field-icon"></i>
                        Năm sản xuất
                    </label>

                    <input type="number"
                           name="namSanXuat"
                           class="form-control"
                           min="1900"
                           max="2026"
                           placeholder="Ví dụ: 2022">

                </div>

                <!-- SUBMIT -->
                <button type="submit" class="btn btn-save">
                    <i class="bi bi-save me-2"></i>
                    LƯU THÔNG TIN XE
                </button>

            </form>

            <div class="text-center">

                <a href="<%= request.getContextPath() %>/datlich"
                   class="back-link">
                    <i class="bi bi-arrow-left me-1"></i>
                    Quay lại đặt lịch
                </a>

            </div>

        </div>
    </div>
</div>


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

