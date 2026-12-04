```jsp
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.text.Normalizer" %>
<%@ page import="java.util.Locale" %>

<%
    // KIỂM TRA ĐĂNG NHẬP
    javax.servlet.http.HttpSession phien = request.getSession(false);

    if (phien == null
            || phien.getAttribute("maTaiKhoan") == null
            || phien.getAttribute("vaiTro") == null) {
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // CHUẨN HÓA VAI TRÒ
    String vaiTroGoc = String.valueOf(phien.getAttribute("vaiTro"));

    String vaiTroChuan = Normalizer.normalize(
            vaiTroGoc,
            Normalizer.Form.NFD
    ).replaceAll("\\p{M}", "")
     .replaceAll("[\\s_-]", "")
     .toLowerCase(Locale.ROOT);

    boolean laAdmin = vaiTroChuan.equals("admin")
            || vaiTroChuan.equals("quantri");

    boolean laNhanVien = vaiTroChuan.equals("nhanvien")
            || vaiTroChuan.equals("employee");

    boolean laKhachHang = vaiTroChuan.equals("khachhang")
            || vaiTroChuan.equals("customer");

    if (!laAdmin && !laNhanVien && !laKhachHang) {
        phien.invalidate();
        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String tenVaiTro = laAdmin ? "Quản trị viên"
            : laNhanVien ? "Nhân viên" : "Khách hàng";

    String tenDangNhap = phien.getAttribute("tenDangNhap") != null
            ? String.valueOf(phien.getAttribute("tenDangNhap"))
            : "Người dùng";

    String ctx = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Garage Premium - Trang chủ</title>

    <!-- BOOTSTRAP -->
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <!-- FONT AWESOME -->
    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <!-- GOOGLE FONT -->
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700;800&display=swap"
          rel="stylesheet">

    <style>
        :root {
            --navy: #101d32;
            --orange: #f58220;
            --orange-dark: #df6d0c;
            --background: #f3f6fb;
            --text: #172b4d;
            --muted: #7b8798;
        }

        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }

        body {
            font-family: 'Be Vietnam Pro', sans-serif;
            background: var(--background);
            color: var(--text);
        }

        a {
            text-decoration: none;
        }

        /* SIDEBAR */
        .sidebar {
            position: fixed;
            top: 0;
            left: 0;
            width: 245px;
            height: 100vh;
            background: var(--navy);
            color: white;
            padding: 22px 15px;
            display: flex;
            flex-direction: column;
            z-index: 1000;
            overflow-y: auto;
        }

        .brand {
            text-align: center;
            padding: 10px 5px 28px;
            border-bottom: 1px solid rgba(255,255,255,0.13);
            margin-bottom: 22px;
        }

        .brand-icon {
            font-size: 38px;
            color: var(--orange);
            margin-bottom: 8px;
        }

        .brand h2 {
            font-size: 21px;
            font-weight: 800;
            letter-spacing: 1px;
            margin-bottom: 4px;
        }

        .brand p {
            font-size: 11px;
            color: #aebbd0;
            letter-spacing: 2px;
            margin: 0;
        }

        .menu-label {
            color: #8292aa;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: 1.5px;
            margin: 18px 10px 9px;
            text-transform: uppercase;
        }

        .menu-link {
            display: flex;
            align-items: center;
            gap: 13px;
            padding: 13px 14px;
            margin-bottom: 5px;
            border-radius: 10px;
            color: #dce5f2;
            font-size: 13px;
            font-weight: 500;
            transition: 0.25s;
        }

        .menu-link i {
            width: 20px;
            font-size: 16px;
            text-align: center;
        }

        .menu-link:hover,
        .menu-link.active {
            color: white;
            background: linear-gradient(90deg, #ff922b, #ed710c);
            box-shadow: 0 5px 15px rgba(245,130,32,0.25);
        }

        .menu-divider {
            border-color: rgba(255,255,255,0.15);
            margin: 15px 5px;
        }

        .logout-link {
            margin-top: auto;
            color: #ff9b48;
            border: 1px solid rgba(245,130,32,0.5);
        }

        .logout-link:hover {
            background: var(--orange);
            color: white;
        }

        /* MAIN CONTENT */
        .main-content {
            margin-left: 245px;
            padding: 25px 30px 20px;
            min-height: 100vh;
        }

        /* HEADER */
        .top-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 15px;
            margin-bottom: 22px;
        }

        .top-header h3 {
            font-size: 21px;
            font-weight: 800;
            margin: 0;
        }

        .top-header p {
            color: var(--muted);
            font-size: 12px;
            line-height: 1.7;
            margin: 6px 0 0;
        }

        .user-box {
            display: flex;
            align-items: center;
            gap: 11px;
            background: white;
            padding: 9px 15px;
            border-radius: 30px;
            box-shadow: 0 3px 15px rgba(16,29,50,0.06);
        }

        .user-avatar {
            width: 36px;
            height: 36px;
            display: flex;
            justify-content: center;
            align-items: center;
            background: #fff0e3;
            color: var(--orange);
            border-radius: 50%;
        }

        .user-info strong {
            display: block;
            font-size: 12px;
        }

        .user-info span {
            color: var(--muted);
            font-size: 10px;
        }

        .role-badge {
            background: #fff0e3;
            color: #d9680c;
            padding: 5px 10px;
            border-radius: 20px;
            font-size: 10px;
            font-weight: 700;
            white-space: nowrap;
        }

        /* PORSCHE BANNER - GIỮ NGUYÊN */
        .porsche-banner {
            position: relative;
            min-height: 350px;
            border-radius: 18px;
            overflow: hidden;
            margin-bottom: 25px;
            display: flex;
            align-items: center;
            padding: 40px;
            background-image:
                linear-gradient(90deg,
                    rgba(7,18,34,0.96) 0%,
                    rgba(7,18,34,0.78) 38%,
                    rgba(7,18,34,0.08) 100%),
                url("https://images.unsplash.com/photo-1503376780353-7e6692767b70?auto=format&fit=crop&w=1800&q=85");
            background-size: cover;
            background-position: center 55%;
            box-shadow: 0 12px 30px rgba(16,29,50,0.16);
        }

        .porsche-content {
            position: relative;
            z-index: 2;
            max-width: 470px;
            color: white;
        }

        .porsche-label {
            color: var(--orange);
            font-size: 13px;
            font-weight: 700;
            letter-spacing: 4px;
            text-transform: uppercase;
        }

        .porsche-content h1 {
            font-size: 42px;
            font-weight: 800;
            margin: 14px 0;
            line-height: 1.2;
        }

        .porsche-content h1 span {
            color: var(--orange);
        }

        .porsche-content p {
            color: #e0e7f0;
            font-size: 14px;
            line-height: 1.8;
            margin-bottom: 25px;
        }

        .btn-porsche {
            display: inline-flex;
            align-items: center;
            gap: 12px;
            padding: 13px 23px;
            border-radius: 30px;
            background: var(--orange);
            color: white;
            font-size: 13px;
            font-weight: 700;
            transition: 0.3s;
        }

        .btn-porsche:hover {
            background: var(--orange-dark);
            color: white;
            transform: translateY(-3px);
        }

        /* STATISTICS */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 18px;
            margin-bottom: 30px;
        }

        .stat-card {
            background: white;
            padding: 21px;
            border-radius: 15px;
            display: flex;
            align-items: center;
            gap: 16px;
            box-shadow: 0 5px 18px rgba(16,29,50,0.05);
            transition: 0.25s;
        }

        .stat-card:hover {
            transform: translateY(-4px);
        }

        .stat-icon {
            width: 57px;
            height: 57px;
            flex-shrink: 0;
            display: flex;
            justify-content: center;
            align-items: center;
            border-radius: 15px;
            color: white;
            font-size: 22px;
        }

        .icon-blue {
            background: linear-gradient(135deg, #4388e8, #1855b7);
        }

        .icon-green {
            background: linear-gradient(135deg, #32bb91, #138363);
        }

        .stat-card p {
            color: var(--muted);
            font-size: 11px;
            margin-bottom: 5px;
        }

        .stat-card h2 {
            font-size: 27px;
            font-weight: 800;
            margin: 0;
        }

        /* SECTION HEADING */
        .section-heading {
            display: flex;
            align-items: center;
            margin-bottom: 17px;
        }

        .section-heading h4 {
            font-size: 17px;
            font-weight: 800;
            margin: 0;
            border-left: 5px solid var(--orange);
            padding-left: 12px;
        }

        /* SERVICE CARDS */
        .service-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 20px;
            margin-bottom: 30px;
        }

        .service-card {
            background: white;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 5px 18px rgba(16,29,50,0.07);
            transition: 0.3s;
        }

        .service-card:hover {
            transform: translateY(-6px);
            box-shadow: 0 12px 28px rgba(16,29,50,0.14);
        }

        .service-image-wrap {
            height: 175px;
            overflow: hidden;
            background: #e5eaf1;
        }

        .service-image {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
            transition: transform 0.4s;
        }

        .service-card:hover .service-image {
            transform: scale(1.06);
        }

        .service-content {
            padding: 18px;
        }

        .service-content h5 {
            font-size: 14px;
            font-weight: 700;
            margin-bottom: 9px;
        }

        .service-content p {
            color: var(--muted);
            font-size: 11px;
            line-height: 1.8;
            margin: 0;
        }

        /* FOOTER */
        .footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 10px;
            border-top: 1px solid #e1e7ef;
            padding-top: 18px;
            color: #8994a5;
            font-size: 11px;
        }

        .footer strong {
            color: var(--orange);
        }

        /* RESPONSIVE */
        @media (max-width: 1100px) {
            .service-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 768px) {
            .sidebar {
                position: relative;
                width: 100%;
                height: auto;
            }

            .brand {
                padding-bottom: 15px;
            }

            .main-content {
                margin-left: 0;
                padding: 20px 15px;
            }

            .top-header {
                flex-wrap: wrap;
            }

            .porsche-banner {
                min-height: 310px;
                padding: 25px;
                background-position: 60% center;
            }

            .porsche-content h1 {
                font-size: 30px;
            }

            .stats-grid,
            .service-grid {
                grid-template-columns: 1fr;
            }

            .footer {
                flex-direction: column;
                text-align: center;
            }
        }
    </style>
</head>

<body>

<!-- SIDEBAR -->
<aside class="sidebar">

    <div class="brand">
        <div class="brand-icon">
            <i class="fas fa-car-side"></i>
        </div>

        <h2>GARAGE Ô TÔ</h2>
        <p>PREMIUM SERVICE</p>
    </div>

    <a href="<%= ctx %>/index.jsp" class="menu-link active">
        <i class="fas fa-house"></i>
        <span>Tổng quan</span>
    </a>

    <% if (laKhachHang) { %>

        <div class="menu-label">Dịch vụ khách hàng</div>

        <a href="<%= ctx %>/datlich" class="menu-link">
            <i class="fas fa-calendar-plus"></i>
            <span>Đặt lịch hẹn</span>
        </a>

        <a href="<%= ctx %>/datlich?chucNang=lichcuatoi" class="menu-link">
            <i class="fas fa-calendar-check"></i>
            <span>Lịch hẹn của tôi</span>
        </a>

        <a href="<%= ctx %>/dangkyxe" class="menu-link">
            <i class="fas fa-car"></i>
            <span>Đăng ký xe</span>
        </a>

        <a href="<%= ctx %>/xecuatoi" class="menu-link">
            <i class="fas fa-car-side"></i>
            <span>Xe của tôi</span>
        </a>

    <% } else { %>

        <div class="menu-label">Quản lý gara</div>

        <a href="<%= ctx %>/datlich" class="menu-link">
            <i class="fas fa-calendar-check"></i>
            <span>Quản lý lịch hẹn</span>
        </a>

        <a href="<%= ctx %>/dangkyxe" class="menu-link">
            <i class="fas fa-car"></i>
            <span>Quản lý xe ô tô</span>
        </a>

        <a href="#" class="menu-link">
            <i class="fas fa-file-invoice"></i>
            <span>Phiếu sửa chữa</span>
        </a>

        <a href="#" class="menu-link">
            <i class="fas fa-screwdriver-wrench"></i>
            <span>Dịch vụ</span>
        </a>

        <a href="#" class="menu-link">
            <i class="fas fa-boxes-stacked"></i>
            <span>Kho phụ tùng</span>
        </a>

        <a href="#" class="menu-link">
            <i class="fas fa-receipt"></i>
            <span>Hóa đơn</span>
        </a>

        <a href="#" class="menu-link">
            <i class="fas fa-chart-column"></i>
            <span>Thống kê</span>
        </a>

        <% if (laAdmin) { %>

            <div class="menu-label">Quản trị hệ thống</div>

            <a href="#" class="menu-link">
                <i class="fas fa-users-gear"></i>
                <span>Quản lý tài khoản</span>
            </a>

        <% } %>

    <% } %>

    <hr class="menu-divider">

    <a href="<%= ctx %>/logout" class="menu-link logout-link">
        <i class="fas fa-right-from-bracket"></i>
        <span>Đăng xuất</span>
    </a>

</aside>


<!-- MAIN CONTENT -->
<main class="main-content">

    <!-- HEADER -->
    <div class="top-header">

        <div>
            <h3>Tổng quan hệ thống</h3>
            <p>
                Chào mừng bạn đến với Garage Premium –
                nơi chăm sóc xế yêu bằng sự tận tâm và chuyên nghiệp!
            </p>
        </div>

        <div class="user-box">

            <div class="user-avatar">
                <i class="fas fa-user"></i>
            </div>

            <div class="user-info">
                <strong><%= tenDangNhap %></strong>
                <span>Đang đăng nhập</span>
            </div>

            <span class="role-badge">
                <%= tenVaiTro %>
            </span>

        </div>

    </div>


    <!-- PORSCHE BANNER -->
    <section class="porsche-banner">

        <div class="porsche-content">

            <div class="porsche-label">
                Garage Premium
            </div>

            <h1>
                CHĂM XE <span>BẰNG ĐAM MÊ</span>
            </h1>

            <p>
                Chăm sóc xế yêu của bạn với dịch vụ sửa chữa,
                bảo dưỡng và kiểm tra ô tô chuyên nghiệp.
            </p>

            <a href="<%= ctx %>/datlich" class="btn-porsche">
                <i class="fas fa-calendar-check"></i>
                Đặt lịch ngay
                <i class="fas fa-arrow-right"></i>
            </a>

        </div>

    </section>


    <!-- THỐNG KÊ: CHỈ ADMIN VÀ NHÂN VIÊN -->
    <% if (laAdmin || laNhanVien) { %>

    <section class="stats-grid">

        <div class="stat-card">

            <div class="stat-icon icon-blue">
                <i class="fas fa-car"></i>
            </div>

            <div>
                <p>Xe đang chờ</p>
                <h2>08</h2>
            </div>

        </div>

        <div class="stat-card">

            <div class="stat-icon icon-green">
                <i class="fas fa-calendar-check"></i>
            </div>

            <div>
                <p>Lịch hẹn hôm nay</p>
                <h2>15</h2>
            </div>

        </div>

    </section>

    <% } %>


    <!-- CÁC DỊCH VỤ CHÍNH -->
    <section>

        <div class="section-heading">
            <h4>CÁC DỊCH VỤ CHÍNH</h4>
        </div>

        <div class="service-grid">

            <!-- DỊCH VỤ 1 -->
            <div class="service-card">
                <div class="service-image-wrap">
                    <img class="service-image"
                         src="https://images.unsplash.com/photo-1486262715619-67b85e0b08d3?auto=format&fit=crop&w=800&q=85"
                         alt="Thay dầu động cơ">
                </div>
                <div class="service-content">
                    <h5>Thay dầu động cơ</h5>
                    <p>Thay dầu và kiểm tra hệ thống bôi trơn, giúp động cơ hoạt động ổn định.</p>
                </div>
            </div>

            <!-- DỊCH VỤ 2 -->
            <div class="service-card">
                <div class="service-image-wrap">
                    <img class="service-image"
                         src="https://images.unsplash.com/photo-1487754180451-c456f719a1fc?auto=format&fit=crop&w=800&q=85"
                         alt="Bảo dưỡng ô tô định kỳ">
                </div>
                <div class="service-content">
                    <h5>Bảo dưỡng ô tô định kỳ</h5>
                    <p>Kiểm tra và bảo dưỡng định kỳ, duy trì hiệu suất vận hành của xe.</p>
                </div>
            </div>

            <!-- DỊCH VỤ 3 -->
            <div class="service-card">
                <div class="service-image-wrap">
                    <img class="service-image"
                         src="https://2708autos.site/assets/mechanic-gallery.png"
                         alt="Sửa chữa động cơ">
                </div>
                <div class="service-content">
                    <h5>Sửa chữa động cơ</h5>
                    <p>Kiểm tra, chẩn đoán và khắc phục các sự cố kỹ thuật trên xe.</p>
                </div>
            </div>

            <!-- DỊCH VỤ 4 -->
            <div class="service-card">
                <div class="service-image-wrap">
                    <img class="service-image"
                         src="https://cdn.prod.website-files.com/6945c98bdbfd0a18f3144ae6/6945d18c14b4cdf07869971e_the-hidden-connection-between-your-brakes-and-tires.png"
                         alt="Sửa chữa hệ thống phanh">
                </div>
                <div class="service-content">
                    <h5>Sửa chữa hệ thống phanh</h5>
                    <p>Kiểm tra má phanh, đĩa phanh và hệ thống phanh để đảm bảo an toàn.</p>
                </div>
            </div>

            <!-- DỊCH VỤ 5 -->
            <div class="service-card">
                <div class="service-image-wrap">
                    <img class="service-image"
                         src="https://images.unsplash.com/photo-1558618666-fcd25c85cd64?auto=format&fit=crop&w=800&q=85"
                         alt="Thay lốp và cân bằng bánh xe">
                </div>
                <div class="service-content">
                    <h5>Thay lốp và cân bằng bánh xe</h5>
                    <p>Kiểm tra áp suất, độ mòn và tình trạng lốp xe.</p>
                </div>
            </div>

            <!-- DỊCH VỤ 6 -->
            <div class="service-card">
                <div class="service-image-wrap">
                    <img class="service-image"
                         src="https://images.unsplash.com/photo-1607860108855-64acf2078ed9?auto=format&fit=crop&w=800&q=85"
                         alt="Nâng cấp và độ xe">
                </div>
                <div class="service-content">
                    <h5>Nâng cấp &amp; độ xe</h5>
                    <p>Nâng cấp ngoại thất, nội thất và trang bị giúp chiếc xe nổi bật hơn.</p>
                </div>
            </div>

        </div>

    </section>


    <!-- FOOTER -->
    <footer class="footer">

        <span>
            © 2026 <strong>Garage Premium</strong>
            - Hệ thống quản lý gara ô tô
        </span>

        <span>
            Professional Service - Premium Quality
        </span>

    </footer>

</main>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>
```