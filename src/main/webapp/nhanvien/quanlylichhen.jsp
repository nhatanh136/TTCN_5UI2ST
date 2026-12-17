
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.sql.Date" %>
<%@ page import="java.sql.Time" %>
<%@ page import="javax.servlet.http.HttpSession" %>
<%@ page import="java.text.Normalizer" %>
<%@ page import="java.util.Locale" %>

<%!
    private String escapeHtml(Object value) {
        if (value == null) return "";
        return String.valueOf(value)
                .replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }
%>

<%
    // KIỂM TRA ĐĂNG NHẬP
    HttpSession sessionNguoiDung = request.getSession(false);

    if (sessionNguoiDung == null
            || sessionNguoiDung.getAttribute("maTaiKhoan") == null
            || sessionNguoiDung.getAttribute("vaiTro") == null) {

        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    // CHUẨN HÓA VAI TRÒ
    String vaiTroGoc = String.valueOf(
            sessionNguoiDung.getAttribute("vaiTro")
    );

    String vaiTroChuan = Normalizer.normalize(
            vaiTroGoc,
            Normalizer.Form.NFD
    ).replaceAll("\\p{M}", "")
     .replaceAll("[\\s_-]", "")
     .toLowerCase(Locale.ROOT);

    boolean laNhanVien = vaiTroChuan.equals("nhanvien")
            || vaiTroChuan.equals("employee");

    boolean laAdmin = vaiTroChuan.equals("admin")
            || vaiTroChuan.equals("quantri");

    if (!laNhanVien && !laAdmin) {
        response.sendRedirect(request.getContextPath() + "/index.jsp");
        return;
    }

    String tenVaiTro = laAdmin ? "Quản trị viên" : "Nhân viên";

    String tenDangNhap = sessionNguoiDung.getAttribute("tenDangNhap") != null
            ? String.valueOf(sessionNguoiDung.getAttribute("tenDangNhap"))
            : "Người dùng";

    String ctx = request.getContextPath();

    // LẤY DANH SÁCH LỊCH HẸN
    List<Map<String, Object>> danhSachLichHen =
            (List<Map<String, Object>>) request.getAttribute("danhSachLichHen");

    if (danhSachLichHen == null) {
        danhSachLichHen = new java.util.ArrayList<Map<String, Object>>();
    }

    String thongBao = request.getParameter("thongBao");
    String boLocLichHen = (String) request.getAttribute("boLocLichHen");
    String tieuDeBoLoc = "Danh sách tất cả lịch hẹn";
    if ("cho-xac-nhan".equals(boLocLichHen)) {
        tieuDeBoLoc = "Lịch hẹn đang chờ xác nhận";
    } else if ("hom-nay".equals(boLocLichHen)) {
        tieuDeBoLoc = "Lịch hẹn trong hôm nay";
    }

    // THỐNG KÊ LỊCH HẸN
    int tongLichHen = danhSachLichHen.size();
    int choXacNhan = 0;
    int daXacNhan = 0;
    int daTiepNhan = 0;
    int daHuy = 0;

    for (Map<String, Object> item : danhSachLichHen) {
        String trangThai = String.valueOf(item.get("trangThai"));

        if ("Cho xac nhan".equalsIgnoreCase(trangThai)) {
            choXacNhan++;
        } else if ("Da xac nhan".equalsIgnoreCase(trangThai)) {
            daXacNhan++;
        } else if ("Da tiep nhan".equalsIgnoreCase(trangThai)) {
            daTiepNhan++;
        } else if ("Da huy".equalsIgnoreCase(trangThai)) {
            daHuy++;
        }
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Quản lý lịch hẹn - FastAuto</title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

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
            min-height: 100vh;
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
            border-bottom: 1px solid rgba(255,255,255,.13);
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
            transition: .25s;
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
            box-shadow: 0 5px 15px rgba(245,130,32,.25);
        }

        .menu-divider {
            border-color: rgba(255,255,255,.15);
            margin: 15px 5px;
        }

        .logout-link {
            margin-top: auto;
            color: #ff9b48;
            border: 1px solid rgba(245,130,32,.5);
        }

        .logout-link:hover {
            background: var(--orange);
            color: white;
        }

        /* MAIN CONTENT */
        .main-content {
            margin-left: 245px;
            padding: 25px 30px;
            min-height: 100vh;
        }

        /* HEADER */
        .top-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 15px;
            margin-bottom: 25px;
        }

        .top-header h3 {
            font-size: 22px;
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
            box-shadow: 0 3px 15px rgba(16,29,50,.06);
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

        /* PAGE HEADING */
        .page-heading {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 15px;
            margin-bottom: 22px;
        }

        .page-title {
            font-size: 25px;
            font-weight: 800;
            margin-bottom: 7px;
            color: var(--navy);
        }

        .page-subtitle {
            color: var(--muted);
            font-size: 12px;
            margin: 0;
        }

        .btn-home {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 11px 17px;
            border: 1px solid #dce3ed;
            border-radius: 10px;
            background: white;
            color: var(--navy);
            font-size: 12px;
            font-weight: 600;
            transition: .25s;
        }

        .btn-home:hover {
            background: var(--navy);
            color: white;
        }

        /* STATISTICS */
        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 16px;
            margin-bottom: 23px;
        }

        .stat-card {
            background: white;
            padding: 18px;
            border-radius: 14px;
            display: flex;
            align-items: center;
            gap: 13px;
            box-shadow: 0 5px 18px rgba(16,29,50,.05);
            transition: .25s;
            min-width: 0;
        }

        .stat-card:hover {
            transform: translateY(-4px);
        }

        .stat-icon {
            width: 48px;
            height: 48px;
            flex-shrink: 0;
            display: flex;
            align-items: center;
            justify-content: center;
            border-radius: 13px;
            font-size: 19px;
        }

        .stat-orange {
            background: #fff0e3;
            color: var(--orange);
        }

        .stat-yellow {
            background: #fff6df;
            color: #d99a13;
        }

        .stat-green {
            background: #e3f7ed;
            color: #19945c;
        }

        .stat-blue {
            background: #e6f1ff;
            color: #3478cb;
        }

        .stat-info p {
            color: var(--muted);
            font-size: 11px;
            margin-bottom: 4px;
        }

        .stat-info h3 {
            font-size: 23px;
            font-weight: 800;
            margin: 0;
            color: var(--navy);
        }

        /* ALERT */
        .alert {
            border: none;
            border-radius: 12px;
            font-size: 13px;
            box-shadow: 0 3px 12px rgba(16,29,50,.04);
        }

        /* TABLE CARD */
        .card-lichhen {
            background: white;
            border: none;
            border-radius: 15px;
            box-shadow: 0 5px 20px rgba(16,29,50,.06);
            overflow: hidden;
        }

        .card-lichhen .card-body {
            padding: 24px;
        }

        .section-title {
            font-size: 16px;
            font-weight: 800;
            color: var(--navy);
            margin-bottom: 5px;
        }

        .section-subtitle {
            color: var(--muted);
            font-size: 11px;
        }

        .total-badge {
            background: #fff0e3;
            color: #d9680c;
            padding: 9px 14px;
            border-radius: 20px;
            font-size: 11px;
            font-weight: 700;
        }

        /* TABLE */
        .table-responsive {
            border-radius: 10px;
            border: 1px solid #e8edf4;
        }

        .table {
            margin-bottom: 0;
            border-color: #e8edf4;
            min-width: 1300px;
        }

        .table thead th {
            background: #f1f4f9;
            color: var(--navy);
            white-space: nowrap;
            vertical-align: middle;
            font-size: 11px;
            font-weight: 700;
            padding: 15px 11px;
            border-bottom: 1px solid #e3e9f1;
        }

        .table tbody td {
            vertical-align: middle;
            font-size: 11px;
            padding: 14px 11px;
            color: #45546a;
        }

        .table tbody tr:hover {
            background: #f8fbff;
        }

        .customer-name {
            color: var(--navy);
            font-weight: 700;
        }

        .license-plate {
            display: inline-block;
            background: #f1f4f9;
            color: var(--navy);
            padding: 5px 8px;
            border-radius: 6px;
            font-weight: 700;
            white-space: nowrap;
        }

        /* SERVICE NAME */
        .service-name {
            display: inline-block;
            min-width: 155px;
            max-width: 220px;
            padding: 7px 10px;
            border-radius: 8px;
            background: #fff0e3;
            color: #d9680c;
            font-size: 10px;
            font-weight: 700;
            line-height: 1.6;
            text-align: left;
            white-space: normal;
        }

        .date-text {
            white-space: nowrap;
            font-weight: 600;
        }

        .request-content {
            min-width: 150px;
            max-width: 220px;
            text-align: left;
            line-height: 1.7;
            overflow-wrap: anywhere;
        }

        /* STATUS */
        .status-badge {
            display: inline-block;
            padding: 7px 11px;
            border-radius: 20px;
            font-size: 10px;
            font-weight: 700;
            white-space: nowrap;
        }

        .status-pending {
            background: #fff3d5;
            color: #a87500;
        }

        .status-confirmed {
            background: #def5e8;
            color: #16804c;
        }

        .status-received {
            background: #e2efff;
            color: #2868ae;
        }

        .status-cancelled {
            background: #fde5e5;
            color: #c03939;
        }

        .status-other {
            background: #edf0f4;
            color: #687586;
        }

        /* ACTION */
        .btn-confirm {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 6px;
            min-width: 105px;
            padding: 8px 11px;
            border: none;
            border-radius: 8px;
            background: var(--orange);
            color: white;
            font-size: 10px;
            font-weight: 700;
            transition: .25s;
        }

        .btn-confirm:hover {
            background: var(--orange-dark);
            color: white;
            transform: translateY(-2px);
        }

        .processed-text {
            color: #8a96a6;
            font-size: 10px;
            white-space: nowrap;
        }

        /* EMPTY STATE */
        .empty-state {
            padding: 65px 15px;
            text-align: center;
        }

        .empty-icon {
            width: 75px;
            height: 75px;
            display: flex;
            justify-content: center;
            align-items: center;
            margin: 0 auto 18px;
            border-radius: 50%;
            background: #f1f4f9;
            color: #9aa8b7;
            font-size: 30px;
        }

        .empty-state h5 {
            color: var(--navy);
            font-weight: 700;
            font-size: 16px;
        }

        .empty-state p {
            color: var(--muted);
            font-size: 12px;
        }

        /* FOOTER */
        .footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 10px;
            border-top: 1px solid #e1e7ef;
            margin-top: 25px;
            padding-top: 18px;
            color: #8994a5;
            font-size: 10px;
        }

        .footer strong {
            color: var(--orange);
        }

        /* RESPONSIVE */
        @media (max-width: 1200px) {
            .stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }

            .main-content {
                padding: 22px 20px;
            }
        }

        @media (max-width: 768px) {
            .sidebar {
                position: relative;
                width: 100%;
                height: auto;
                min-height: auto;
            }

            .brand {
                padding-bottom: 15px;
            }

            .main-content {
                margin-left: 0;
                padding: 20px 14px;
            }

            .top-header {
                flex-wrap: wrap;
            }

            .page-title {
                font-size: 21px;
            }

            .stats-grid {
                grid-template-columns: 1fr 1fr;
                gap: 10px;
            }

            .stat-card {
                padding: 13px;
                gap: 9px;
            }

            .stat-icon {
                width: 40px;
                height: 40px;
                font-size: 16px;
            }

            .stat-info h3 {
                font-size: 19px;
            }

            .card-lichhen .card-body {
                padding: 15px;
            }

            .footer {
                flex-direction: column;
                text-align: center;
            }
        }

        @media (max-width: 420px) {
            .stats-grid {
                grid-template-columns: 1fr;
            }

            .user-box {
                width: 100%;
                justify-content: flex-start;
            }
        }
    </style>
    <link rel="icon" type="image/svg+xml" href="<%= request.getContextPath() %>/images/fastauto-wheel.svg">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/fastauto.css">
<%@ include file="/WEB-INF/includes/sidebar-head.jspf" %>
</head>

<body>

<!-- SIDEBAR -->
<%@ include file="/WEB-INF/includes/sidebar.jspf" %>

<!-- MAIN CONTENT -->
<main class="main-content fa-page-content">

    <!-- HEADER -->
    <div class="top-header">

        <div>
            <h3>Quản lý gara</h3>
            <p>
                Theo dõi và xử lý các yêu cầu dịch vụ tại FastAuto.
            </p>
        </div>

        <div class="user-box">

            <div class="user-avatar">
                <i class="fas fa-user"></i>
            </div>

            <div class="user-info">
                <strong><%= escapeHtml(tenDangNhap) %></strong>
                <span>Đang đăng nhập</span>
            </div>

            <span class="role-badge">
                <%= tenVaiTro %>
            </span>

        </div>

    </div>

    <!-- PAGE TITLE -->
    <div class="page-heading">

        <div>
            <h2 class="page-title">
                <i class="fas fa-calendar-check me-2"
                   style="color: var(--orange);"></i>
                Quản lý lịch hẹn
            </h2>

            <p class="page-subtitle">
                Xem thông tin và xác nhận yêu cầu đặt lịch từ khách hàng.
            </p>
        </div>

        <a href="<%= ctx %>/index.jsp" class="btn-home">
            <i class="fas fa-house"></i>
            Về trang chủ
        </a>

    </div>

    <div class="d-flex flex-wrap align-items-center justify-content-between gap-2 mb-3">
        <div class="fw-bold" style="color:var(--navy);">
            <i class="fas fa-filter me-2" style="color:var(--orange);"></i><%= tieuDeBoLoc %>
        </div>
        <% if (boLocLichHen != null) { %>
            <a href="<%= ctx %>/datlich" class="btn-home" style="padding:9px 14px;">
                <i class="fas fa-list"></i> Xem tất cả lịch hẹn
            </a>
        <% } %>
    </div>

    <!-- THÔNG BÁO -->
    <% if ("thanhcong".equals(thongBao)) { %>

        <div class="alert alert-success alert-dismissible fade show">
            <i class="fas fa-circle-check me-2"></i>
            <strong>Thành công!</strong>
            Cập nhật trạng thái lịch hẹn thành công.

            <button type="button"
                    class="btn-close"
                    data-bs-dismiss="alert"></button>
        </div>

    <% } else if ("thatbai".equals(thongBao)) { %>

        <div class="alert alert-danger alert-dismissible fade show">
            <i class="fas fa-circle-exclamation me-2"></i>
            <strong>Thất bại!</strong>
            Không thể cập nhật lịch hẹn. Vui lòng kiểm tra lại.

            <button type="button"
                    class="btn-close"
                    data-bs-dismiss="alert"></button>
        </div>

    <% } %>

    <!-- STATISTICS -->
    <section class="stats-grid">

        <div class="stat-card">
            <div class="stat-icon stat-orange">
                <i class="fas fa-calendar-days"></i>
            </div>

            <div class="stat-info">
                <p>Tổng lịch hẹn</p>
                <h3><%= tongLichHen %></h3>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon stat-yellow">
                <i class="fas fa-clock"></i>
            </div>

            <div class="stat-info">
                <p>Chờ xác nhận</p>
                <h3><%= choXacNhan %></h3>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon stat-green">
                <i class="fas fa-circle-check"></i>
            </div>

            <div class="stat-info">
                <p>Đã xác nhận</p>
                <h3><%= daXacNhan %></h3>
            </div>
        </div>

        <div class="stat-card">
            <div class="stat-icon stat-blue">
                <i class="fas fa-clipboard-check"></i>
            </div>

            <div class="stat-info">
                <p>Đã tiếp nhận</p>
                <h3><%= daTiepNhan %></h3>
            </div>
        </div>

    </section>

    <!-- APPOINTMENT TABLE -->
    <div class="card card-lichhen">

        <div class="card-body">

            <div class="d-flex justify-content-between align-items-center flex-wrap gap-3 mb-4">

                <div>
                    <h5 class="section-title">
                        Danh sách yêu cầu đặt lịch
                    </h5>

                    <span class="section-subtitle">
                        Thông tin lịch hẹn và dịch vụ khách hàng đã đăng ký
                    </span>
                </div>

                <span class="total-badge">
                    <i class="fas fa-list-check me-1"></i>
                    Tổng cộng: <%= tongLichHen %> lịch hẹn
                </span>

            </div>

            <% if (danhSachLichHen.isEmpty()) { %>

                <div class="empty-state">

                    <div class="empty-icon">
                        <i class="far fa-calendar-xmark"></i>
                    </div>

                    <h5>Chưa có lịch hẹn nào</h5>

                    <p class="mb-0">
                        Hiện tại chưa có yêu cầu đặt lịch nào từ khách hàng.
                    </p>

                </div>

            <% } else { %>

                <div class="table-responsive">

                    <table class="table table-hover text-center align-middle">

                        <thead>
                            <tr>
                                <th>Mã lịch</th>
                                <th>Khách hàng</th>
                                <th>Số điện thoại</th>
                                <th>Biển số xe</th>
                                <th>Hãng / Dòng xe</th>
                                <th>Dịch vụ đăng ký</th>
                                <th>Ngày hẹn</th>
                                <th>Giờ hẹn</th>
                                <th>Nội dung yêu cầu</th>
                                <th>Trạng thái</th>
                                <th>Thao tác</th>
                            </tr>
                        </thead>

                        <tbody>

                        <% for (Map<String, Object> lichHen : danhSachLichHen) {

                            int maLichHen = ((Number) lichHen.get("maLichHen")).intValue();

                            String hoTen = String.valueOf(lichHen.get("hoTen"));
                            String soDienThoai = String.valueOf(lichHen.get("soDienThoai"));
                            String bienSoXe = String.valueOf(lichHen.get("bienSoXe"));
                            String hangXe = String.valueOf(lichHen.get("hangXe"));
                            String dongXe = String.valueOf(lichHen.get("dongXe"));
                            String noiDung = String.valueOf(lichHen.get("noiDung"));
                            String trangThai = String.valueOf(lichHen.get("trangThai"));

                            // LẤY TÊN DỊCH VỤ TỪ DAO
                            Object dichVuObj = lichHen.get("tenDichVu");

                            String tenDichVu = (dichVuObj == null
                                    || "null".equals(String.valueOf(dichVuObj))
                                    || String.valueOf(dichVuObj).trim().isEmpty())
                                    ? "Chưa chọn dịch vụ"
                                    : String.valueOf(dichVuObj);

                            Date ngayHen = (Date) lichHen.get("ngayHen");
                            Time gioHen = (Time) lichHen.get("gioHen");

                            String ngayHienThi = ngayHen == null
                                    ? ""
                                    : new SimpleDateFormat("dd/MM/yyyy").format(ngayHen);

                            String gioHienThi = gioHen == null
                                    ? ""
                                    : new SimpleDateFormat("HH:mm").format(gioHen);

                            String tenTrangThai = trangThai;
                            String classTrangThai = "status-other";

                            if ("Cho xac nhan".equalsIgnoreCase(trangThai)) {
                                tenTrangThai = "Chờ xác nhận";
                                classTrangThai = "status-pending";

                            } else if ("Da xac nhan".equalsIgnoreCase(trangThai)) {
                                tenTrangThai = "Đã xác nhận";
                                classTrangThai = "status-confirmed";

                            } else if ("Da tiep nhan".equalsIgnoreCase(trangThai)) {
                                tenTrangThai = "Đã tiếp nhận";
                                classTrangThai = "status-received";

                            } else if ("Da huy".equalsIgnoreCase(trangThai)) {
                                tenTrangThai = "Đã hủy";
                                classTrangThai = "status-cancelled";
                            }
                        %>

                            <tr>

                                <td>
                                    <strong>#<%= maLichHen %></strong>
                                </td>

                                <td>
                                    <span class="customer-name">
                                        <%= escapeHtml(hoTen) %>
                                    </span>
                                </td>

                                <td>
                                    <%= escapeHtml(soDienThoai) %>
                                </td>

                                <td>
                                    <span class="license-plate">
                                        <%= escapeHtml(bienSoXe) %>
                                    </span>
                                </td>

                                <td>
                                    <%= escapeHtml(hangXe) %>
                                    <%= escapeHtml(dongXe) %>
                                </td>

                                <!-- HIỂN THỊ DỊCH VỤ -->
                                <td>
                                    <span class="service-name">
                                        <i class="fas fa-screwdriver-wrench me-1"></i>
                                        <%= escapeHtml(tenDichVu) %>
                                    </span>
                                </td>

                                <td>
                                    <span class="date-text">
                                        <%= ngayHienThi %>
                                    </span>
                                </td>

                                <td>
                                    <span class="date-text">
                                        <%= gioHienThi %>
                                    </span>
                                </td>

                                <td>
                                    <div class="request-content">
                                        <%= escapeHtml(noiDung) %>
                                    </div>
                                </td>

                                <td>
                                    <span class="status-badge <%= classTrangThai %>">
                                        <%= escapeHtml(tenTrangThai) %>
                                    </span>
                                </td>

                                <!-- NHÂN VIÊN CHỈ ĐƯỢC XÁC NHẬN -->
                                <td>
                                    <% if ("Cho xac nhan".equalsIgnoreCase(trangThai)) { %>

                                        <form action="<%= ctx %>/datlich"
                                              method="post"
                                              class="d-inline">

                                            <input type="hidden"
                                                   name="maLichHen"
                                                   value="<%= maLichHen %>">

                                            <input type="hidden"
                                                   name="hanhDong"
                                                   value="xacNhan">

                                            <button type="submit"
                                                    class="btn-confirm"
                                                    onclick="return confirm('Bạn có chắc muốn xác nhận lịch hẹn này?')">

                                                <i class="fas fa-check"></i>
                                                Xác nhận

                                            </button>
                                        </form>

                                    <% } else if ("Da xac nhan".equalsIgnoreCase(trangThai)) { %>

                                        <a href="<%= ctx %>/nhanvien/phieusuachua?maLichHen=<%= maLichHen %>"
                                           class="btn-confirm text-decoration-none">

                                            <i class="fas fa-file-invoice"></i>
                                            Lập phiếu sửa chữa

                                        </a>

                                    <% } else { %>

                                        <span class="processed-text">
                                            <i class="fas fa-check-circle me-1"></i>
                                            Đã xử lý
                                        </span>

                                    <% } %>
                                </td>

                            </tr>

                        <% } %>

                        </tbody>

                    </table>

                </div>

            <% } %>

        </div>

    </div>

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

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>


