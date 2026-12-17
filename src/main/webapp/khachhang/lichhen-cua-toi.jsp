
<%@ page contentType="text/html; charset=UTF-8"
         pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="javax.servlet.http.HttpSession" %>

<%
    HttpSession sessionNguoiDung = request.getSession(false);

    if (sessionNguoiDung == null
            || sessionNguoiDung.getAttribute("maTaiKhoan") == null
            || sessionNguoiDung.getAttribute("vaiTro") == null
            || !"KhachHang".equalsIgnoreCase(
                    sessionNguoiDung.getAttribute("vaiTro").toString())) {

        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    List<Map<String, Object>> danhSach =
            (List<Map<String, Object>>) request.getAttribute("danhSachLichHen");

    SimpleDateFormat dinhDangNgay = new SimpleDateFormat("dd/MM/yyyy");
    SimpleDateFormat dinhDangGio = new SimpleDateFormat("HH:mm");

    String tenDangNhap = String.valueOf(
            sessionNguoiDung.getAttribute("tenDangNhap") == null
            ? "Khách hàng"
            : sessionNguoiDung.getAttribute("tenDangNhap")
    );

    int tongLich = danhSach == null ? 0 : danhSach.size();
    int choXacNhan = 0;
    int daXacNhan = 0;
    int daHuy = 0;

    if (danhSach != null) {
        for (Map<String, Object> lh : danhSach) {
            String tt = String.valueOf(lh.get("trangThai"));

            if ("Cho xac nhan".equalsIgnoreCase(tt)) {
                choXacNhan++;
            } else if ("Da xac nhan".equalsIgnoreCase(tt)
                    || "Da tiep nhan".equalsIgnoreCase(tt)) {
                daXacNhan++;
            } else if ("Da huy".equalsIgnoreCase(tt)) {
                daHuy++;
            }
        }
    }

    String contextPath = request.getContextPath();
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Lịch hẹn của tôi - FastAuto</title>

    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
    <link href="https://fonts.googleapis.com/css2?family=Be+Vietnam+Pro:wght@300;400;500;600;700;800&display=swap"
          rel="stylesheet">

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css"
          rel="stylesheet">

    <link rel="stylesheet"
          href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

    <style>
        :root {
            --navy: #101d32;
            --navy-light: #1b2d49;
            --orange: #f58220;
            --orange-light: #fff1e5;
            --background: #f3f6fb;
            --text: #243247;
            --muted: #8793a5;
            --border: #edf0f5;
        }

        * {
            box-sizing: border-box;
        }

        body {
            margin: 0;
            background: var(--background);
            color: var(--text);
            font-family: 'Be Vietnam Pro', sans-serif;
            font-size: 13px;
        }

        .sidebar {
            width: 245px;
            height: 100vh;
            position: fixed;
            top: 0;
            left: 0;
            background: var(--navy);
            color: white;
            padding: 27px 18px;
            display: flex;
            flex-direction: column;
            z-index: 1000;
        }

        .brand {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 0 10px 30px;
            border-bottom: 1px solid rgba(255,255,255,.1);
        }

        .brand-icon {
            width: 43px;
            height: 43px;
            border-radius: 13px;
            background: var(--orange);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 20px;
        }

        .brand-name {
            font-size: 16px;
            font-weight: 800;
            letter-spacing: .4px;
        }

        .brand-sub {
            font-size: 9px;
            color: #aebbd0;
            letter-spacing: 1.5px;
            margin-top: 3px;
        }

        .menu-label {
            color: #8290a6;
            font-size: 10px;
            font-weight: 700;
            letter-spacing: 1.3px;
            padding: 27px 12px 12px;
        }

        .menu-link {
            display: flex;
            align-items: center;
            gap: 13px;
            color: #c2ccda;
            text-decoration: none;
            padding: 13px 14px;
            margin-bottom: 5px;
            border-radius: 10px;
            font-size: 12px;
            font-weight: 500;
            transition: .2s;
        }

        .menu-link i {
            width: 18px;
            text-align: center;
            font-size: 15px;
        }

        .menu-link:hover,
        .menu-link.active {
            color: white;
            background: rgba(245,130,32,.16);
        }

        .menu-link.active {
            border-left: 3px solid var(--orange);
            padding-left: 11px;
        }

        .sidebar-bottom {
            margin-top: auto;
            padding: 16px 10px 0;
            border-top: 1px solid rgba(255,255,255,.1);
        }

        .sidebar-bottom p {
            color: #aebbd0;
            font-size: 10px;
            line-height: 1.7;
            margin: 0;
        }

        .main-content {
            margin-left: 245px;
            min-height: 100vh;
            padding: 28px 35px 45px;
        }

        .topbar {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 30px;
        }

        .breadcrumb-text {
            color: var(--muted);
            font-size: 11px;
        }

        .breadcrumb-text strong {
            color: var(--navy);
        }

        .user-pill {
            display: flex;
            align-items: center;
            gap: 11px;
            background: white;
            border: 1px solid var(--border);
            border-radius: 30px;
            padding: 7px 15px 7px 8px;
            box-shadow: 0 3px 12px rgba(16,29,50,.04);
        }

        .user-avatar {
            width: 35px;
            height: 35px;
            border-radius: 50%;
            background: var(--orange-light);
            color: var(--orange);
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 14px;
        }

        .user-name {
            font-size: 11px;
            font-weight: 700;
            color: var(--navy);
        }

        .user-role {
            font-size: 9px;
            color: var(--muted);
            margin-top: 2px;
        }

        .page-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 15px;
            margin-bottom: 25px;
        }

        .page-title {
            color: var(--navy);
            font-size: 23px;
            font-weight: 800;
            margin: 0 0 7px;
        }

        .page-description {
            color: var(--muted);
            font-size: 11px;
            margin: 0;
        }

        .btn-orange {
            background: var(--orange);
            color: white;
            border: none;
            border-radius: 9px;
            padding: 12px 18px;
            font-size: 11px;
            font-weight: 700;
            text-decoration: none;
            white-space: nowrap;
            transition: .2s;
        }

        .btn-orange:hover {
            background: #df7014;
            color: white;
            transform: translateY(-2px);
        }

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 17px;
            margin-bottom: 25px;
        }

        .stat-card {
            background: white;
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 19px 21px;
            box-shadow: 0 4px 15px rgba(16,29,50,.035);
            display: flex;
            align-items: center;
            justify-content: space-between;
        }

        .stat-label {
            color: var(--muted);
            font-size: 10px;
            font-weight: 600;
            margin-bottom: 8px;
        }

        .stat-number {
            color: var(--navy);
            font-size: 25px;
            font-weight: 800;
            line-height: 1;
        }

        .stat-icon {
            width: 43px;
            height: 43px;
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 17px;
        }

        .icon-orange {
            background: var(--orange-light);
            color: var(--orange);
        }

        .icon-yellow {
            background: #fff7df;
            color: #d99a00;
        }

        .icon-green {
            background: #e8f8ef;
            color: #1b9b5a;
        }

        .content-card {
            background: white;
            border: 1px solid var(--border);
            border-radius: 15px;
            box-shadow: 0 4px 18px rgba(16,29,50,.04);
            overflow: hidden;
        }

        .card-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            padding: 21px 24px;
            border-bottom: 1px solid var(--border);
        }

        .card-title {
            color: var(--navy);
            font-size: 14px;
            font-weight: 800;
            margin: 0;
        }

        .card-subtitle {
            color: var(--muted);
            font-size: 10px;
            margin-top: 5px;
        }

        .table {
            margin: 0;
            min-width: 750px;
        }

        .table thead th {
            background: #f8f9fc;
            color: #778397;
            border-bottom: 1px solid var(--border);
            padding: 15px 18px;
            font-size: 10px;
            font-weight: 700;
            white-space: nowrap;
        }

        .table tbody td {
            color: #526075;
            border-bottom: 1px solid #f0f2f6;
            padding: 17px 18px;
            font-size: 11px;
            vertical-align: middle;
        }

        .table tbody tr:last-child td {
            border-bottom: none;
        }

        .table tbody tr:hover {
            background: #fcfdff;
        }

        .appointment-id {
            color: var(--orange);
            font-weight: 800;
            white-space: nowrap;
        }

        .car-number {
            color: var(--navy);
            font-weight: 800;
            font-size: 11px;
        }

        .car-name {
            color: var(--muted);
            font-size: 9px;
            margin-top: 4px;
        }

        .date-text {
            color: var(--navy);
            font-weight: 600;
            white-space: nowrap;
        }

        .time-text {
            color: #66758b;
            font-weight: 600;
        }

        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            border-radius: 30px;
            padding: 7px 10px;
            font-size: 9px;
            font-weight: 700;
            white-space: nowrap;
        }

        .status-pending {
            color: #a87800;
            background: #fff5d8;
        }

        .status-confirmed {
            color: #16834b;
            background: #e7f7ee;
        }

        .status-received {
            color: #1675a8;
            background: #e7f4fc;
        }

        .status-cancelled {
            color: #c23d48;
            background: #fdebed;
        }

        .status-default {
            color: #667085;
            background: #eef0f4;
        }

        .empty-state {
            padding: 65px 20px;
            text-align: center;
        }

        .empty-icon {
            width: 75px;
            height: 75px;
            border-radius: 22px;
            background: #f1f4f9;
            color: #9ba7b7;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 29px;
            margin: 0 auto 20px;
        }

        .empty-state h5 {
            color: var(--navy);
            font-size: 15px;
            font-weight: 800;
        }

        .empty-state p {
            color: var(--muted);
            font-size: 11px;
            margin: 8px 0 20px;
        }

        .footer-note {
            color: #9aa4b3;
            font-size: 10px;
            text-align: center;
            padding-top: 22px;
        }

        @media (max-width: 900px) {
            .sidebar {
                width: 210px;
            }

            .main-content {
                margin-left: 210px;
                padding: 25px 22px;
            }
        }

        @media (max-width: 650px) {
            .sidebar {
                width: 65px;
                padding: 20px 8px;
            }

            .brand {
                justify-content: center;
                padding: 0 0 22px;
            }

            .brand-text,
            .menu-label,
            .menu-link span,
            .sidebar-bottom {
                display: none;
            }

            .menu-link {
                justify-content: center;
                padding: 14px 5px;
            }

            .menu-link i {
                font-size: 17px;
            }

            .menu-link.active {
                padding-left: 5px;
                border-left: none;
            }

            .main-content {
                margin-left: 65px;
                padding: 20px 13px;
            }

            .page-heading {
                align-items: flex-start;
                flex-direction: column;
            }

            .stats-grid {
                grid-template-columns: 1fr;
                gap: 10px;
            }

            .topbar {
                align-items: flex-start;
            }

            .page-title {
                font-size: 19px;
            }
        }
    </style>
    <link rel="icon" type="image/svg+xml" href="<%= request.getContextPath() %>/images/fastauto-wheel.svg">
    <link rel="stylesheet" href="<%= request.getContextPath() %>/css/fastauto.css">
<%@ include file="/WEB-INF/includes/sidebar-head.jspf" %>
</head>

<body>

<%@ include file="/WEB-INF/includes/sidebar.jspf" %>

<main class="main-content fa-page-content">

    <div class="topbar">
        <div class="breadcrumb-text">
            Khách hàng <i class="fa-solid fa-chevron-right mx-2"
                          style="font-size:8px"></i>
            <strong>Lịch hẹn của tôi</strong>
        </div>

        <div class="user-pill">
            <div class="user-avatar">
                <i class="fa-solid fa-user"></i>
            </div>
            <div>
                <div class="user-name"><%= tenDangNhap %></div>
                <div class="user-role">Khách hàng</div>
            </div>
        </div>
    </div>

    <section class="page-heading">
        <div>
            <h1 class="page-title">Lịch hẹn của tôi</h1>
            <p class="page-description">
                Theo dõi và kiểm tra tình trạng các lịch hẹn tại FastAuto.
            </p>
        </div>

        <a href="<%= contextPath %>/datlich" class="btn-orange">
            <i class="fa-solid fa-plus me-2"></i>Đặt lịch mới
        </a>
    </section>

    <section class="stats-grid">

        <div class="stat-card">
            <div>
                <div class="stat-label">TỔNG LỊCH HẸN</div>
                <div class="stat-number"><%= tongLich %></div>
            </div>
            <div class="stat-icon icon-orange">
                <i class="fa-solid fa-calendar-days"></i>
            </div>
        </div>

        <div class="stat-card">
            <div>
                <div class="stat-label">CHỜ XÁC NHẬN</div>
                <div class="stat-number"><%= choXacNhan %></div>
            </div>
            <div class="stat-icon icon-yellow">
                <i class="fa-regular fa-clock"></i>
            </div>
        </div>

        <div class="stat-card">
            <div>
                <div class="stat-label">ĐÃ XÁC NHẬN / TIẾP NHẬN</div>
                <div class="stat-number"><%= daXacNhan %></div>
            </div>
            <div class="stat-icon icon-green">
                <i class="fa-solid fa-circle-check"></i>
            </div>
        </div>

    </section>

    <section class="content-card">

        <div class="card-heading">
            <div>
                <h2 class="card-title">
                    <i class="fa-solid fa-list-check me-2"
                       style="color:#f58220"></i>
                    Danh sách lịch hẹn
                </h2>
                <div class="card-subtitle">
                    Thông tin các lịch hẹn bạn đã đăng ký tại gara
                </div>
            </div>
        </div>

        <% if (danhSach == null || danhSach.isEmpty()) { %>

            <div class="empty-state">
                <div class="empty-icon">
                    <i class="fa-regular fa-calendar-xmark"></i>
                </div>

                <h5>Bạn chưa có lịch hẹn nào</h5>

                <p>Hãy đặt lịch để gara có thể hỗ trợ chăm sóc xe của bạn.</p>

                <a href="<%= contextPath %>/datlich" class="btn-orange">
                    <i class="fa-solid fa-calendar-plus me-2"></i>
                    Đặt lịch ngay
                </a>
            </div>

        <% } else { %>

            <div class="table-responsive">
                <table class="table align-middle">

                    <thead>
                        <tr>
                            <th>MÃ LỊCH</th>
                            <th>THÔNG TIN XE</th>
                            <th>NGÀY HẸN</th>
                            <th>GIỜ HẸN</th>
                            <th>NỘI DUNG</th>
                            <th>TRẠNG THÁI</th>
                        </tr>
                    </thead>

                    <tbody>

                    <% for (Map<String, Object> lh : danhSach) {

                        String trangThai = String.valueOf(lh.get("trangThai"));

                        String nhanTrangThai = trangThai;
                        String lopTrangThai = "status-default";
                        String bieuTuong = "fa-circle-info";

                        if ("Cho xac nhan".equalsIgnoreCase(trangThai)) {
                            nhanTrangThai = "Chờ xác nhận";
                            lopTrangThai = "status-pending";
                            bieuTuong = "fa-clock";
                        } else if ("Da xac nhan".equalsIgnoreCase(trangThai)) {
                            nhanTrangThai = "Đã xác nhận";
                            lopTrangThai = "status-confirmed";
                            bieuTuong = "fa-circle-check";
                        } else if ("Da tiep nhan".equalsIgnoreCase(trangThai)) {
                            nhanTrangThai = "Đã tiếp nhận";
                            lopTrangThai = "status-received";
                            bieuTuong = "fa-clipboard-check";
                        } else if ("Da huy".equalsIgnoreCase(trangThai)) {
                            nhanTrangThai = "Đã hủy";
                            lopTrangThai = "status-cancelled";
                            bieuTuong = "fa-circle-xmark";
                        }

                        Object ngay = lh.get("ngayHen");
                        Object gio = lh.get("gioHen");
                    %>

                        <tr>
                            <td>
                                <span class="appointment-id">
                                    LH<%= lh.get("maLichHen") %>
                                </span>
                            </td>

                            <td>
                                <div class="car-number">
                                    <%= lh.get("bienSoXe") == null
                                            ? "" : lh.get("bienSoXe") %>
                                </div>
                                <div class="car-name">
                                    <%= lh.get("hangXe") == null
                                            ? "" : lh.get("hangXe") %>
                                    <%= lh.get("dongXe") == null
                                            ? "" : lh.get("dongXe") %>
                                </div>
                            </td>

                            <td>
                                <span class="date-text">
                                    <%= ngay == null ? ""
                                            : dinhDangNgay.format(ngay) %>
                                </span>
                            </td>

                            <td>
                                <span class="time-text">
                                    <%= gio == null ? ""
                                            : dinhDangGio.format(gio) %>
                                </span>
                            </td>

                            <td>
                                <%= lh.get("noiDung") == null
                                        ? "" : lh.get("noiDung") %>
                            </td>

                            <td>
                                <span class="status-badge <%= lopTrangThai %>">
                                    <i class="fa-solid <%= bieuTuong %>"></i>
                                    <%= nhanTrangThai %>
                                </span>
                            </td>
                        </tr>

                    <% } %>

                    </tbody>
                </table>
            </div>

        <% } %>

    </section>

    <div class="footer-note">
        © FastAuto — Hệ thống quản lý sửa chữa và bảo dưỡng ô tô
    </div>

</main>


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

</body>
</html>

