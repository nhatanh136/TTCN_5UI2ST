
<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List" %>
<%@ page import="java.util.Map" %>
<%@ page import="java.util.Date" %>
<%@ page import="java.util.Locale" %>
<%@ page import="java.text.SimpleDateFormat" %>
<%@ page import="java.text.DecimalFormat" %>
<%@ page import="java.text.DecimalFormatSymbols" %>
<%@ page import="javax.servlet.http.HttpSession" %>

<%!
    // Mã hóa nội dung trước khi hiển thị ra HTML.
    public String html(Object value) {
        if (value == null) {
            return "";
        }

        String s = String.valueOf(value);

        return s.replace("&", "&amp;")
                .replace("<", "&lt;")
                .replace(">", "&gt;")
                .replace("\"", "&quot;")
                .replace("'", "&#39;");
    }

    // Định dạng tiền Việt Nam.
    public String tien(Object value) {
        if (value == null) {
            return "0";
        }

        try {
            java.math.BigDecimal number =
                new java.math.BigDecimal(String.valueOf(value));

            DecimalFormatSymbols symbols =
                new DecimalFormatSymbols(new Locale("vi", "VN"));

            symbols.setGroupingSeparator('.');

            DecimalFormat formatter =
                new DecimalFormat("#,##0.##", symbols);

            return formatter.format(number);

        } catch (Exception e) {
            return "0";
        }
    }

    // Định dạng ngày giờ.
    public String ngay(Object value, SimpleDateFormat formatter) {
        if (value == null) {
            return "Chưa cập nhật";
        }

        if (value instanceof Date) {
            return formatter.format((Date) value);
        }

        return html(value);
    }

    // Chuyển trạng thái tiếng Việt để hiển thị.
    public String tenTrangThai(String trangThai) {
        if (trangThai == null) {
            return "Chưa xác định";
        }

        switch (trangThai) {
            case "Moi tiep nhan":
                return "Mới tiếp nhận";
            case "Cho duyet bao gia":
                return "Chờ duyệt báo giá";
            case "Dang sua chua":
                return "Đang sửa chữa";
            case "Hoan thanh":
                return "Hoàn thành";
            case "Da giao xe":
                return "Đã giao xe";
            case "Da huy":
                return "Đã hủy";
            case "Da dong y":
                return "Đã đồng ý";
            default:
                return trangThai;
        }
    }
%>

<%
    request.setCharacterEncoding("UTF-8");

    HttpSession sessionNguoiDung = request.getSession(false);

    if (sessionNguoiDung == null
            || sessionNguoiDung.getAttribute("maTaiKhoan") == null
            || sessionNguoiDung.getAttribute("vaiTro") == null
            || !"KhachHang".equalsIgnoreCase(
                String.valueOf(sessionNguoiDung.getAttribute("vaiTro")))) {

        response.sendRedirect(request.getContextPath() + "/login.jsp");
        return;
    }

    String contextPath = request.getContextPath();

    List<Map<String, Object>> danhSach =
        (List<Map<String, Object>>) request.getAttribute("danhSachPhieuSuaChua");

    SimpleDateFormat dinhDangNgay =
        new SimpleDateFormat("dd/MM/yyyy HH:mm");

    String tenDangNhap = String.valueOf(
        sessionNguoiDung.getAttribute("tenDangNhap") == null
            ? "Khách hàng"
            : sessionNguoiDung.getAttribute("tenDangNhap")
    );

    // Thông báo được Servlet chuyển từ Session sang Request.
    String thongBaoBaoGia =
        (String) request.getAttribute("thongBaoBaoGia");

    String loiBaoGia =
        (String) request.getAttribute("loiBaoGia");

    int tongPhieu = danhSach == null ? 0 : danhSach.size();
    int choXuLy = 0;
    int dangSua = 0;
    int hoanThanh = 0;

    if (danhSach != null) {
        for (Map<String, Object> p : danhSach) {
            String tt = String.valueOf(p.get("trangThai"));

            if ("Moi tiep nhan".equalsIgnoreCase(tt)
                    || "Cho duyet bao gia".equalsIgnoreCase(tt)) {
                choXuLy++;
            } else if ("Dang sua chua".equalsIgnoreCase(tt)) {
                dangSua++;
            } else if ("Hoan thanh".equalsIgnoreCase(tt)
                    || "Da giao xe".equalsIgnoreCase(tt)) {
                hoanThanh++;
            }
        }
    }
%>

<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Phiếu sửa chữa của tôi - FastAuto</title>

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

        /* SIDEBAR */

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

        /* MAIN CONTENT */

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
            display: inline-block;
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

        /* THỐNG KÊ */

        .stats-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 15px;
            margin-bottom: 25px;
        }

        .stat-card {
            background: white;
            border: 1px solid var(--border);
            border-radius: 14px;
            padding: 19px;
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
            width: 42px;
            height: 42px;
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

        .icon-blue {
            background: #e7f4fc;
            color: #1675a8;
        }

        .icon-green {
            background: #e8f8ef;
            color: #1b9b5a;
        }

        /* THẺ DANH SÁCH */

        .content-card {
            background: white;
            border: 1px solid var(--border);
            border-radius: 15px;
            box-shadow: 0 4px 18px rgba(16,29,50,.04);
            overflow: hidden;
            margin-bottom: 18px;
        }

        .card-heading {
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

        .repair-list {
            padding: 20px;
        }

        .repair-item {
            border: 1px solid var(--border);
            border-radius: 13px;
            padding: 20px;
            margin-bottom: 15px;
            transition: .2s;
        }

        .repair-item:last-child {
            margin-bottom: 0;
        }

        .repair-item:hover {
            border-color: #f6c69e;
            box-shadow: 0 5px 16px rgba(16,29,50,.04);
        }

        .repair-top {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 12px;
            flex-wrap: wrap;
            padding-bottom: 15px;
            border-bottom: 1px solid var(--border);
            margin-bottom: 16px;
        }

        .repair-id {
            color: var(--orange);
            font-size: 14px;
            font-weight: 800;
        }

        .repair-date {
            color: var(--muted);
            font-size: 10px;
            margin-top: 5px;
        }

        /* TRẠNG THÁI */

        .status-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            border-radius: 30px;
            padding: 7px 11px;
            font-size: 9px;
            font-weight: 700;
            white-space: nowrap;
        }

        .status-new {
            color: #a87800;
            background: #fff5d8;
        }

        .status-quote {
            color: #946200;
            background: #fff0d6;
        }

        .status-repair {
            color: #1675a8;
            background: #e7f4fc;
        }

        .status-done {
            color: #16834b;
            background: #e7f7ee;
        }

        .status-cancel {
            color: #c23d48;
            background: #fdebed;
        }

        .status-default {
            color: #667085;
            background: #eef0f4;
        }

        /* THÔNG TIN PHIẾU */

        .info-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 16px 25px;
        }

        .info-label {
            color: var(--muted);
            font-size: 10px;
            font-weight: 600;
            margin-bottom: 6px;
        }

        .info-value {
            color: var(--navy);
            font-size: 11px;
            font-weight: 600;
            line-height: 1.7;
            overflow-wrap: anywhere;
        }

        .info-block {
            background: #f8f9fc;
            border-radius: 9px;
            padding: 13px 15px;
        }

        .info-block.full {
            grid-column: 1 / -1;
        }

        /* KHU VỰC BÁO GIÁ */

        .quote-section {
            margin-top: 20px;
            border: 1px solid #f3e4d7;
            border-radius: 13px;
            overflow: hidden;
            background: #fffdfa;
        }

        .quote-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            padding: 16px 18px;
            background: #fff7f0;
            border-bottom: 1px solid #f3e4d7;
        }

        .quote-title {
            color: var(--navy);
            font-size: 13px;
            font-weight: 800;
            margin: 0;
        }

        .quote-body {
            padding: 18px;
        }

        .quote-meta {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 12px;
            margin-bottom: 17px;
        }

        .quote-meta-item {
            background: white;
            border: 1px solid var(--border);
            border-radius: 9px;
            padding: 12px;
        }

        .quote-meta-label {
            color: var(--muted);
            font-size: 9px;
            font-weight: 600;
            margin-bottom: 5px;
        }

        .quote-meta-value {
            color: var(--navy);
            font-size: 11px;
            font-weight: 700;
        }

        .quote-table-wrap {
            width: 100%;
            overflow-x: auto;
        }

        .quote-table {
            width: 100%;
            min-width: 560px;
            border-collapse: collapse;
            font-size: 10px;
        }

        .quote-table th {
            color: #718096;
            background: #f7f8fb;
            padding: 11px 10px;
            text-align: left;
            font-weight: 700;
            white-space: nowrap;
            border-bottom: 1px solid var(--border);
        }

        .quote-table td {
            color: var(--text);
            padding: 12px 10px;
            border-bottom: 1px solid var(--border);
            vertical-align: middle;
        }

        .quote-table tr:last-child td {
            border-bottom: none;
        }

        .text-right {
            text-align: right !important;
        }

        .quote-item-name {
            color: var(--navy);
            font-weight: 700;
        }

        .item-type {
            display: inline-block;
            margin-top: 4px;
            color: #8793a5;
            font-size: 9px;
        }

        .quote-total {
            display: flex;
            justify-content: flex-end;
            align-items: center;
            gap: 25px;
            background: #f8f9fc;
            border-radius: 10px;
            padding: 15px 17px;
            margin-top: 15px;
        }

        .quote-total-label {
            color: #64748b;
            font-size: 11px;
            font-weight: 700;
        }

        .quote-total-value {
            color: var(--orange);
            font-size: 20px;
            font-weight: 800;
        }

        .quote-note {
            margin-top: 15px;
            padding: 13px 15px;
            background: white;
            border: 1px solid var(--border);
            border-radius: 9px;
        }

        .quote-note-label {
            color: var(--muted);
            font-size: 9px;
            font-weight: 700;
            margin-bottom: 6px;
        }

        .quote-note-content {
            color: var(--text);
            font-size: 11px;
            line-height: 1.7;
            white-space: pre-wrap;
            overflow-wrap: anywhere;
        }

        .quote-actions {
            display: flex;
            justify-content: flex-end;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
            margin-top: 18px;
        }

        .btn-approve {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            border: none;
            border-radius: 9px;
            padding: 12px 18px;
            background: #15945b;
            color: white;
            font-family: inherit;
            font-size: 11px;
            font-weight: 700;
            cursor: pointer;
            transition: .2s;
        }

        .btn-approve:hover {
            background: #107a4a;
            transform: translateY(-2px);
        }

        .approved-note {
            color: #16834b;
            background: #e8f8ef;
            border-radius: 9px;
            padding: 11px 14px;
            font-size: 10px;
            font-weight: 700;
        }

        .quote-empty {
            padding: 16px;
            border: 1px dashed #e1e6ee;
            border-radius: 10px;
            color: var(--muted);
            background: #fafbfd;
            font-size: 10px;
            line-height: 1.7;
        }

        /* TRẠNG THÁI CHƯA CÓ PHIẾU */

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

        /* RESPONSIVE */

        @media (max-width: 1100px) {
            .stats-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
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

            .info-grid,
            .quote-meta {
                grid-template-columns: 1fr;
            }

            .info-block.full {
                grid-column: auto;
            }

            .quote-total {
                justify-content: space-between;
                gap: 10px;
            }

            .quote-total-value {
                font-size: 17px;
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

<!-- NỘI DUNG CHÍNH -->

<main class="main-content fa-page-content">

    <div class="topbar">

        <div class="breadcrumb-text">
            Khách hàng
            <i class="fa-solid fa-chevron-right mx-2"
               style="font-size:8px"></i>
            <strong>Phiếu sửa chữa của tôi</strong>
        </div>

        <div class="user-pill">

            <div class="user-avatar">
                <i class="fa-solid fa-user"></i>
            </div>

            <div>
                <div class="user-name"><%= html(tenDangNhap) %></div>
                <div class="user-role">Khách hàng</div>
            </div>

        </div>

    </div>

    <!-- TIÊU ĐỀ -->

    <section class="page-heading">

        <div>
            <h1 class="page-title">Phiếu sửa chữa của tôi</h1>

            <p class="page-description">
                Theo dõi tình trạng tiếp nhận, báo giá và sửa chữa xe tại FastAuto.
            </p>
        </div>

        <a href="<%= contextPath %>/datlich" class="btn-orange">
            <i class="fa-solid fa-calendar-plus me-2"></i>
            Đặt lịch hẹn
        </a>

    </section>

    <!-- THÔNG BÁO -->

    <% if (thongBaoBaoGia != null
            && !thongBaoBaoGia.trim().isEmpty()) { %>

        <div class="alert alert-success alert-dismissible fade show"
             role="alert">

            <i class="fa-solid fa-circle-check me-2"></i>
            <%= html(thongBaoBaoGia) %>

            <button type="button"
                    class="btn-close"
                    data-bs-dismiss="alert">
            </button>

        </div>

    <% } %>

    <% if (loiBaoGia != null
            && !loiBaoGia.trim().isEmpty()) { %>

        <div class="alert alert-danger alert-dismissible fade show"
             role="alert">

            <i class="fa-solid fa-circle-exclamation me-2"></i>
            <%= html(loiBaoGia) %>

            <button type="button"
                    class="btn-close"
                    data-bs-dismiss="alert">
            </button>

        </div>

    <% } %>

    <!-- THỐNG KÊ -->

    <section class="stats-grid">

        <div class="stat-card">
            <div>
                <div class="stat-label">TỔNG SỐ PHIẾU</div>
                <div class="stat-number"><%= tongPhieu %></div>
            </div>

            <div class="stat-icon icon-orange">
                <i class="fa-solid fa-file-lines"></i>
            </div>
        </div>

        <div class="stat-card">
            <div>
                <div class="stat-label">CHỜ XỬ LÝ</div>
                <div class="stat-number"><%= choXuLy %></div>
            </div>

            <div class="stat-icon icon-yellow">
                <i class="fa-regular fa-clock"></i>
            </div>
        </div>

        <div class="stat-card">
            <div>
                <div class="stat-label">ĐANG SỬA CHỮA</div>
                <div class="stat-number"><%= dangSua %></div>
            </div>

            <div class="stat-icon icon-blue">
                <i class="fa-solid fa-screwdriver-wrench"></i>
            </div>
        </div>

        <div class="stat-card">
            <div>
                <div class="stat-label">ĐÃ HOÀN THÀNH / GIAO XE</div>
                <div class="stat-number"><%= hoanThanh %></div>
            </div>

            <div class="stat-icon icon-green">
                <i class="fa-solid fa-circle-check"></i>
            </div>
        </div>

    </section>

    <!-- DANH SÁCH PHIẾU -->

    <section class="content-card">

        <div class="card-heading">

            <h2 class="card-title">
                <i class="fa-solid fa-clipboard-list me-2"
                   style="color:#f58220"></i>
                Danh sách phiếu sửa chữa
            </h2>

            <div class="card-subtitle">
                Các phiếu sửa chữa được lập cho xe của bạn tại gara
            </div>

        </div>

        <% if (danhSach == null || danhSach.isEmpty()) { %>

            <div class="empty-state">

                <div class="empty-icon">
                    <i class="fa-regular fa-folder-open"></i>
                </div>

                <h5>Bạn chưa có phiếu sửa chữa nào</h5>

                <p>
                    Phiếu sửa chữa sẽ xuất hiện tại đây sau khi nhân viên tiếp nhận xe của bạn.
                </p>

                <a href="<%= contextPath %>/datlich"
                   class="btn-orange">

                    <i class="fa-solid fa-calendar-plus me-2"></i>
                    Đặt lịch hẹn

                </a>

            </div>

        <% } else { %>

            <div class="repair-list">

                <% for (Map<String, Object> p : danhSach) {

                    String trangThai =
                        String.valueOf(p.get("trangThai"));

                    String nhanTrangThai = tenTrangThai(trangThai);
                    String lopTrangThai = "status-default";
                    String bieuTuong = "fa-circle-info";

                    if ("Moi tiep nhan".equalsIgnoreCase(trangThai)) {
                        lopTrangThai = "status-new";
                        bieuTuong = "fa-inbox";

                    } else if ("Cho duyet bao gia".equalsIgnoreCase(trangThai)) {
                        lopTrangThai = "status-quote";
                        bieuTuong = "fa-file-invoice-dollar";

                    } else if ("Dang sua chua".equalsIgnoreCase(trangThai)) {
                        lopTrangThai = "status-repair";
                        bieuTuong = "fa-screwdriver-wrench";

                    } else if ("Hoan thanh".equalsIgnoreCase(trangThai)) {
                        lopTrangThai = "status-done";
                        bieuTuong = "fa-circle-check";

                    } else if ("Da giao xe".equalsIgnoreCase(trangThai)) {
                        lopTrangThai = "status-done";
                        bieuTuong = "fa-car";

                    } else if ("Da huy".equalsIgnoreCase(trangThai)) {
                        lopTrangThai = "status-cancel";
                        bieuTuong = "fa-circle-xmark";
                    }

                    Object ngayTiepNhan = p.get("ngayTiepNhan");

                    Map<String, Object> baoGia =
                        (Map<String, Object>) p.get("thongTinBaoGia");

                    List<Map<String, Object>> chiTietBaoGia =
                        (List<Map<String, Object>>) p.get("chiTietBaoGia");

                    String trangThaiBaoGia = baoGia == null
                        ? ""
                        : String.valueOf(baoGia.get("trangThai"));

                    boolean coBaoGia = baoGia != null;

                    boolean choKhachDuyet =
                        coBaoGia
                        && "Cho duyet bao gia".equalsIgnoreCase(trangThaiBaoGia)
                        && "Cho duyet bao gia".equalsIgnoreCase(trangThai);

                    boolean daDongY =
                        coBaoGia
                        && "Da dong y".equalsIgnoreCase(trangThaiBaoGia);

                    Object maPhieu = p.get("maPhieuSC");

                %>

                    <div class="repair-item">

                        <!-- ĐẦU PHIẾU -->

                        <div class="repair-top">

                            <div>

                                <div class="repair-id">
                                    <i class="fa-solid fa-file-lines me-1"></i>
                                    Phiếu sửa chữa #<%= html(maPhieu) %>
                                </div>

                                <div class="repair-date">
                                    <i class="fa-regular fa-calendar me-1"></i>
                                    Ngày tiếp nhận:
                                    <%= ngay(ngayTiepNhan, dinhDangNgay) %>
                                </div>

                            </div>

                            <span class="status-badge <%= lopTrangThai %>">
                                <i class="fa-solid <%= bieuTuong %>"></i>
                                <%= html(nhanTrangThai) %>
                            </span>

                        </div>


                        <% if ("Hoan thanh".equalsIgnoreCase(trangThai)) { %>
                            <div class="alert alert-warning mt-3 mb-3 d-flex flex-wrap justify-content-between align-items-center gap-2">
                                <div>
                                    <strong><i class="fa-solid fa-bell me-1"></i> Xe đã sửa chữa hoàn thành!</strong>
                                    <div class="small">Phiếu đã hoàn thành. Hóa đơn và chức năng thanh toán mô phỏng đã sẵn sàng.</div>
                                </div>
                                <a href="<%= contextPath %>/thanhtoan" class="btn btn-warning fw-bold">
                                    <i class="fa-solid fa-credit-card me-1"></i> Thanh toán phiếu sửa chữa
                                </a>
                            </div>
                        <% } %>

                        <!-- THÔNG TIN PHIẾU -->

                        <div class="info-grid">

                            <div class="info-block">

                                <div class="info-label">
                                    <i class="fa-solid fa-car me-1"></i>
                                    THÔNG TIN XE
                                </div>

                                <div class="info-value">
                                    <%= p.get("bienSoXe") == null
                                        ? "Chưa cập nhật"
                                        : html(p.get("bienSoXe")) %>
                                </div>

                                <div class="info-value"
                                     style="font-weight:500;color:#66758b">

                                    <%= p.get("hangXe") == null
                                        ? ""
                                        : html(p.get("hangXe")) %>

                                    <%= p.get("dongXe") == null
                                        ? ""
                                        : html(p.get("dongXe")) %>

                                </div>

                            </div>

                            <div class="info-block">

                                <div class="info-label">
                                    <i class="fa-solid fa-hashtag me-1"></i>
                                    MÃ PHIẾU
                                </div>

                                <div class="info-value">
                                    PSC<%= html(maPhieu) %>
                                </div>

                            </div>

                            <div class="info-block full">

                                <div class="info-label">
                                    <i class="fa-solid fa-car-burst me-1"></i>
                                    TÌNH TRẠNG BAN ĐẦU
                                </div>

                                <div class="info-value">
                                    <%= p.get("tinhTrangBanDau") == null
                                        ? "Chưa cập nhật"
                                        : html(p.get("tinhTrangBanDau")) %>
                                </div>

                            </div>

                            <div class="info-block full">

                                <div class="info-label">
                                    <i class="fa-solid fa-clipboard me-1"></i>
                                    YÊU CẦU SỬA CHỮA
                                </div>

                                <div class="info-value">
                                    <%= p.get("yeuCauSuaChua") == null
                                        ? "Chưa cập nhật"
                                        : html(p.get("yeuCauSuaChua")) %>
                                </div>

                            </div>

                        </div>

                        <!-- KHU VỰC BÁO GIÁ -->

                        <div class="quote-section">

                            <div class="quote-heading">

                                <h3 class="quote-title">
                                    <i class="fa-solid fa-file-invoice-dollar me-2"
                                       style="color:#f58220"></i>
                                    Báo giá sửa chữa
                                </h3>

                                <% if (daDongY) { %>

                                    <span class="status-badge status-done">
                                        <i class="fa-solid fa-circle-check"></i>
                                        Đã đồng ý
                                    </span>

                                <% } else if (choKhachDuyet) { %>

                                    <span class="status-badge status-quote">
                                        <i class="fa-regular fa-clock"></i>
                                        Chờ bạn duyệt
                                    </span>

                                <% } else if (coBaoGia) { %>

                                    <span class="status-badge status-default">
                                        <i class="fa-solid fa-file-invoice"></i>
                                        <%= html(tenTrangThai(trangThaiBaoGia)) %>
                                    </span>

                                <% } else { %>

                                    <span class="status-badge status-default">
                                        Chưa có báo giá
                                    </span>

                                <% } %>

                            </div>

                            <div class="quote-body">

                                <% if (!coBaoGia) { %>

                                    <div class="quote-empty">

                                        <i class="fa-regular fa-file-lines me-2"></i>

                                        Nhân viên chưa lập báo giá cho phiếu sửa chữa này.
                                        Báo giá sẽ hiển thị tại đây sau khi gara kiểm tra xe.

                                    </div>

                                <% } else { %>

                                    <!-- THÔNG TIN BÁO GIÁ -->

                                    <div class="quote-meta">

                                        <div class="quote-meta-item">

                                            <div class="quote-meta-label">
                                                MÃ BÁO GIÁ
                                            </div>

                                            <div class="quote-meta-value">
                                                BG<%= html(baoGia.get("maBaoGia")) %>
                                            </div>

                                        </div>

                                        <div class="quote-meta-item">

                                            <div class="quote-meta-label">
                                                NGÀY LẬP BÁO GIÁ
                                            </div>

                                            <div class="quote-meta-value">
                                                <%= ngay(
                                                    baoGia.get("ngayBaoGia"),
                                                    dinhDangNgay
                                                ) %>
                                            </div>

                                        </div>

                                        <% if (daDongY) { %>

                                            <div class="quote-meta-item">

                                                <div class="quote-meta-label">
                                                    NGÀY BẠN ĐỒNG Ý
                                                </div>

                                                <div class="quote-meta-value">
                                                    <%= ngay(
                                                        baoGia.get("ngayDuyet"),
                                                        dinhDangNgay
                                                    ) %>
                                                </div>

                                            </div>

                                        <% } %>

                                    </div>

                                    <!-- CHI TIẾT BÁO GIÁ -->

                                    <% if (chiTietBaoGia != null
                                            && !chiTietBaoGia.isEmpty()) { %>

                                        <div class="quote-table-wrap">

                                            <table class="quote-table">

                                                <thead>
                                                    <tr>
                                                        <th style="width:40px">STT</th>
                                                        <th>NỘI DUNG</th>
                                                        <th class="text-right">SỐ LƯỢNG</th>
                                                        <th class="text-right">ĐƠN GIÁ</th>
                                                        <th class="text-right">THÀNH TIỀN</th>
                                                    </tr>
                                                </thead>

                                                <tbody>

                                                    <%
                                                        int stt = 1;

                                                        for (Map<String, Object> ct : chiTietBaoGia) {

                                                            String loaiHang =
                                                                String.valueOf(ct.get("loaiHang"));

                                                            String nhanLoai = "Phụ tùng";

                                                            if ("Tien cong".equalsIgnoreCase(loaiHang)) {
                                                                nhanLoai = "Tiền công";
                                                            } else if ("Dich vu".equalsIgnoreCase(loaiHang)) {
                                                                nhanLoai = "Dịch vụ";
                                                            }

                                                            Object soLuong = ct.get("soLuong");
                                                            Object donGia = ct.get("donGia");
                                                            Object thanhTien = ct.get("thanhTien");
                                                    %>

                                                        <tr>

                                                            <td><%= stt++ %></td>

                                                            <td>
                                                                <div class="quote-item-name">
                                                                    <%= ct.get("tenHang") == null
                                                                        ? "Hạng mục sửa chữa"
                                                                        : html(ct.get("tenHang")) %>
                                                                </div>

                                                                <span class="item-type">
                                                                    <%= nhanLoai %>

                                                                    <% if (ct.get("donViTinh") != null) { %>
                                                                        · <%= html(ct.get("donViTinh")) %>
                                                                    <% } %>
                                                                </span>
                                                            </td>

                                                            <td class="text-right">
                                                                <%= html(soLuong == null ? "0" : soLuong) %>
                                                            </td>

                                                            <td class="text-right">
                                                                <%= tien(donGia) %> đ
                                                            </td>

                                                            <td class="text-right"
                                                                style="font-weight:700">

                                                                <%= tien(thanhTien) %> đ

                                                            </td>

                                                        </tr>

                                                    <% } %>

                                                </tbody>

                                            </table>

                                        </div>

                                    <% } else { %>

                                        <div class="quote-empty">
                                            Báo giá hiện chưa có hạng mục chi tiết.
                                        </div>

                                    <% } %>

                                    <!-- TỔNG TIỀN -->

                                    <div class="quote-total">

                                        <div class="quote-total-label">
                                            TỔNG GIÁ TRỊ BÁO GIÁ
                                        </div>

                                        <div class="quote-total-value">
                                            <%= tien(baoGia.get("tongTien")) %> đ
                                        </div>

                                    </div>

                                    <!-- GHI CHÚ -->

                                    <% if (baoGia.get("ghiChu") != null
                                            && !String.valueOf(baoGia.get("ghiChu")).trim().isEmpty()) { %>

                                        <div class="quote-note">

                                            <div class="quote-note-label">
                                                <i class="fa-solid fa-note-sticky me-1"></i>
                                                GHI CHÚ TỪ GARA
                                            </div>

                                            <div class="quote-note-content">
                                                <%= html(baoGia.get("ghiChu")) %>
                                            </div>

                                        </div>

                                    <% } %>

                                    <!-- NÚT ĐỒNG Ý BÁO GIÁ -->

                                    <div class="quote-actions">

                                        <% if (choKhachDuyet) { %>

                                            <form method="POST"
                                                  action="<%= contextPath %>/khachhang/phieusuachua"
                                                  onsubmit="return confirm('Bạn xác nhận đồng ý với toàn bộ báo giá này? Sau khi đồng ý, phiếu sẽ chuyển sang trạng thái đang sửa chữa.');">

                                                <input type="hidden"
                                                       name="hanhDong"
                                                       value="xacNhanBaoGia">

                                                <input type="hidden"
                                                       name="maBaoGia"
                                                       value="<%= html(baoGia.get("maBaoGia")) %>">

                                                <button type="submit"
                                                        class="btn-approve">

                                                    <i class="fa-solid fa-check-circle"></i>
                                                    Đồng ý báo giá

                                                </button>

                                            </form>

                                        <% } else if (daDongY) { %>

                                            <div class="approved-note">

                                                <i class="fa-solid fa-circle-check me-2"></i>

                                                Bạn đã đồng ý báo giá này.
                                                Gara đang tiến hành sửa chữa.

                                            </div>

                                        <% } else { %>

                                            <div class="text-muted"
                                                 style="font-size:10px">

                                                Báo giá hiện không ở trạng thái chờ duyệt.

                                            </div>

                                        <% } %>

                                    </div>

                                <% } %>

                            </div>

                        </div>

                    </div>

                <% } %>

            </div>

        <% } %>

    </section>

    <div class="footer-note">
        © FastAuto — Hệ thống quản lý sửa chữa và bảo dưỡng ô tô
    </div>

</main>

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

</body>
</html>

