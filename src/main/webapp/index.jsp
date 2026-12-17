
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.text.Normalizer" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.sql.Connection,java.sql.PreparedStatement,java.sql.ResultSet" %>
<%@ page import="com.gara.util.DBConnection" %>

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

    // THỐNG KÊ DASHBOARD TỪ DATABASE
    int soLichChoXacNhan = 0;
    int soLichHenHomNay = 0;

    if (laAdmin || laNhanVien) {
        String sqlCho = "SELECT COUNT(*) FROM lichhen WHERE TrangThai = 'Cho xac nhan'";
        String sqlHomNay = "SELECT COUNT(*) FROM lichhen "
                + "WHERE NgayHen = DATE(CONVERT_TZ(UTC_TIMESTAMP(), '+00:00', '+07:00'))";

        try (Connection conn = DBConnection.getConnection();
             PreparedStatement psCho = conn.prepareStatement(sqlCho);
             ResultSet rsCho = psCho.executeQuery();
             PreparedStatement psHomNay = conn.prepareStatement(sqlHomNay);
             ResultSet rsHomNay = psHomNay.executeQuery()) {

            if (rsCho.next()) {
                soLichChoXacNhan = rsCho.getInt(1);
            }

            if (rsHomNay.next()) {
                soLichHenHomNay = rsHomNay.getInt(1);
            }

        } catch (Exception ex) {
            application.log("Khong the tai so lieu thong ke trang chu FastAuto", ex);
        }
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>FastAuto - Trang chủ</title>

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

        .brand-icon img {
            width: 62px;
            height: 62px;
            object-fit: contain;
            filter: drop-shadow(0 5px 10px rgba(245,130,32,.25));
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

        /* PORSCHE BANNER */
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
            font-weight: 900;
            letter-spacing: 4px;
            text-transform: uppercase;
        }

        .fastauto-slogan {
            color: #f8a45d;
            font-size: 12px;
            font-weight: 800;
            letter-spacing: 2px;
            margin: 8px 0 12px;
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
            box-shadow: 0 10px 24px rgba(245,130,32,.32);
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

        .stat-card-link {
            display: flex;
            align-items: center;
            gap: 16px;
            color: inherit;
            text-decoration: none;
            cursor: pointer;
            position: relative;
        }

        .stat-card-link small {
            display: block;
            color: #8793a5;
            font-size: 10px;
            margin-top: 6px;
        }

        .stat-card-link:hover {
            transform: translateY(-7px) scale(1.015);
            box-shadow: 0 16px 34px rgba(16,29,50,.16);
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
            position: relative;
            isolation: isolate;
            display: flex;
            flex-direction: column;
            height: 100%;
            background: white;
            border-radius: 16px;
            overflow: hidden;
            box-shadow: 0 5px 18px rgba(16,29,50,0.07);
            transition: transform .3s, box-shadow .3s;
        }

        .service-card::after {
            content: "";
            position: absolute;
            inset: 0;
            border: 1px solid rgba(245,130,32,0);
            border-radius: 16px;
            pointer-events: none;
            transition: .3s;
        }

        .service-card:hover {
            transform: translateY(-6px);
            box-shadow: 0 12px 28px rgba(16,29,50,0.14);
        }

        .service-card:hover::after {
            border-color: rgba(245,130,32,.55);
        }

        .service-image-wrap {
            position: relative;
            height: 175px;
            overflow: hidden;
            background: #e5eaf1;
            flex-shrink: 0;
        }

        .service-image {
            width: 100%;
            height: 100%;
            object-fit: cover;
            display: block;
            transition: transform .4s;
        }

        .service-card:hover .service-image {
            transform: scale(1.07);
        }

        .service-image-wrap::after {
            content: "";
            position: absolute;
            inset: 0;
            background: linear-gradient(180deg, transparent 45%, rgba(9,25,44,.25));
            opacity: 0;
            transition: .3s;
        }

        .service-card:hover .service-image-wrap::after {
            opacity: 1;
        }

        .service-content {
            flex: 1;
            display: flex;
            flex-direction: column;
            padding: 18px;
        }

        .service-content h5 {
            font-size: 14px;
            font-weight: 700;
            margin-bottom: 9px;
        }

        .service-content > p {
            color: var(--muted);
            font-size: 11px;
            line-height: 1.8;
            margin: 0 0 12px;
        }

        /* SERVICE PROCESS DETAILS */
        .service-detail {
            max-height: 0;
            opacity: 0;
            overflow: hidden;
            padding: 0 14px;
            background: #f7f9fc;
            border-radius: 12px;
            transition: max-height .45s ease,
                        opacity .3s ease,
                        padding .3s ease;
        }

        .service-detail h6 {
            color: #101d32;
            font-size: 12px;
            font-weight: 800;
            margin: 12px 0 10px;
        }

        .service-detail ol {
            padding-left: 18px;
            margin: 0;
        }

        .service-detail li {
            color: #66758a;
            font-size: 11px;
            line-height: 1.8;
            margin-bottom: 5px;
        }

        .service-meta {
            display: flex;
            flex-wrap: wrap;
            gap: 7px;
            margin-top: 12px;
        }

        .service-meta span {
            display: inline-flex;
            align-items: center;
            gap: 5px;
            padding: 6px 9px;
            border-radius: 20px;
            background: #fff0e3;
            color: #d9680c;
            font-size: 10px;
            font-weight: 700;
        }

        .service-result {
            color: #526176;
            font-size: 11px;
            line-height: 1.7;
            margin-top: 10px;
        }

        .service-result strong {
            color: #172b4d;
        }

        .service-toggle {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 7px;
            width: 100%;
            margin-top: auto;
            padding: 10px 12px;
            border: 1px solid var(--orange);
            border-radius: 9px;
            background: white;
            color: #e87516;
            font-family: inherit;
            font-size: 11px;
            font-weight: 700;
            cursor: pointer;
            transition: .25s;
        }

        .service-toggle:hover {
            background: var(--orange);
            color: white;
        }

        .service-card.is-expanded .service-detail {
            max-height: 500px;
            opacity: 1;
            padding: 1px 14px 14px;
        }

        .service-card.is-expanded .service-toggle {
            background: var(--navy);
            border-color: var(--navy);
            color: white;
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

        /* HOVER TRÊN MÁY TÍNH */
        @media (hover: hover) and (pointer: fine) {
            .service-card:hover .service-detail,
            .service-card:focus-within .service-detail {
                max-height: 500px;
                opacity: 1;
                padding: 1px 14px 14px;
            }

            .service-card:hover .service-toggle,
            .service-card:focus-within .service-toggle {
                background: var(--navy);
                border-color: var(--navy);
                color: white;
            }
        }

        /* HỖ TRỢ NGƯỜI DÙNG GIẢM CHUYỂN ĐỘNG */
        @media (prefers-reduced-motion: reduce) {
            *,
            *::before,
            *::after {
                transition: none !important;
                animation: none !important;
                scroll-behavior: auto !important;
            }
        }
    </style>

    <link rel="icon" type="image/svg+xml" href="<%= ctx %>/images/fastauto-wheel.svg">
    <link rel="stylesheet" href="<%= ctx %>/css/fastauto.css">
<%@ include file="/WEB-INF/includes/sidebar-head.jspf" %>
</head>

<body>

<!-- SIDEBAR -->
<%@ include file="/WEB-INF/includes/sidebar.jspf" %>


<!-- MAIN CONTENT -->
<main class="main-content">

    <!-- HEADER -->
    <div class="top-header">

        <div>
            <h3>Trang chủ</h3>
            <p>
                Chào mừng bạn đến với FastAuto –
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
                FASTAUTO
            </div>

            <h1>
                ÂN CẦN - CHU ĐÁO <span> & TẬN TÂM</span>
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


    <!-- THỐNG KÊ -->
    <% if (laAdmin || laNhanVien) { %>

    <section class="stats-grid">

        <a class="stat-card stat-card-link"
           href="<%= ctx %>/datlich?boLoc=cho-xac-nhan"
           title="Xem danh sách lịch hẹn chờ xác nhận">

            <div class="stat-icon icon-blue">
                <i class="fas fa-car"></i>
            </div>

            <div>
                <p>Xe đang chờ</p>
                <h2><%= soLichChoXacNhan %></h2>
                <small>
                    Lịch hẹn chưa xác nhận · Xem danh sách
                    <i class="fas fa-arrow-right"></i>
                </small>
            </div>

        </a>

        <a class="stat-card stat-card-link"
           href="<%= ctx %>/datlich?boLoc=hom-nay"
           title="Xem lịch hẹn hôm nay">

            <div class="stat-icon icon-green">
                <i class="fas fa-calendar-check"></i>
            </div>

            <div>
                <p>Lịch hẹn hôm nay</p>
                <h2><%= soLichHenHomNay %></h2>
                <small>
                    Lịch hẹn theo ngày hiện tại · Xem danh sách
                    <i class="fas fa-arrow-right"></i>
                </small>
            </div>

        </a>

    </section>

    <% } %>


    <!-- CÁC DỊCH VỤ CHÍNH -->
    <section>

        <div class="section-heading">
            <h4>CÁC DỊCH VỤ CHÍNH</h4>
        </div>

        <div class="service-grid">

            <!-- DỊCH VỤ 1: THAY DẦU ĐỘNG CƠ -->
            <div class="service-card">

                <div class="service-image-wrap">
                    <img class="service-image"
                         src="https://images.unsplash.com/photo-1486262715619-67b85e0b08d3?auto=format&fit=crop&w=800&q=85"
                         alt="Thay dầu động cơ">
                </div>

                <div class="service-content">

                    <h5>Thay dầu động cơ</h5>

                    <p>
                        Thay dầu và kiểm tra hệ thống bôi trơn,
                        giúp động cơ hoạt động ổn định.
                    </p>

                    <div class="service-detail">

                        <h6>
                            <i class="fas fa-list-check"></i>
                            QUY TRÌNH THỰC HIỆN
                        </h6>

                        <ol>
                            <li>Tiếp nhận xe và kiểm tra tình trạng dầu động cơ.</li>
                            <li>Kiểm tra lọc dầu, mức dầu và dấu hiệu rò rỉ.</li>
                            <li>Xả dầu cũ, thay lọc dầu nếu cần và châm dầu mới đúng tiêu chuẩn.</li>
                            <li>Khởi động động cơ, kiểm tra rò rỉ và mức dầu sau thay.</li>
                        </ol>

                        <div class="service-meta">
                            <span><i class="far fa-clock"></i> 30–45 phút</span>
                            <span><i class="fas fa-oil-can"></i> Chăm sóc động cơ</span>
                        </div>

                        <div class="service-result">
                            <strong>Kết quả:</strong>
                            Dầu động cơ được thay mới, hệ thống bôi trơn
                            được kiểm tra và xe sẵn sàng vận hành.
                        </div>

                    </div>

                    <button type="button" class="service-toggle" aria-expanded="false">
                        <i class="fas fa-chevron-down"></i>
                        Xem quy trình
                    </button>

                </div>
            </div>


            <!-- DỊCH VỤ 2: BẢO DƯỠNG ĐỊNH KỲ -->
            <div class="service-card">

                <div class="service-image-wrap">
                    <img class="service-image"
                         src="https://images.unsplash.com/photo-1487754180451-c456f719a1fc?auto=format&fit=crop&w=800&q=85"
                         alt="Bảo dưỡng ô tô định kỳ">
                </div>

                <div class="service-content">

                    <h5>Bảo dưỡng ô tô định kỳ</h5>

                    <p>
                        Kiểm tra và bảo dưỡng định kỳ,
                        duy trì hiệu suất vận hành của xe.
                    </p>

                    <div class="service-detail">

                        <h6>
                            <i class="fas fa-list-check"></i>
                            QUY TRÌNH THỰC HIỆN
                        </h6>

                        <ol>
                            <li>Tiếp nhận xe, ghi nhận số kilomet và lịch sử bảo dưỡng.</li>
                            <li>Kiểm tra động cơ, hệ thống phanh, lốp, đèn và các loại dung dịch.</li>
                            <li>Thực hiện các hạng mục bảo dưỡng phù hợp với tình trạng xe.</li>
                            <li>Kiểm tra tổng thể và bàn giao xe cho khách hàng.</li>
                        </ol>

                        <div class="service-meta">
                            <span><i class="far fa-clock"></i> 1–3 giờ</span>
                            <span><i class="fas fa-car"></i> Chăm sóc toàn diện</span>
                        </div>

                        <div class="service-result">
                            <strong>Kết quả:</strong>
                            Xe được kiểm tra và bảo dưỡng các hạng mục cần thiết,
                            hỗ trợ duy trì khả năng vận hành ổn định.
                        </div>

                    </div>

                    <button type="button" class="service-toggle" aria-expanded="false">
                        <i class="fas fa-chevron-down"></i>
                        Xem quy trình
                    </button>

                </div>
            </div>


            <!-- DỊCH VỤ 3: SỬA CHỮA ĐỘNG CƠ -->
            <div class="service-card">

                <div class="service-image-wrap">
                    <img class="service-image"
                         src="https://2708autos.site/assets/mechanic-gallery.png"
                         alt="Sửa chữa động cơ">
                </div>

                <div class="service-content">

                    <h5>Sửa chữa động cơ</h5>

                    <p>
                        Kiểm tra, chẩn đoán và khắc phục
                        các sự cố kỹ thuật trên xe.
                    </p>

                    <div class="service-detail">

                        <h6>
                            <i class="fas fa-list-check"></i>
                            QUY TRÌNH THỰC HIỆN
                        </h6>

                        <ol>
                            <li>Tiếp nhận xe và ghi nhận các dấu hiệu bất thường từ khách hàng.</li>
                            <li>Kiểm tra, chẩn đoán nguyên nhân gây lỗi động cơ.</li>
                            <li>Thông báo tình trạng, lập phương án và báo giá sửa chữa.</li>
                            <li>Thực hiện sửa chữa sau khi khách hàng đồng ý, sau đó kiểm tra lại.</li>
                        </ol>

                        <div class="service-meta">
                            <span><i class="far fa-clock"></i> Tùy tình trạng xe</span>
                            <span><i class="fas fa-gears"></i> Chẩn đoán kỹ thuật</span>
                        </div>

                        <div class="service-result">
                            <strong>Kết quả:</strong>
                            Các lỗi động cơ được xử lý theo phương án đã thống nhất
                            và xe được kiểm tra trước khi bàn giao.
                        </div>

                    </div>

                    <button type="button" class="service-toggle" aria-expanded="false">
                        <i class="fas fa-chevron-down"></i>
                        Xem quy trình
                    </button>

                </div>
            </div>


            <!-- DỊCH VỤ 4: SỬA CHỮA HỆ THỐNG PHANH -->
            <div class="service-card">

                <div class="service-image-wrap">
                    <img class="service-image"
                         src="https://cdn.prod.website-files.com/6945c98bdbfd0a18f3144ae6/6945d18c14b4cdf07869971e_the-hidden-connection-between-your-brakes-and-tires.png"
                         alt="Sửa chữa hệ thống phanh">
                </div>

                <div class="service-content">

                    <h5>Sửa chữa hệ thống phanh</h5>

                    <p>
                        Kiểm tra má phanh, đĩa phanh và hệ thống phanh
                        để đảm bảo an toàn.
                    </p>

                    <div class="service-detail">

                        <h6>
                            <i class="fas fa-list-check"></i>
                            QUY TRÌNH THỰC HIỆN
                        </h6>

                        <ol>
                            <li>Tiếp nhận xe và kiểm tra biểu hiện bất thường khi phanh.</li>
                            <li>Kiểm tra má phanh, đĩa phanh, dầu phanh và đường dẫn dầu.</li>
                            <li>Đề xuất phương án sửa chữa hoặc thay thế và báo giá.</li>
                            <li>Thực hiện sửa chữa, kiểm tra hoạt động phanh trước khi bàn giao.</li>
                        </ol>

                        <div class="service-meta">
                            <span><i class="far fa-clock"></i> 1–3 giờ</span>
                            <span><i class="fas fa-shield-halved"></i> An toàn vận hành</span>
                        </div>

                        <div class="service-result">
                            <strong>Kết quả:</strong>
                            Hệ thống phanh được kiểm tra và xử lý các vấn đề phát hiện,
                            hỗ trợ đảm bảo an toàn khi vận hành.
                        </div>

                    </div>

                    <button type="button" class="service-toggle" aria-expanded="false">
                        <i class="fas fa-chevron-down"></i>
                        Xem quy trình
                    </button>

                </div>
            </div>


            <!-- DỊCH VỤ 5: THAY LỐP VÀ CÂN BẰNG BÁNH XE -->
            <div class="service-card">

                <div class="service-image-wrap">
                    <img class="service-image"
                         src="https://images.unsplash.com/photo-1558618666-fcd25c85cd64?auto=format&fit=crop&w=800&q=85"
                         alt="Thay lốp và cân bằng bánh xe">
                </div>

                <div class="service-content">

                    <h5>Thay lốp và cân bằng bánh xe</h5>

                    <p>
                        Kiểm tra áp suất, độ mòn và tình trạng lốp xe.
                    </p>

                    <div class="service-detail">

                        <h6>
                            <i class="fas fa-list-check"></i>
                            QUY TRÌNH THỰC HIỆN
                        </h6>

                        <ol>
                            <li>Kiểm tra độ mòn, áp suất và tình trạng lốp hiện tại.</li>
                            <li>Tư vấn lựa chọn loại lốp phù hợp với xe.</li>
                            <li>Tháo lốp cũ, lắp lốp mới và cân bằng bánh xe.</li>
                            <li>Kiểm tra áp suất, siết chặt bánh xe và bàn giao.</li>
                        </ol>

                        <div class="service-meta">
                            <span><i class="far fa-clock"></i> 45–90 phút</span>
                            <span><i class="fas fa-circle"></i> Lốp và bánh xe</span>
                        </div>

                        <div class="service-result">
                            <strong>Kết quả:</strong>
                            Lốp được thay hoặc xử lý theo yêu cầu,
                            bánh xe được cân bằng và kiểm tra trước khi sử dụng.
                        </div>

                    </div>

                    <button type="button" class="service-toggle" aria-expanded="false">
                        <i class="fas fa-chevron-down"></i>
                        Xem quy trình
                    </button>

                </div>
            </div>


            <!-- DỊCH VỤ 6: NÂNG CẤP VÀ ĐỘ XE -->
            <div class="service-card">

                <div class="service-image-wrap">
                    <img class="service-image"
                         src="https://images.unsplash.com/photo-1607860108855-64acf2078ed9?auto=format&fit=crop&w=800&q=85"
                         alt="Nâng cấp và độ xe">
                </div>

                <div class="service-content">

                    <h5>Nâng cấp &amp; độ xe</h5>

                    <p>
                        Nâng cấp ngoại thất, nội thất và trang bị
                        giúp chiếc xe nổi bật hơn.
                    </p>

                    <div class="service-detail">

                        <h6>
                            <i class="fas fa-list-check"></i>
                            QUY TRÌNH THỰC HIỆN
                        </h6>

                        <ol>
                            <li>Trao đổi nhu cầu và phong cách nâng cấp của khách hàng.</li>
                            <li>Kiểm tra xe và đánh giá khả năng tương thích của phụ kiện.</li>
                            <li>Tư vấn phương án, chi phí và thời gian thực hiện.</li>
                            <li>Lắp đặt sau khi khách hàng đồng ý, kiểm tra và bàn giao.</li>
                        </ol>

                        <div class="service-meta">
                            <span><i class="far fa-clock"></i> Tùy hạng mục</span>
                            <span><i class="fas fa-wand-magic-sparkles"></i> Cá nhân hóa xe</span>
                        </div>

                        <div class="service-result">
                            <strong>Kết quả:</strong>
                            Xe được nâng cấp theo phương án đã thống nhất,
                            các hạng mục được kiểm tra trước khi bàn giao.
                        </div>

                    </div>

                    <button type="button" class="service-toggle" aria-expanded="false">
                        <i class="fas fa-chevron-down"></i>
                        Xem quy trình
                    </button>

                </div>
            </div>

        </div>

    </section>


    <!-- FOOTER -->
    <footer class="footer">

        <span>
            © 2026 <strong>FastAuto</strong>
            - Hệ thống quản lý gara ô tô
        </span>

        <span>
            Professional Service - Premium Quality
        </span>

    </footer>

</main>

<!-- BOOTSTRAP -->
<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<!-- JAVASCRIPT: MỞ / ĐÓNG QUY TRÌNH DỊCH VỤ -->
<script>
document.querySelectorAll(".service-card").forEach(function(card) {

    const button = card.querySelector(".service-toggle");

    if (!button) {
        return;
    }

    button.addEventListener("click", function() {

        const isExpanded = card.classList.toggle("is-expanded");

        button.setAttribute("aria-expanded", String(isExpanded));

        button.innerHTML = isExpanded
            ? '<i class="fas fa-chevron-up"></i> Thu gọn'
            : '<i class="fas fa-chevron-down"></i> Xem quy trình';

    });

});
</script>

</body>
</html>

